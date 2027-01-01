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

-- Cyrillic: the CC font has none, so it is drawn with a 5-pixel-high font made of teletext blocks.
-- In this mode bytes 128..159 stand for the 32 letters A..YA (YO is shown as E).
local russian = true
local NAMES = {}
for s in ("A,B,V,G,D,E,Zh,Z,I,Y,K,L,M,N,O,P,R,S,T,U,F,Kh,Ts,Ch,Sh,Shch,',Y,',E,Yu,Ya,"):gmatch("([^,]*),") do
  NAMES[#NAMES + 1] = s
end

local FONT = {}  -- each glyph: width, then five rows as bit masks
local function def(ch, w, a, b, c, d, e) FONT[ch] = { w, a, b, c, d, e } end
do
  local cyr = "3 2 5 7 5 5;3 7 4 6 5 6;3 6 5 6 5 6;3 7 4 4 4 4;5 14 10 10 31 17;3 7 4 6 4 7;5 21 21 14 21 21;3 6 1 2 1 6;"
    .. "4 9 9 11 13 9;4 6 0 9 11 13;3 5 5 6 5 5;3 3 5 5 5 5;5 17 27 21 17 17;3 5 5 7 5 5;3 2 5 5 5 2;3 7 5 5 5 5;"
    .. "3 6 5 6 4 4;3 3 4 4 4 3;3 7 2 2 2 2;3 5 5 3 1 6;5 14 21 21 14 4;3 5 5 2 5 5;4 10 10 10 15 1;3 5 5 3 1 1;"
    .. "5 21 21 21 21 31;5 21 21 21 31 1;4 12 4 6 5 6;5 17 17 25 21 25;3 4 4 6 5 6;3 6 1 3 1 6;5 18 21 29 21 18;3 3 5 3 5 5;"
  local n = 128
  for one in cyr:gmatch("[^;]+") do
    local v = {}
    for d in one:gmatch("%d+") do v[#v + 1] = tonumber(d) end
    FONT[string.char(n)] = v
    n = n + 1
  end
  local function set(chars, list)
    local i = 1
    for one in list:gmatch("[^;]+") do
      local v = {}
      for d in one:gmatch("%d+") do v[#v + 1] = tonumber(d) end
      FONT[chars:sub(i, i)] = v
      i = i + 1
    end
  end
  set("ABCDEFGHIJKLMNOPQRSTUVWXYZ", "3 2 5 7 5 5;3 6 5 6 5 6;3 3 4 4 4 3;3 6 5 5 5 6;3 7 4 6 4 7;3 7 4 6 4 4;3 3 4 5 5 3;"
    .. "3 5 5 7 5 5;3 7 2 2 2 7;3 1 1 1 5 2;3 5 5 6 5 5;3 4 4 4 4 7;5 17 27 21 17 17;4 9 13 11 9 9;3 2 5 5 5 2;3 6 5 6 4 4;"
    .. "3 2 5 5 6 3;3 6 5 6 5 5;3 3 4 2 1 6;3 7 2 2 2 2;3 5 5 5 5 7;3 5 5 5 5 2;5 17 17 21 27 17;3 5 5 2 5 5;3 5 5 2 2 2;3 7 1 2 4 7")
  set("0123456789", "3 7 5 5 5 7;3 2 6 2 2 7;3 6 1 2 4 7;3 6 1 2 1 6;3 5 5 7 1 1;3 7 4 6 1 6;3 3 4 6 5 2;3 7 1 2 2 2;3 2 5 2 5 2;3 2 5 3 1 6")
  set(".,!:'?-()\"/*+=%_<>[]", "1 0 0 0 0 1;2 0 0 0 1 2;1 1 1 1 0 1;1 0 1 0 1 0;1 1 1 0 0 0;3 6 1 2 0 2;3 0 0 7 0 0;2 1 2 2 2 1;"
    .. "2 2 1 1 1 2;3 5 5 0 0 0;3 1 1 2 4 4;3 0 5 2 5 0;3 0 2 7 2 0;3 0 7 0 7 0;3 5 1 2 4 5;3 0 0 0 0 7;3 1 2 4 2 1;3 4 2 1 2 4;2 3 2 2 2 3;2 3 1 1 1 3")
  def(";", 2, 0, 1, 0, 1, 2)
  def(" ", 2, 0, 0, 0, 0, 0)
end

local function font(ch) return FONT[ch] or FONT[ch:upper()] or FONT["?"] end

-- width in pixels, including the gap after every letter
local function width(s)
  local n = 0
  for ch in s:gmatch(".") do n = n + font(ch)[1] + 1 end
  return n
end

local function latin(s)
  return (s:gsub("[\128-\159]", function(c) return NAMES[c:byte() - 127]:lower() end))
end

-- one line of text segments becomes two rows of teletext characters
local function bigRows(line, cols)
  local pix, linkAt, plain, x = { {}, {}, {}, {}, {} }, {}, "", 0
  for _, seg in ipairs(line) do
    plain = plain .. latin(seg[1])
    for ch in seg[1]:gmatch(".") do
      local g = font(ch)
      for dx = 0, g[1] do
        linkAt[x + dx] = seg[2]
        if dx < g[1] then
          for y = 1, 5 do
            if math.floor(g[y + 1] / 2 ^ (g[1] - 1 - dx)) % 2 == 1 then pix[y][x + dx] = true end
          end
        end
      end
      x = x + g[1] + 1
    end
  end
  local rows = { {}, {} }
  for cy = 0, 1 do
    for cx = 0, math.min(cols, math.ceil(x / 2)) - 1 do
      local link = linkAt[cx * 2] or linkAt[cx * 2 + 1]
      local ink = link and colors.blue or colors.black
      local function lit(n)
        local row = pix[cy * 3 + math.floor(n / 2) + 1]
        return row ~= nil and row[cx * 2 + n % 2] == true
      end
      local last, bits = lit(5), 0
      for n = 0, 4 do
        if lit(n) ~= last then bits = bits + 2 ^ n end
      end
      rows[cy + 1][cx + 1] = { string.char(128 + bits), link, last and colors.white or ink,
        last and ink or colors.white, img = true, font = true }
    end
  end
  if rows[1][1] then rows[1][1].plain = plain end
  return rows
end

local function native() return settings and settings.get("slimeos.language") == "ru" end
local function glyph(n)
  if native() then  -- the font pack keeps Cyrillic at the Windows-1251 codes
    if n >= 0x410 and n <= 0x44F then return string.char(192 + n - 0x410) end
    if n == 0x401 then return "\168" elseif n == 0x451 then return "\184" end
  end
  if russian then
    if n >= 0x410 and n <= 0x44F then return string.char(128 + (n - 0x410) % 32) end
    if n == 0x401 or n == 0x451 then return string.char(133) end
  end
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
      if b == 168 then return glyph(0x401) elseif b == 184 then return glyph(0x451) end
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

-- pictures: PNG, NFP and NFT, drawn with 2x3 teletext pixels
local inflate
do
local a,b,c=string.byte,string.char,math.floor
local d=table.concat
local q={}for g=0,32 do q[g]=2^g end;local r={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}local s={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}local t={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}local u={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}local v={16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}local w={}for g=0,255 do w[g]=b(g)end;local function x(y,l,z)z=z or 0;local A,B,C={},{},{}for D=0,15 do A[D]=0 end;for E=0,l-1 do local F=y[z+E]A[F]=A[F]+1 end;C[1]=0;for D=1,14 do C[D+1]=C[D]+A[D]end;for E=0,l-1 do local F=y[z+E]if F~=0 then B[C[F]]=E;C[F]=C[F]+1 end end;return{count=A,symbol=B}end;local G,H;local function I()if not G then local F={}for g=0,143 do F[g]=8 end;for g=144,255 do F[g]=9 end;for g=256,279 do F[g]=7 end;for g=280,287 do F[g]=8 end;G=x(F,288)local o={}for g=0,29 do o[g]=5 end;H=x(o,30)end;return G,H end;local function J(K)local L,M,N=1,0,0;local k,l={},0;local j,O,P={},"",0;local Q=8192;local function R()local S=d(k,"",1,l)j[#j+1]=S;O=O..S;P=P+l;l=0 end;local function T(U)local V=M;while N<U do local m=a(K,L)if not m then error("unexpected end of compressed data",0)end;L=L+1;V=V+m*q[N]N=N+8 end;M=c(V/q[U])N=N-U;return V%q[U]end;local function W(X)local A,B=X.count,X.symbol;local Y,Z,_=0,0,0;for D=1,15 do Y=Y+T(1)local n=A[D]if Y-n<Z then return B[_+Y-Z]end;_=_+n;Z=(Z+n)*2;Y=Y*2 end;error("invalid Huffman code",0)end;local function a0(a1,a2)while true do local E=W(a1)if E<256 then l=l+1;k[l]=w[E]if l==Q then R()end elseif E==256 then return else E=E-256;if not r[E]then error("invalid length symbol",0)end;local D=r[E]+T(s[E])local a3=W(a2)+1;if not t[a3]then error("invalid distance symbol",0)end;local a4=t[a3]+T(u[a3])if a4>P+l then error("distance too far back",0)end;for a5=1,D do l=l+1;local a6=l-a4;if a6>0 then k[l]=k[a6]else k[l]=w[a(O,P+a6)]end;if l==Q then R()end end end end end;local function a7()local a8,a9,aa=T(5)+257,T(5)+1,T(4)+4;local y={}for g=0,18 do y[g]=0 end;for g=1,aa do y[v[g]]=T(3)end;local ab=x(y,19)local ac=0;while ac<a8+a9 do local E=W(ab)if E<16 then y[ac]=E;ac=ac+1 else local ad,ae=0,0;if E==16 then ad=y[ac-1]ae=3+T(2)elseif E==17 then ae=3+T(3)else ae=11+T(7)end;for a5=1,ae do y[ac]=ad;ac=ac+1 end end end;return x(y,a8,0),x(y,a9,a8)end;local af;repeat af=T(1)local ag=T(2)if ag==0 then M,N=0,0;local D=a(K,L)+a(K,L+1)*256;L=L+4;for g=0,D-1 do l=l+1;k[l]=w[a(K,L+g)]if l==Q then R()end end;L=L+D elseif ag==1 then a0(I())elseif ag==2 then a0(a7())else error("invalid block type",0)end until af==1;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;
inflate=J
end

local images, wanted, loading = {}, {}, nil  -- cache by address, queue, current download

local function u32(s, i)
  local a, b, c, d = s:byte(i, i + 3)
  return a * 16777216 + b * 65536 + c * 256 + d
end

local PAL
local function nearest(r, g, b)
  if not PAL then
    PAL = {}
    for n = 0, 15 do
      local pr, pg, pb = term.nativePaletteColor(2 ^ n)
      PAL[#PAL + 1] = { 2 ^ n, pr * 255, pg * 255, pb * 255 }
    end
  end
  local best, col = math.huge, 1
  for _, p in ipairs(PAL) do
    local d = 3 * (r - p[2]) ^ 2 + 6 * (g - p[3]) ^ 2 + (b - p[4]) ^ 2
    if d < best then best, col = d, p[1] end
  end
  return col
end

-- returns { w, h, pixels = {colour, ...} } or nil and a reason
local function png(data)
  if data:sub(1, 8) ~= "\137PNG\r\n\26\n" then return nil, "not a PNG" end
  local pos, idat, plte, trns, w, h, depth, kind, lace = 9, {}, nil, nil
  while pos + 7 <= #data do
    local len, tag = u32(data, pos), data:sub(pos + 4, pos + 7)
    local body = data:sub(pos + 8, pos + 7 + len)
    if tag == "IHDR" then
      w, h = u32(body, 1), u32(body, 5)
      depth, kind, lace = body:byte(9), body:byte(10), body:byte(13)
    elseif tag == "PLTE" then plte = body
    elseif tag == "tRNS" then trns = body
    elseif tag == "IDAT" then idat[#idat + 1] = body
    elseif tag == "IEND" then break end
    pos = pos + 12 + len
  end
  if not w or lace ~= 0 or depth > 8 then return nil, "unsupported PNG" end
  if w < 1 or h < 1 or w * h > 250000 then return nil, "picture is too big" end
  local channels = ({ [0] = 1, [2] = 3, [3] = 1, [4] = 2, [6] = 4 })[kind]
  if not channels then return nil, "unsupported PNG" end
  local raw = inflate(table.concat(idat):sub(3))
  pause()
  local stride = math.ceil(w * channels * depth / 8)
  local bpp = math.max(1, math.floor(channels * depth / 8))
  local prev, out, cache, at = {}, {}, {}, 1
  for y = 1, h do
    local filter, row = raw:byte(at), { raw:byte(at + 1, at + stride) }
    at = at + stride + 1
    for i = 1, stride do
      local left, up, corner = i > bpp and row[i - bpp] or 0, prev[i] or 0, i > bpp and prev[i - bpp] or 0
      local add = 0
      if filter == 1 then add = left
      elseif filter == 2 then add = up
      elseif filter == 3 then add = math.floor((left + up) / 2)
      elseif filter == 4 then
        local p = left + up - corner
        local pa, pb, pc = math.abs(p - left), math.abs(p - up), math.abs(p - corner)
        add = (pa <= pb and pa <= pc) and left or pb <= pc and up or corner
      end
      row[i] = (row[i] + add) % 256
    end
    prev = row
    for x = 0, w - 1 do
      local r, g, b, alpha = 0, 0, 0, 255
      if depth < 8 then
        local bit = x * depth
        local v = math.floor(row[math.floor(bit / 8) + 1] / 2 ^ (8 - depth - bit % 8)) % 2 ^ depth
        if kind == 3 then r, g, b = plte:byte(v * 3 + 1, v * 3 + 3) alpha = trns and trns:byte(v + 1) or 255
        else r = v * 255 / (2 ^ depth - 1) g, b = r, r end
      else
        local i = x * channels + 1
        if kind == 2 then r, g, b = row[i], row[i + 1], row[i + 2]
        elseif kind == 6 then r, g, b, alpha = row[i], row[i + 1], row[i + 2], row[i + 3]
        elseif kind == 3 then
          local v = row[i]
          r, g, b = plte:byte(v * 3 + 1, v * 3 + 3)
          alpha = trns and trns:byte(v + 1) or 255
        else
          r = row[i] g, b = r, r
          if kind == 4 then alpha = row[i + 1] end
        end
      end
      local col = colors.white
      if alpha >= 128 then
        local key = r * 65536 + g * 256 + b
        col = cache[key]
        if not col then col = nearest(r, g, b) cache[key] = col end
      end
      out[#out + 1] = col
    end
    if y % 32 == 0 then pause() end
  end
  return { w = w, h = h, pixels = out }
end

-- turn a picture into page lines no wider than cols characters
local function cells(img, cols, link)
  local rows = {}
  if img.rows then  -- NFT is already made of characters
    for y, r in ipairs(img.rows) do
      local row = {}
      for x = 1, math.min(#r, cols) do row[x] = { r[x][1], link, r[x][3], r[x][4], img = true } end
      rows[y] = row
    end
    return rows
  end
  local pw = math.min(img.w, cols * 2)
  local ph = math.max(1, math.floor(img.h * pw / img.w + 0.5))
  local function pixel(x, y)
    if x >= pw or y >= ph then return colors.white end
    local sx = math.floor((x + 0.5) * img.w / pw)
    local sy = math.floor((y + 0.5) * img.h / ph)
    return img.pixels[sy * img.w + sx + 1] or colors.white
  end
  for cy = 0, math.ceil(ph / 3) - 1 do
    local row = {}
    for cx = 0, math.ceil(pw / 2) - 1 do
      local px, count = {}, {}
      for n = 0, 5 do
        local col = pixel(cx * 2 + n % 2, cy * 3 + math.floor(n / 2))
        px[n + 1] = col
        count[col] = (count[col] or 0) + 1
      end
      local one, two
      for col, n in pairs(count) do
        if not one or n > count[one] then one, two = col, one
        elseif not two or n > count[two] then two = col end
      end
      two = two or one
      local last = px[6] == two and two or one
      local other = last == one and two or one
      local bits = 0
      for n = 1, 5 do
        if other ~= last and px[n] == other then bits = bits + 2 ^ (n - 1) end
      end
      row[cx + 1] = { string.char(128 + bits), link, other, last, img = true }
    end
    rows[#rows + 1] = row
    if cy % 16 == 15 then pause() end
  end
  return rows
end

local function picture(data, ext)
  if ext == "png" then return png(data) end
  if ext == "nft" then
    if not nft then return nil, "no NFT support" end
    local rows = {}
    for y, l in ipairs(nft.parse(data)) do
      local row = {}
      for i = 1, #l.text do
        row[i] = { l.text:sub(i, i), nil, colors.fromBlit(l.foreground:sub(i, i)) or colors.black,
          colors.fromBlit(l.background:sub(i, i)) or colors.white }
      end
      rows[y] = row
    end
    return { rows = rows }
  end
  local parsed = paintutils.parseImage(data)
  local w = 0
  for _, l in ipairs(parsed) do w = math.max(w, #l) end
  if w == 0 then return nil, "empty picture" end
  local out = {}
  for y, l in ipairs(parsed) do
    for x = 1, w do out[(y - 1) * w + x] = (l[x] and l[x] ~= 0) and l[x] or colors.white end
  end
  return { w = w, h = #parsed, pixels = out }
end

local KIND = { png = true, nfp = true, nft = true }
local function extension(address)
  local e = address:match("^[^?]*%.(%a+)")
  return e and e:lower()
end

local BLOCK = { p = true, div = true, br = true, li = true, tr = true, ul = true, ol = true, table = true,
  h1 = true, h2 = true, h3 = true, h4 = true, h5 = true, h6 = true, hr = true, pre = true,
  article = true, section = true, header = true, footer = true, nav = true, blockquote = true, form = true }

local function render(html, base)
  lines, links, title, wanted = {}, {}, nil, {}
  local line, x, space, link = {}, 0, false, nil
  local big = russian and not native() and (html:find("[\128-\159]") or html:find("&#1[01]%d%d;")) ~= nil
  local limit, gapWidth = big and CW * 2 or CW, big and 3 or 1
  local function size(s) return big and width(s) or #s end
  local function put(segments)
    if big then
      for _, row in ipairs(bigRows(segments, CW)) do lines[#lines + 1] = row end
    else
      lines[#lines + 1] = segments
    end
  end
  local function newline(blank)
    if x > 0 then put(line) end
    if blank and lines[#lines] and #lines[#lines] > 0 then lines[#lines + 1] = {} end
    line, x, space = {}, 0, false
  end
  local function add(word)
    local gap = (space and x > 0) and gapWidth or 0
    if x + gap + size(word) > limit then newline() gap = 0 end
    if gap > 0 then line[#line + 1] = { " " } x = x + gap end
    while size(word) > limit do
      local n = #word - 1
      while n > 1 and size(word:sub(1, n)) > limit do n = n - 1 end
      put({ { word:sub(1, n), link } })
      word = word:sub(n + 1)
    end
    line[#line + 1] = { word, link }
    x = x + size(word)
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
    if intitle then title = latin(entities(chunk)) elseif chunk ~= "" then text(chunk) end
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
      local src = attr:match('%ssrc%s*=%s*"([^"]*)"') or attr:match("%ssrc%s*=%s*'([^']*)'")
      local target = src and resolve(base, entities(src))
      local ext = target and extension(target)
      local img = target and images[target]
      if img then
        newline()
        for _, row in ipairs(cells(img, CW, link)) do lines[#lines + 1] = row end
      else
        if ext and KIND[ext] and img == nil and #wanted < 8 then wanted[#wanted + 1] = target end
        if alt then text(" [" .. alt .. "] ") end
      end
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
    <p>G address, S search, H home, R reload, F forward, Backspace back, B bookmark, P print, T translit.</p>]] .. saved
end

-- rebuild the page, also after the window is resized
local function layout()
  if page.image then
    lines, links, title, wanted = cells(page.image, CW), {}, "Picture", {}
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

local function fetch()
  if loading then return end
  for _, address in ipairs(wanted) do
    if images[address] == nil then
      loading = address
      http.request({ url = address, binary = true,
        headers = { ["User-Agent"] = "Surf/1.0", ["Accept"] = "image/png,*/*" } })
      return
    end
  end
end

-- a failed picture is remembered as false, so it is not asked for again
local function pictureArrived(ok, res)
  local address = loading
  loading = nil
  local img = false
  if res then
    local body = ok and res.readAll()
    res.close()
    if body and #body <= 400000 then
      local good, decoded = pcall(picture, body, extension(address))
      img = good and decoded or false
    end
  end
  images[address] = img
  if img and page and not page.image then layout() end
  fetch()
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
    if action == "reload" then images = {} end
    show(html, final, image)
    fetch()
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
  elseif KIND[ext] then
    local good, img, why = pcall(picture, body, ext)
    if good and img then commit(final, nil, img)
    else note = "Cannot show picture: " .. tostring(good and why or img) end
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
  if loading and address == loading and not (pending and address == pending.url) then
    if event == "http_success" then pictureArrived(true, res)
    else pictureArrived(false, errRes) end
    return true
  end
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
    for _, seg in ipairs(l) do
      if seg.plain then row = row .. seg.plain elseif not seg.img then row = row .. latin(seg[1]) end
    end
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
  elseif what == "print" then printPage()
  elseif what == "lang" then
    russian = not russian
    if url == HOME then navigate(HOME, "reload") else navigate(url, "reload") end
  end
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
    if page then layout() fetch() end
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
  c.raw = true
  c.raw = true
  for y = 1, VIEW do
    local at = 1
    for _, seg in ipairs(lines[y + scroll] or {}) do
      local on = seg[2] and seg[2] == sel
      if at <= CW then
        local fg, bg = on and white or seg[3] or seg[2] and colors.blue or black, on and colors.blue or seg[4] or white
        if on and seg.font then
          fg, bg = seg[3] == white and colors.blue or white, seg[4] == white and colors.blue or white
        end
        c:text(at, 3 + y, seg[1]:sub(1, CW - at + 1), fg, bg)
      end
      at = at + #seg[1]
    end
  end
  c.raw = false
  c.raw = false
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

local HOT = { g = "open", s = "search", h = "home", f = "fwd", r = "reload", b = "mark", p = "print", t = "lang" }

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
