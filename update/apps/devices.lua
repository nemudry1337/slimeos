local screen, wm, D = ...
local ROWS = 4
local badges = {
monitor  = { "TV", colors.white, colors.cyan },
printer  = { "PR", colors.white, colors.orange },
drive    = { "FD", colors.white, colors.blue },
modem    = { "MD", colors.white, colors.green },
speaker  = { "SP", colors.white, colors.purple },
computer = { "PC", colors.white, colors.gray },
}
local defaultBadge = { "DV", colors.black, colors.yellow }
local iconMaps = {
monitor = {
"KKKKKKKK",
"KCCCCCCK",
"KCLLLLCK",
"KCCCCCCK",
"KKKKKKKK",
"...KK...",
"..KKKK..",
"........",
"........",
},
printer = {
"..WWWW..",
"..WWWW..",
"KKKKKKKK",
"KLLLLLLK",
"KLLLLLLK",
"KOOKKOOK",
"KKKKKKKK",
"..WWWW..",
"........",
},
drive = {
"KKKKKKKK",
"KLLLLBBK",
"KLLLBLLK",
"KBBBBBBK",
"KWWWWWWK",
"KWWWWWWK",
"KKKKKKKK",
"........",
"........",
},
modem = {
"...KK...",
"..KGGK..",
"...KK...",
"..KKKK..",
".KEEEEK.",
".KEKKEK.",
".KKKKKK.",
"........",
"........",
},
speaker = {
".KKKKKK.",
"KLLLLLLK",
"KLKKKKLK",
"KLKPPKLK",
"KLKKKKLK",
"KLLLLLLK",
".KKKKKK.",
"........",
"........",
},
computer = {
"KKKKKKKK",
"KLLLLLLK",
"KLKKKKLK",
"KLKEKKLK",
"KLLLLLLK",
"KKKKKKKK",
".KLLLLK.",
"KKKKKKKK",
"........",
},
generic = {
".KKKKKK.",
"KYYYYYYK",
"KYKKKKYK",
"KYYKKYYK",
"KYKKKKYK",
"KYYYYYYK",
".KKKKKK.",
"........",
"........",
},
}
local iconPal = {
["."] = colors.white,
K = colors.black,
L = colors.lightGray,
G = colors.gray,
W = colors.white,
B = colors.blue,
C = colors.lightBlue,
O = colors.orange,
E = colors.lime,
P = colors.purple,
Y = colors.yellow,
}
local function drawDriverIcon(c, ox, oy, kind)
local art = iconMaps[kind] or iconMaps.generic
for cy = 0, 2 do
for cx = 0, 3 do
local p, cnt = {}, {}
for py = 0, 2 do
for px = 0, 1 do
local ch = art[cy * 3 + py + 1]:sub(cx * 2 + px + 1, cx * 2 + px + 1)
local col = iconPal[ch] or colors.white
p[#p + 1] = col
cnt[col] = (cnt[col] or 0) + 1
end
end
local first, second
for i = 1, 6 do
local v = p[i]
if not first or cnt[v] > cnt[first] then
if v ~= first then second = first; first = v end
elseif v ~= first and (not second or cnt[v] > cnt[second]) then
second = v
end
end
for i = 1, 6 do
if p[i] ~= first and p[i] ~= second then p[i] = first end
end
local bg, fg, bits = p[6], p[6], 0
for i = 1, 5 do
if p[i] ~= bg then fg = p[i]; bits = bits + 2 ^ (i - 1) end
end
c:text(ox + cx, oy + cy, string.char(128 + bits), fg, bg)
end
end
end
local function buttons(dev, width, height)
local list, x, y = {}, 2, 1
for i, a in ipairs(dev and dev.driver.actions or {}) do
local text = " " .. a.label .. " "
if x > 2 and x + #text - 1 > width - 1 then x, y = 2, y + 1 end
list[#list + 1] = { i = i, x = x, y = y, text = text }
x = x + #text + 1
end
for _, b in ipairs(list) do b.y = height - y + b.y end
return list
end
local function current(state)
local devs = D.list()
local sel
for i, d in ipairs(devs) do if d.name == state.name then sel = i end end
if not sel and devs[1] then sel, state.name = 1, devs[1].name end
return devs, sel
end
local function draw(win, c)
local s, W, H = win.state, c:width(), c:height()
local devs, sel = current(s)
c:fill(1, 1, W, H, " ", colors.black, colors.white)
if not sel then
c:fill(1, 1, W, 1, " ", colors.black, colors.lightGray)
c:text(2, 1, "Devices", colors.black, colors.lightGray)
c:text(2, 3, "No devices connected", colors.gray, colors.white)
if D.errors[1] then
c:text(2, 5, ("Bad driver: " .. D.errors[1]):sub(1, W - 2), colors.red, colors.white)
end
return
end
local first = math.floor((sel - 1) / ROWS) * ROWS
for r = 1, ROWS do
local d = devs[first + r]
if d then
local isSel = (first + r == sel)
local bg = isSel and colors.blue or colors.white
local fg = isSel and colors.white or colors.black
local b = badges[d.driver.type] or defaultBadge
c:fill(1, r, W, 1, " ", fg, bg)
c:text(1, r, b[1], b[2], b[3])
local title = d.driver.title
local side = " (" .. d.name .. ")"
local avail = math.max(0, W - 3)
if #title + #side <= avail then
c:text(4, r, title, fg, bg)
c:text(4 + #title, r, side, isSel and colors.lightBlue or colors.gray, bg)
else
c:text(4, r, (title .. side):sub(1, avail), fg, bg)
end
end
end
c:fill(1, ROWS + 1, W, 1, " ", colors.black, colors.lightGray)
local dev = devs[sel]
local hdr = " " .. dev.driver.title .. " - " .. dev.name
if #devs > ROWS then
local pager = " More " .. sel .. "/" .. #devs .. " "
c:text(1, ROWS + 1, hdr:sub(1, math.max(0, W - #pager)), colors.black, colors.lightGray)
c:text(math.max(1, W - #pager + 1), ROWS + 1, pager, colors.white, colors.blue)
else
c:text(1, ROWS + 1, hdr:sub(1, W), colors.gray, colors.lightGray)
end
local infoY = ROWS + 2
local textX = 2
if W >= 18 and H >= ROWS + 6 then
drawDriverIcon(c, 2, infoY, dev.driver.type)
textX = 7
end
local btns = buttons(dev, W, H)
local minBtnY = H + 1
for _, b in ipairs(btns) do if b.y < minBtnY then minBtnY = b.y end end
local msgY = minBtnY - 1
for i, text in ipairs(D.info(dev)) do
local iy = infoY + i - 1
if iy < msgY then
local maxLen = math.max(0, W - textX)
local k, v = tostring(text):match("^([^:]+:)(.*)$")
if k and v then
c:text(textX, iy, k:sub(1, maxLen), colors.blue, colors.white)
local vx = textX + #k
if vx <= W then
c:text(vx, iy, v:sub(1, math.max(0, W - vx + 1)), colors.black, colors.white)
end
else
c:text(textX, iy, tostring(text):sub(1, maxLen), colors.black, colors.white)
end
end
end
if msgY > infoY then
if s.message then
c:text(2, msgY, ("> " .. tostring(s.message)):sub(1, math.max(0, W - 2)), colors.blue, colors.white)
elseif D.errors[1] then
c:text(2, msgY, ("Bad driver: " .. D.errors[1]):sub(1, math.max(0, W - 2)), colors.red, colors.white)
end
end
if #btns > 0 then
c:fill(1, minBtnY, W, H - minBtnY + 1, " ", colors.black, colors.lightGray)
for idx, b in ipairs(btns) do
if idx == 1 then
c:text(b.x, b.y, b.text, colors.white, colors.blue)
else
c:text(b.x, b.y, b.text, colors.black, colors.white)
end
end
end
end
local function click(win, x, y, button)
if button ~= 1 then return end
local s, W, H = win.state, win.w - 2, win.h - 2
local devs, sel = current(s)
if not sel then return end
local first = math.floor((sel - 1) / ROWS) * ROWS
if y >= 1 and y <= ROWS and devs[first + y] then
s.name, s.message = devs[first + y].name, nil
elseif y == ROWS + 1 and #devs > ROWS then
s.name, s.message = devs[(first + ROWS) % (math.ceil(#devs / ROWS) * ROWS) + 1].name, nil
else
for _, b in ipairs(buttons(devs[sel], W, H)) do
if y == b.y and x >= b.x and x < b.x + #b.text then
s.message = D.run(devs[sel], b.i, wm)
end
end
end
end
return function()
if wm.focus("devices") then return end
local w = math.max(16, math.min(38, screen.w - 2))
local h = math.max(12, math.min(17, screen.h - 2))
wm.createWindow({ kind = "devices", title = "Devices",
x = math.floor((screen.w - w) / 2) + 1, y = 2, w = w, h = h,
minW = 22, minH = 11, resizable = false, onDraw = draw, onClick = click })
end
