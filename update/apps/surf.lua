-- Surf for SlimeOS: a web browser in a system window
local wm, screen = ...
local function lib(name)
  local ok, m = pcall(function() return require(name) end)
  return ok and m or nil
end
local completion, strings, dfpwm, nft = lib("cc.completion"), lib("cc.strings"), lib("cc.audio.dfpwm"), lib("cc.image.nft")
local SEARCH, STORE, HOME = "http://frogfind.com/?q=", ".surf.tbl", "surf:home"
local FAVS = { { "FrogFind", "http://frogfind.com/" }, { "68k News", "http://68k.news/" },
  { "CNN", "https://lite.cnn.com/" }, { "NPR", "https://text.npr.org/" } }
local url, title, lines, links = HOME, "Surf", {}, {}
local back, fwd, typed, marks = {}, {}, {}, {}
local scroll, sel, CW, VIEW = 0, 0, 40, 10
local page, pending, edit, note, audio  -- page source, request, address field, status message, sound
local state = {}  -- SlimeOS passes sound events only to windows that are "playing"
if fs.exists(STORE) then
  local f = fs.open(STORE, "r")
  marks = textutils.unserialize(f.readAll()) or {}
  f.close()
end

-- the CC font has no Cyrillic, so it is transliterated
local RU = {}
local i = 0
for s in ("A,B,V,G,D,E,Zh,Z,I,Y,K,L,M,N,O,P,R,S,T,U,F,Kh,Ts,Ch,Sh,Shch,',Y,',E,Yu,Ya,"):gmatch("([^,]*),") do
  RU[0x410 + i], RU[0x430 + i] = s, s:lower()
  i = i + 1
end
for k, v in pairs({ [0x401] = "Yo", [0x451] = "yo", [0x404] = "Ye", [0x454] = "ye", [0x406] = "I", [0x456] = "i",
  [0x407] = "Yi", [0x457] = "yi", [0x490] = "G", [0x491] = "g", [0x2013] = "-", [0x2014] = "-", [0x2018] = "'",
  [0x2019] = "'", [0x201C] = '"', [0x201D] = '"', [0x2022] = "*", [0x2026] = "...", [0x2116] = "No", [160] = " " }) do
  RU[k] = v
end

local function glyph(n)
  if RU[n] then return RU[n] end
  if n == 9 or n == 10 or n == 13 then return " " end
  if (n >= 32 and n < 127) or (n > 160 and n < 256) then return string.char(n) end
  return "?"
end

local function decode(s, cp1251)
  if cp1251 then
    return (s:gsub("[\128-\255]", function(c)
      local b = c:byte()
      if b >= 192 then return glyph(b - 192 + 0x410) end
      if b == 168 then return "Yo" elseif b == 184 then return "yo" end
      return "?"
    end))
  end
  return (s:gsub("[\194-\244][\128-\191]+", function(c)
    local a = c:byte()
    local n = a % (a < 224 and 32 or a < 240 and 16 or 8)
    for j = 2, #c do n = n * 64 + c:byte(j) % 64 end
    return glyph(n)
  end))
end

local ENT = { amp = "&", lt = "<", gt = ">", quot = '"', apos = "'", nbsp = " ", mdash = "-", ndash = "-",
  laquo = '"', raquo = '"', hellip = "...", copy = "(c)" }
local function entities(s)
  return (s:gsub("&(#?[xX]?)(%w+);", function(p, v)
    if p == "" then return ENT[v] end
    local n = tonumber(v, p:lower() == "#x" and 16 or 10)
    return n and glyph(n)
  end))
end

local function resolve(base, href)
  href = href:gsub("#.*$", ""):gsub(" ", "%%20")
  if href == "" then return base end
  if href:match("^https?://") then return href end
  if href:match("^%a[%w+.-]*:") then return nil end
  local scheme, host, path = base:match("^(https?:)//([^/?#]+)([^?#]*)")
  if not scheme then return nil end
  if href:sub(1, 2) == "//" then return scheme .. href end
  if href:sub(1, 1) == "?" then return scheme .. "//" .. host .. path .. href end
  local p, q = href:match("^([^?]*)(.*)$")
  if p:sub(1, 1) ~= "/" then p = (path:match("^(.*/)") or "/") .. p end
  local out = {}
  for part in p:gmatch("[^/]+") do
    if part == ".." then out[#out] = nil elseif part ~= "." then out[#out + 1] = part end
  end
  local tail = (p:sub(-1) == "/" and #out > 0) and "/" or ""
  return scheme .. "//" .. host .. "/" .. table.concat(out, "/") .. tail .. q
end

-- yield without losing the system's events
local function pause()
  local held = {}
  os.queueEvent("surf_yield")
  while true do
    local ev = table.pack(os.pullEventRaw())
    if ev[1] == "surf_yield" then break end
    held[#held + 1] = ev
  end
  for _, ev in ipairs(held) do os.queueEvent(table.unpack(ev, 1, ev.n)) end
end

local BLOCK = { p = true, div = true, br = true, li = true, tr = true, ul = true, ol = true, table = true,
  h1 = true, h2 = true, h3 = true, h4 = true, h5 = true, h6 = true, hr = true, pre = true,
  article = true, section = true, header = true, footer = true, nav = true, blockquote = true, form = true }

local function render(html, base)
  lines, links, title = {}, {}, nil
  local line, x, space, link = {}, 0, false, nil
  local function newline(blank)
    if x > 0 then lines[#lines + 1] = line end
    if blank and lines[#lines] and #lines[#lines] > 0 then lines[#lines + 1] = {} end
    line, x, space = {}, 0, false
  end
  local function add(word)
    local gap = (space and x > 0) and 1 or 0
    if x + gap + #word > CW then newline() gap = 0 end
    if gap == 1 then line[#line + 1] = { " " } x = x + 1 end
    while #word > CW do
      lines[#lines + 1] = { { word:sub(1, CW), link } }
      word = word:sub(CW + 1)
    end
    line[#line + 1] = { word, link }
    x = x + #word
    space = false
  end
  local function text(s)
    s = entities(s)
    if s:match("^%s") then space = true end
    for word, ws in s:gmatch("(%S+)(%s*)") do
      add(word)
      space = ws ~= ""
    end
  end
  html = html:gsub("<!%-%-.-%-%->", "")
  for _, t in ipairs({ "script", "style", "svg", "template" }) do
    local any = t:gsub("%a", function(c) return "[" .. c .. c:upper() .. "]" end)
    html = html:gsub("<" .. any .. "[%s>].-</" .. any .. "%s*>", " ")
    pause()
  end
  local pos, count, intitle = 1, 0, false
  while true do
    local a, b, close, tag, attr = html:find("<(/?)([%a!][%w]*)([^>]*)>", pos)
    local chunk = html:sub(pos, (a or 0) - 1)
    if intitle then title = entities(chunk) elseif chunk ~= "" then text(chunk) end
    if not a then break end
    pos = b + 1
    tag = tag:lower()
    intitle = tag == "title" and close == ""
    if tag == "a" then
      link = nil
      local href = close == "" and (attr:match('[Hh][Rr][Ee][Ff]%s*=%s*"([^"]*)"')
        or attr:match("[Hh][Rr][Ee][Ff]%s*=%s*'([^']*)'") or attr:match("[Hh][Rr][Ee][Ff]%s*=%s*([^%s>]+)"))
      local target = href and resolve(base, entities(href))
      if target then
        links[#links + 1] = target
        link = #links
      end
    elseif tag == "img" then
      local alt = attr:match('alt%s*=%s*"([^"]+)"')
      if alt then text(" [" .. alt .. "] ") end
    elseif BLOCK[tag] then
      newline(tag == "p" or tag:match("^h%d$") ~= nil)
      if tag == "li" and close == "" then add("*") space = true end
    elseif tag == "td" or tag == "th" then
      space = true
    end
    count = count + 1
    if count % 400 == 0 then pause() end
    if #lines > 3000 then break end
  end
  newline()
end

local function homePage()
  local saved = ""
  for _, m in ipairs(marks) do
    saved = saved .. '<p><a href="' .. m.url .. '">' .. m.title:gsub("&", "&amp;"):gsub("<", "&lt;") .. "</a></p>"
  end
  if saved ~= "" then saved = "<h2>Bookmarks</h2>" .. saved end
  return [[<title>Welcome</title><h1>Welcome to Surf</h1><p>Click Address to type an address or search words.</p>
    <p><a href="http://frogfind.com/">FrogFind search</a></p><p><a href="http://68k.news/">68k News</a></p>
    <p><a href="https://lite.cnn.com/">CNN Lite</a></p><p><a href="https://text.npr.org/">NPR text</a></p>
    <p>G address, S search, H home, R reload, F forward, Backspace back, B bookmark, P print.</p>]] .. saved
end

-- rebuild the page, also after the window is resized
local function layout()
  if page.image then
    lines, links, title = page.image, {}, "Picture"
  else
    render(page.html, page.base)
  end
end

local function show(html, base, image)
  page = { html = html, base = base, image = image }
  layout()
end

local function stopSound()
  if audio then audio.speaker.stop() audio = nil end
  state.status = nil
end

local function feed()
  if not audio then return end
  if not audio.buffer then
    if audio.pos > #audio.data then audio, note, state.status = nil, nil, nil return end
    audio.buffer = audio.decode(audio.data:sub(audio.pos, audio.pos + 16383))
    audio.pos = audio.pos + 16384
  end
  if audio.speaker.playAudio(audio.buffer) then audio.buffer = nil end
end

local function picture(data, ext)
  local rows = {}
  if ext == "nft" and nft then
    for y, l in ipairs(nft.parse(data)) do
      local row = {}
      for i = 1, #l.text do
        row[i] = { l.text:sub(i, i), nil, colors.fromBlit(l.foreground:sub(i, i)) or colors.black,
          colors.fromBlit(l.background:sub(i, i)) or colors.white }
      end
      rows[y] = row
    end
  else
    for y, l in ipairs(paintutils.parseImage(data)) do
      local row = {}
      for x, col in ipairs(l) do row[x] = { " ", nil, colors.black, col ~= 0 and col or colors.white } end
      rows[y] = row
    end
  end
  return rows
end

local function request(target, action, hops)
  pending = { url = target, action = action, hops = hops or 0 }
  note = "Opening " .. target
  http.request({ url = target, binary = true, redirect = false,
    headers = { ["User-Agent"] = "Surf/1.0 (text browser)", ["Accept"] = "text/html,text/plain" } })
end

-- action: nil for a new page, "back", "fwd" or "reload"
local function navigate(target, action)
  stopSound()
  edit, pending, note = nil, nil, nil
  local here = { url, scroll }
  local function commit(final, html, image)
    if action == "back" then fwd[#fwd + 1] = here
    elseif action == "fwd" then back[#back + 1] = here
    elseif action ~= "reload" then back[#back + 1] = here fwd = {} end
    local at = 0
    if action == "back" then at = table.remove(back)[2]
    elseif action == "fwd" then at = table.remove(fwd)[2]
    elseif action == "reload" then at = scroll end
    show(html, final, image)
    url, sel = final, 0
    scroll = math.max(0, math.min(at, #lines - VIEW))
  end
  if target == HOME then commit(HOME, homePage())
  elseif not http then note = "HTTP is disabled on this computer"
  else request(target, commit) end
end

local function travel(list, action)
  local item = list[#list]
  if item then navigate(item[1], action) end
end

local function receive(body, kind, final, commit)
  local ext = final:match("^[^?]*%.(%a+)")
  ext = ext and ext:lower()
  if ext == "dfpwm" then
    local speaker = peripheral.find("speaker")
    if not (speaker and dfpwm) then note = "No speaker attached" return end
    audio = { speaker = speaker, data = body, pos = 1, decode = dfpwm.make_decoder() }
    note, state.status = "Playing... Stop to end", "playing"
    feed()
  elseif ext == "nfp" or ext == "nft" then
    commit(final, nil, picture(body, ext))
  elseif kind == "" or kind:find("text") or kind:find("html") or kind:find("xml") or kind:find("json") then
    local cp1251 = (kind .. body:sub(1, 2000):lower()):find("windows%-1251") ~= nil
    body = decode(body:sub(1, 300000), cp1251)
    if kind:find("text/plain") or kind:find("json") then
      body = "<p>" .. body:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub("\n", "<br>")
    end
    commit(final, body)
  else
    note = "Cannot show " .. kind
  end
end

local function onHttp(_, event, address, res, errRes)
  if not pending or address ~= pending.url then return false end
  local job = pending
  pending, note = nil, nil
  if event ~= "http_success" then
    res, errRes = errRes, res
    if not res then note = "Error: " .. tostring(errRes) return true end
  end
  local head = {}
  for k, v in pairs(res.getResponseHeaders()) do head[k:lower()] = v end
  local code = res.getResponseCode()
  if code >= 300 and code < 400 and head.location then
    res.close()
    local target = resolve(address, head.location)
    if target and job.hops < 5 then request(target, job.action, job.hops + 1)
    else note = "Bad redirect" end
    return true
  end
  local body = res.readAll() or ""
  res.close()
  receive(body, (head["content-type"] or ""):lower(), address, job.action)
  return true
end

local function go(s)
  s = s:match("^%s*(.-)%s*$")
  if s == "" then return end
  if not s:match("^https?://") then
    if s:match("^[%w.-]+%.%a%a+$") or s:match("^[%w.-]+%.%a%a+/%S*$") then
      s = "https://" .. s
    else
      s = SEARCH .. s:gsub("[^%w]", function(c) return string.format("%%%02X", c:byte()) end)
    end
  end
  navigate(s)
end

local function bookmark()
  if url == HOME then return end
  for _, m in ipairs(marks) do
    if m.url == url then return end
  end
  marks[#marks + 1] = { url = url, title = title or url }
  local f = fs.open(STORE, "w")
  if not f then note = "Disk is full" return end
  f.write(textutils.serialize(marks))
  f.close()
  note = "Bookmark added"
end

local function printPage()
  local printer = peripheral.find("printer")
  if not (printer and strings) then note = "No printer attached" return end
  local text = {}
  for _, l in ipairs(lines) do
    local row = ""
    for _, seg in ipairs(l) do row = row .. seg[1] end
    text[#text + 1] = row
  end
  if not printer.newPage() then note = "Check paper and ink" return end
  local pw, ph = printer.getPageSize()
  local y = 1
  for _, row in ipairs(strings.wrap(table.concat(text, "\n"), pw)) do
    if y > ph then
      if not (printer.endPage() and printer.newPage()) then note = "Printer is full or empty" return end
      y = 1
    end
    printer.setCursorPos(1, y)
    printer.write(row)
    y = y + 1
  end
  printer.setPageTitle(title or "Surf")
  note = printer.endPage() and "Printed" or "Printer output is full"
end

local function suggestion()
  if not (completion and edit and edit.text ~= "") then return "" end
  local words = {}
  for _, f in ipairs(FAVS) do words[#words + 1] = f[2] end
  for _, m in ipairs(marks) do words[#words + 1] = m.url end
  for _, t in ipairs(typed) do words[#words + 1] = t end
  return completion.choice(edit.text, words)[1] or ""
end

local function act(what)
  note = nil
  if what == "back" then travel(back, "back")
  elseif what == "fwd" then travel(fwd, "fwd")
  elseif what == "reload" then
    if pending or audio then pending = nil stopSound()
    elseif url ~= HOME then navigate(url, "reload") end
  elseif what == "home" then navigate(HOME)
  elseif what == "open" then edit = { label = "Address:", text = "" }
  elseif what == "search" then edit = { label = "Search:", text = "" }
  elseif what == "mark" then bookmark()
  elseif what == "print" then printPage() end
end

local function buttons(w)
  local wide = w >= 40
  local list = {
    { wide and "\17Back" or "\17", "back", #back > 0 },
    { wide and "Fwd\16" or "\16", "fwd", #fwd > 0 },
    { (pending or audio) and (wide and "Stop" or "x") or (wide and "Reload" or "R"), "reload", true },
    { wide and "Home" or "H", "home", true },
    { wide and "Search" or "S", "search", true },
  }
  local x = 2
  for _, btn in ipairs(list) do
    btn.x = x
    x = x + #btn[1] + (wide and 2 or 1)
  end
  return list
end

local function move(n)
  scroll = math.max(0, math.min(scroll + n, #lines - VIEW))
end

local function onDraw(_, c)
  local w, h = c:width(), c:height()
  if w - 1 ~= CW then
    CW = w - 1
    if page then layout() end
  end
  VIEW = math.max(1, h - 4)
  move(0)
  local gray, white, black = colors.lightGray, colors.white, colors.black
  c:fill(1, 1, w, 3, " ", black, gray)
  for _, btn in ipairs(buttons(w)) do c:text(btn.x, 1, btn[1], btn[3] and black or colors.gray, gray) end
  c:text(w - 2, 1, pending and " * " or " S ", white, colors.blue)
  local label = edit and edit.label or "Address:"
  c:text(1, 2, label, black, gray)
  local room = math.max(1, w - #label - 1)
  c:fill(#label + 2, 2, room, 1, " ", black, white)
  if edit then
    local shown = (edit.text .. "_"):sub(-room)
    c:text(#label + 2, 2, shown, black, white)
    c:text(#label + 2 + #shown, 2, suggestion():sub(1, math.max(0, room - #shown)), gray, white)
  else
    c:text(#label + 2, 2, url:sub(1, room), black, white)
  end
  local x = 2
  for _, fav in ipairs(FAVS) do
    if x + #fav[1] <= w then c:text(x, 3, fav[1], colors.blue, gray) end
    x = x + #fav[1] + 2
  end
  c:fill(1, 4, w, VIEW, " ", black, white)
  for y = 1, VIEW do
    local at = 1
    for _, seg in ipairs(lines[y + scroll] or {}) do
      local on = seg[2] and seg[2] == sel
      if at <= CW then
        c:text(at, 3 + y, seg[1]:sub(1, CW - at + 1), on and white or seg[3] or seg[2] and colors.blue or black,
          on and colors.blue or seg[4] or white)
      end
      at = at + #seg[1]
    end
  end
  c:fill(w, 4, 1, VIEW, "\127", colors.gray, white)
  c:text(w, 4, "\30", black, gray)
  c:text(w, 3 + VIEW, "\31", black, gray)
  local max = math.max(0, #lines - VIEW)
  if max > 0 and VIEW > 2 then
    c:text(w, 5 + math.floor(scroll / max * (VIEW - 3) + 0.5), " ", black, colors.blue)
  end
  c:fill(1, h, w, 1, " ", black, gray)
  c:text(2, h, (note or sel > 0 and links[sel] or "Done"):sub(1, w - 2), black, gray)
end

local function onClick(_, x, y)
  local w = CW + 1
  if y == 2 then
    if not edit then act("open") end
    return
  end
  edit = nil
  if y == 1 then
    for _, btn in ipairs(buttons(w)) do
      if x >= btn.x and x < btn.x + #btn[1] then act(btn[2]) return end
    end
  elseif y == 3 then
    local at = 2
    for _, fav in ipairs(FAVS) do
      if x >= at and x < at + #fav[1] then navigate(fav[2]) return end
      at = at + #fav[1] + 2
    end
  elseif y <= 3 + VIEW then
    local row = y - 3
    if x == w then
      if row == 1 then move(-1) elseif row == VIEW then move(1)
      else move(row <= VIEW / 2 and -VIEW or VIEW) end
      return
    end
    local at = 0
    for _, seg in ipairs(lines[row + scroll] or {}) do
      if x > at and x <= at + #seg[1] and seg[2] then navigate(links[seg[2]]) return end
      at = at + #seg[1]
    end
  end
end

local HOT = { g = "open", s = "search", h = "home", f = "fwd", r = "reload", b = "mark", p = "print" }

local function onChar(_, ch)
  if edit then edit.text = edit.text .. ch
  elseif HOT[ch:lower()] then act(HOT[ch:lower()]) end
  return true
end

local function onKey(_, key)
  if edit then
    if key == keys.backspace then edit.text = edit.text:sub(1, -2)
    elseif key == keys.tab then edit.text = edit.text .. suggestion()
    elseif key == keys.enter then
      local text, search = edit.text, edit.label == "Search:"
      edit = nil
      if text ~= "" then
        typed[#typed + 1] = text
        if search then
          navigate(SEARCH .. text:gsub("[^%w]", function(c) return string.format("%%%02X", c:byte()) end))
        else go(text) end
      end
    else return false end
    return true
  end
  if key == keys.up then move(-1)
  elseif key == keys.down then move(1)
  elseif key == keys.pageUp then move(-VIEW)
  elseif key == keys.pageDown then move(VIEW)
  elseif key == keys.backspace then act("back")
  elseif key == keys.tab and #links > 0 then
    sel = sel % #links + 1
    for n, l in ipairs(lines) do
      for _, seg in ipairs(l) do
        if seg[2] == sel and (n <= scroll or n > scroll + VIEW) then scroll = 0 move(n - 2) end
      end
    end
  elseif key == keys.enter and links[sel] then navigate(links[sel])
  else return false end
  return true
end

return function()
  if wm.focus("surf") then return end
  local w, h = math.min(screen.w, 49), math.max(10, screen.h - 1)
  show(homePage(), HOME)
  local win = wm.createWindow({ kind = "surf", title = "Surf", x = math.floor((screen.w - w) / 2) + 1, y = 2,
    w = w, h = h, minW = 26, minH = 10, state = state,
    onDraw = onDraw, onClick = onClick, onKey = onKey, onChar = onChar,
    onPaste = function(_, text) if edit then edit.text = edit.text .. text:gsub("[\r\n]", "") end end,
    onScroll = function(_, dir) move(dir * 3) end,
    onAudioEmpty = function() feed() return true end,
    onClose = stopSound })
  win.onHttp = onHttp
end
