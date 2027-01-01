-- Surf: text web browser in classic Mac style. Usage: surf [address or search words]
local args = { ... }
if not http then print("HTTP is disabled on this server.") return end

local SEARCH = "http://frogfind.com/?q="
-- built-in CC:Tweaked libraries
local completion = require("cc.completion")
local strings = require("cc.strings")
local dfpwm = require("cc.audio.dfpwm")
local nft = require("cc.image.nft")
local W, H = term.getSize()
local screen = term.current()
local win = window.create(screen, 1, 1, W, H)  -- off-screen redraw, no flicker
local STORE, marks = ".surf.tbl", {}
if fs.exists(STORE) then
  local f = fs.open(STORE, "r")
  marks = textutils.unserialize(f.readAll()) or {}
  f.close()
end
local TOP, VIEW, CW = 4, H - 5, W - 1  -- rows above page, page height and width
local fwd, busy, frame = {}, false, 1
local url, title, lines, links = "home", "Surf", {}, {}
local scroll, sel, back, typed, running = 0, 0, {}, {}, true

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

local function pause()
  os.queueEvent("web_yield")
  os.pullEvent("web_yield")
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

local function put(x, y, s, fg, bg)
  term.setCursorPos(x, y)
  term.setTextColor(fg or colors.black)
  term.setBackgroundColor(bg or colors.lightGray)
  term.write(s)
end

local function bar(y, bg) put(1, y, (" "):rep(W), colors.black, bg) end

local FAVS = { { "FrogFind", "http://frogfind.com/" }, { "68k News", "http://68k.news/" },
  { "CNN", "https://lite.cnn.com/" }, { "NPR", "https://text.npr.org/" } }

local function buttons()
  local wide = W >= 45
  local list = {
    { wide and "\17 Back" or "\17", "back", #back > 0 },
    { wide and "Fwd \16" or "\16", "fwd", #fwd > 0 },
    { wide and "Reload" or "R", "reload", url ~= "home" },
    { wide and "Home" or "H", "home", true },
    { wide and "Search" or "S", "search", true },
    { wide and "Open" or "G", "open", true },
  }
  local x = 2
  for _, btn in ipairs(list) do
    btn.x = x
    x = x + #btn[1] + (wide and 2 or 1)
  end
  return list
end

local function status(msg)
  bar(H)
  put(2, H, msg:sub(1, W - 3))
  put(W, H, "/", colors.gray)
end

local function draw()
  win.setVisible(false)
  term.setCursorBlink(false)
  -- title bar with pinstripes and close box
  bar(1)
  put(1, 1, ("\140"):rep(W), colors.gray)
  put(2, 1, "\7", colors.black, colors.white)
  local name = " " .. (title or "Surf"):sub(1, W - 16) .. " - Surf "
  put(math.max(4, math.floor((W - #name) / 2) + 1), 1, name:sub(1, W - 5))
  -- toolbar and throbber
  bar(2)
  for _, btn in ipairs(buttons()) do put(btn.x, 2, btn[1], btn[3] and colors.black or colors.gray) end
  put(W - 2, 2, " " .. (busy and ({ "|", "/", "-", "\\" })[frame] or "S") .. " ", colors.white, colors.blue)
  -- address bar
  bar(3)
  put(2, 3, "Address:")
  local shown = url == "home" and "surf:home" or url
  put(11, 3, (" " .. shown .. (" "):rep(W)):sub(1, W - 11), colors.black, colors.white)
  -- favorites bar
  bar(4)
  local x = 2
  for _, fav in ipairs(FAVS) do
    if x + #fav[1] <= W then put(x, 4, fav[1], colors.blue) end
    x = x + #fav[1] + 3
  end
  -- page
  for y = 1, VIEW do
    bar(TOP + y, colors.white)
    term.setCursorPos(1, TOP + y)
    for _, seg in ipairs(lines[y + scroll] or {}) do
      local on = seg[2] and seg[2] == sel
      term.setBackgroundColor(on and colors.blue or colors.white)
      term.setTextColor(on and colors.white or seg[2] and colors.blue or colors.black)
      term.write(seg[1])
    end
    put(W, TOP + y, "\127", colors.gray)
  end
  -- scroll bar
  local max = math.max(0, #lines - VIEW)
  put(W, TOP + 1, "\30")
  put(W, TOP + VIEW, "\31")
  if max > 0 and VIEW > 2 then
    put(W, TOP + 2 + math.floor(scroll / max * (VIEW - 3) + 0.5), " ", colors.black, colors.blue)
  end
  status(sel > 0 and links[sel] or busy or "Done")
  win.setVisible(true)
end

local function fetch(target)
  for _ = 1, 6 do
    local res, err, bad = http.get({ url = target, binary = true, redirect = false,
      headers = { ["User-Agent"] = "Surf/1.0 (text browser)", ["Accept"] = "text/html,text/plain" } })
    res = res or bad
    if not res then return nil, err end
    local head = {}
    for k, v in pairs(res.getResponseHeaders()) do head[k:lower()] = v end
    local code = res.getResponseCode()
    if code >= 300 and code < 400 and head.location then
      res.close()
      target = resolve(target, head.location)
      if not target then return nil, "Bad redirect" end
    else
      local body = res.readAll() or ""
      res.close()
      return body:sub(1, target:match("%.dfpwm") and 3000000 or 300000), (head["content-type"] or ""):lower(), target
    end
  end
  return nil, "Too many redirects"
end

local function home()
  url, scroll, sel = "home", 0, 0
  local saved = ""
  for _, m in ipairs(marks) do
    saved = saved .. '<p><a href="' .. m.url .. '">' .. m.title:gsub("&", "&amp;"):gsub("<", "&lt;") .. "</a></p>"
  end
  if saved ~= "" then saved = "<h2>Bookmarks</h2>" .. saved end
  render([[<title>Welcome</title><h1>Welcome to Surf</h1><p>Click the address bar to type an address or search words.</p>
    <p><a href="http://frogfind.com/">FrogFind search</a></p>
    <p><a href="http://68k.news/">68k News - headlines</a></p>
    <p><a href="https://lite.cnn.com/">CNN Lite</a></p>
    <p><a href="https://text.npr.org/">NPR text</a></p>
    <p>Arrows or wheel - scroll. Tab, Enter - follow a link. Backspace - back. F - forward. R - reload. G - address. S - search. H - home. B - bookmark. P - print. Q - quit.</p>]] .. saved,
    "http://home/")
end

-- .dfpwm links play on a speaker, any key or click stops
local function play(data)
  local speaker = peripheral.find("speaker")
  if not speaker then return "No speaker attached" end
  status("Playing... press a key to stop")
  parallel.waitForAny(function()
    local decoder = dfpwm.make_decoder()
    for i = 1, #data, 16384 do
      local buffer = decoder(data:sub(i, i + 16383))
      while not speaker.playAudio(buffer) do os.pullEvent("speaker_audio_empty") end
    end
    os.pullEvent("speaker_audio_empty")
  end, function()
    repeat
      local ev, _, held = os.pullEvent()
    until ev == "mouse_click" or (ev == "key" and not held)
  end)
  speaker.stop()
end

-- .nfp and .nft links are shown as pictures
local function picture(data, kind)
  term.setBackgroundColor(colors.black)
  term.clear()
  if kind == "nft" then
    nft.draw(nft.parse(data), 1, 1)
  else
    paintutils.drawImage(paintutils.parseImage(data), 1, 1)
  end
  repeat local ev = os.pullEvent() until ev == "key" or ev == "mouse_click"
end

local function load(target)
  if target == "home" then home() return true end
  busy = "Opening " .. target
  draw()
  local timer = os.startTimer(0.2)
  local body, kind, final
  -- spin the throbber while the page is on its way
  parallel.waitForAny(function() body, kind, final = fetch(target) end, function()
    while true do
      local _, id = os.pullEvent("timer")
      if id == timer then
        frame = frame % 4 + 1
        put(W - 1, 2, ({ "|", "/", "-", "\\" })[frame], colors.white, colors.blue)
        timer = os.startTimer(0.2)
      end
    end
  end)
  busy = false
  local function fail(msg) status(msg) sleep(2) return false end
  if not body then return fail("Error: " .. tostring(kind)) end
  local ext = final:match("^[^?]*%.(%a+)")
  ext = ext and ext:lower()
  if ext == "dfpwm" then
    local err = play(body)
    if err then return fail(err) end
    return false
  elseif ext == "nfp" or ext == "nft" then
    picture(body, ext)
    return false
  end
  if not (kind == "" or kind:find("text") or kind:find("html") or kind:find("xml") or kind:find("json")) then
    return fail("Cannot show " .. kind)
  end
  local cp1251 = (kind .. body:sub(1, 2000):lower()):find("windows%-1251") ~= nil
  body = decode(body, cp1251)
  if kind:find("text/plain") or kind:find("json") then
    body = "<p>" .. body:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub("\n", "<br>")
  end
  render(body, final)
  url, scroll, sel = final, 0, 0
  return true
end

local function open(target)
  local previous = { url, scroll }
  if load(target) then
    back[#back + 1] = previous
    fwd = {}
  end
end

local function travel(from, to)
  local item = from[#from]
  if not item then return end
  local here = { url, scroll }
  if load(item[1]) then
    from[#from] = nil
    to[#to + 1] = here
    scroll = item[2]
  end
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
  open(s)
end

local function ask(label)
  bar(3)
  put(2, 3, label)
  term.setCursorPos(#label + 3, 3)
  term.setBackgroundColor(colors.white)
  term.write((" "):rep(W - #label - 3))
  term.setCursorPos(#label + 3, 3)
  term.setCursorBlink(true)
  local words = {}
  for _, f in ipairs(FAVS) do words[#words + 1] = f[2] end
  for _, m in ipairs(marks) do words[#words + 1] = m.url end
  for _, t in ipairs(typed) do words[#words + 1] = t end
  local s = read(nil, typed, function(text) return completion.choice(text, words) end)
  if s and s ~= "" then
    typed[#typed + 1] = s
    go(s)
  end
end

local function move(n)
  scroll = math.max(0, math.min(scroll + n, #lines - VIEW))
end

local function nextLink()
  if #links == 0 then return end
  sel = sel % #links + 1
  for n, l in ipairs(lines) do
    for _, seg in ipairs(l) do
      if seg[2] == sel then
        if n <= scroll or n > scroll + VIEW then scroll = 0 move(n - 2) end
        return
      end
    end
  end
end

local function bookmark()
  if url == "home" then return end
  for _, m in ipairs(marks) do
    if m.url == url then return end
  end
  marks[#marks + 1] = { url = url, title = title or url }
  local f = fs.open(STORE, "w")
  if not f then return end
  f.write(textutils.serialize(marks))
  f.close()
  status("Bookmark added")
  sleep(1)
end

local function printPage()
  local printer = peripheral.find("printer")
  local function note(msg) status(msg) sleep(2) end
  if not printer then return note("No printer attached") end
  status("Printing...")
  local text = {}
  for _, l in ipairs(lines) do
    local row = ""
    for _, seg in ipairs(l) do row = row .. seg[1] end
    text[#text + 1] = row
  end
  if not printer.newPage() then return note("Check paper and ink") end
  local pw, ph = printer.getPageSize()
  local y = 1
  for _, row in ipairs(strings.wrap(table.concat(text, "\n"), pw)) do
    if y > ph then
      if not (printer.endPage() and printer.newPage()) then return note("Printer is full or empty") end
      y = 1
    end
    printer.setCursorPos(1, y)
    printer.write(row)
    y = y + 1
  end
  printer.setPageTitle(title or "Surf")
  note(printer.endPage() and "Printed" or "Printer output is full")
end

local function act(what)
  if what == "mark" then bookmark()
  elseif what == "print" then printPage()
  elseif what == "back" then travel(back, fwd)
  elseif what == "fwd" then travel(fwd, back)
  elseif what == "reload" and url ~= "home" then
    local at = scroll
    if load(url) then scroll = 0 move(at) end
  elseif what == "home" then open("home")
  elseif what == "open" then ask("Address:")
  elseif what == "search" then ask("Search:") end
end

local function click(x, y)
  if y == 1 then
    if x <= 3 then running = false end
  elseif y == 2 then
    for _, btn in ipairs(buttons()) do
      if x >= btn.x and x < btn.x + #btn[1] then act(btn[2]) return end
    end
  elseif y == 3 then act("open")
  elseif y == 4 then
    local at = 2
    for _, fav in ipairs(FAVS) do
      if x >= at and x < at + #fav[1] then open(fav[2]) return end
      at = at + #fav[1] + 3
    end
  elseif y < H then
    local row = y - TOP
    if x == W then
      if row == 1 then move(-1) elseif row == VIEW then move(1)
      else move(row <= VIEW / 2 and -VIEW or VIEW) end
      return
    end
    local at = 0
    for _, seg in ipairs(lines[row + scroll] or {}) do
      if x > at and x <= at + #seg[1] and seg[2] then open(links[seg[2]]) return end
      at = at + #seg[1]
    end
  end
end

-- letter keys act on release, so the letter is not typed into the input field
local HOT = { [keys.g] = "open", [keys.s] = "search", [keys.h] = "home", [keys.f] = "fwd", [keys.r] = "reload", [keys.b] = "mark", [keys.p] = "print" }

local function main()
home()
if args[1] then go(table.concat(args, " ")) end
while running do
  draw()
  local ev, a, b, c = os.pullEvent()
  if ev == "mouse_scroll" then move(a * 3)
  elseif ev == "mouse_click" then click(b, c)
  elseif ev == "key_up" then
    if a == keys.q then running = false elseif HOT[a] then act(HOT[a]) end
  elseif ev == "key" then
    if a == keys.up then move(-1)
    elseif a == keys.down then move(1)
    elseif a == keys.pageUp then move(-VIEW)
    elseif a == keys.pageDown or a == keys.space then move(VIEW)
    elseif a == keys.backspace then act("back")
    elseif a == keys.tab then nextLink()
    elseif a == keys.enter and links[sel] then open(links[sel]) end
  elseif ev == "term_resize" then
    W, H = screen.getSize()
    VIEW, CW = H - 5, W - 1
    win.reposition(1, 1, W, H)
  end
end
end

term.redirect(win)
local ok, err = pcall(main)
term.redirect(screen)
term.setBackgroundColor(colors.black)
term.setTextColor(colors.white)
term.clear()
term.setCursorPos(1, 1)
if not ok and err ~= "Terminated" then printError(err) end
