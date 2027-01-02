local a, b, c, d, e = ...
local pixelbox = assert(loadfile(".slimeos/lib/pixelbox.lua"))()
-- Welcome viewer (Pixelbox). Shows the text of /Welcome! with a scroll bar
local wsurf, wx, wy, wcx, wcy
local wboxes = {}
local wterm = {
getSize = function() return 1, 1 end,
getBackgroundColor = function() return colors.white end,
setCursorPos = function(x, y) wcx, wcy = x, y end,
blit = function(t, fg, bg)
for n = 1, #t do
wsurf:text(wx + wcx + n - 2, wy + wcy - 1, t:sub(n, n), 2 ^ tonumber(fg:sub(n, n), 16), 2 ^ tonumber(bg:sub(n, n), 16))
end
end,
}
local function art(bq, x, y, w, h, fn)
local key = w .. "x" .. h
local box = wboxes[key]
if not box then
box = pixelbox.new(wterm, colors.white)
box:resize(w, h, colors.white)
wboxes[key] = box
end
for j = 1, h * 3 do
for i = 1, w * 2 do box.canvas[j][i] = fn(i, j) end
end
wsurf, wx, wy = bq, x, y
box:render()
end
local function sprite(bq, x, y, w, h, rows, ink)
art(bq, x, y, w, h, function(i, j) return ink[(rows[j] or ""):sub(i, i)] or ink["."] end)
end
local function layout(text, width)
local lines = {}
for raw in (text:gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
local kind = "text"
if raw:sub(1, 2) == "- " then kind, raw = "bullet", raw:sub(3)
elseif raw:match("%u") and not raw:match("%l") then kind = "head" end
local room = math.max(8, width - (kind == "text" and 1 or 3))
repeat
local cut = #raw
if cut > room then
local space = raw:sub(1, room + 1):match(".*() ")
cut = (space and space > 1) and space - 1 or room
end
lines[#lines + 1] = { kind, raw:sub(1, cut) }
raw = raw:sub(cut + 1):gsub("^ +", "")
if kind == "bullet" then kind = "more" end
until raw == ""
end
while #lines > 0 and lines[#lines][2] == "" do lines[#lines] = nil end
return lines
end

function c.openWelcome(edit)
if c.focus("welcome", function() return true end) then return end
local text = ""
local file = fs.open("/Welcome!", "r")
if file then text = file.readAll() or ""; file.close() end
local st = { offset = 0, max = 0, page = 1, W = 1, H = 1 }

local function scroll(to)
st.offset = math.max(0, math.min(st.max, math.floor(to + 0.5)))
end
-- scroll bar thumb, measured in sub-pixels of the track
local function thumb()
local track = st.page - 2
local size = math.max(1, math.floor(track * st.page / (st.page + st.max) + 0.5))
local top = st.max == 0 and 0 or math.floor((track - size) * st.offset / st.max + 0.5)
return top, size, track
end

local function draw(_, bq)
local W, H = bq:width(), bq:height()
st.W, st.H = W, H
bq:fill(1, 1, W, H, " ", colors.black, colors.white)
local lines = layout(text, W - 2)
st.page = math.max(3, H - 1)
st.max = math.max(0, #lines - st.page)
scroll(st.offset)
for row = 1, st.page do
local line = lines[st.offset + row]
local y = row
if line then
local kind, str = line[1], line[2]
if kind == "head" then
bq:text(2, y, str, colors.blue, colors.white)
elseif kind == "bullet" or kind == "more" then
if kind == "bullet" then bq:text(2, y, string.char(7), colors.black, colors.white) end
bq:text(4, y, str, colors.black, colors.white)
else
bq:text(2, y, str, colors.black, colors.white)
end
end
end

-- same scroll bar as the Finder windows
bq:text(W, 1, "^", colors.blue, colors.lightGray)
local top, size, track = thumb()
for n = 1, track do
local hit = n > top and n <= top + size
bq:text(W, n + 1, hit and " " or ".", hit and colors.white or colors.gray, hit and colors.blue or colors.lightGray)
end
bq:text(W, H - 1, "v", colors.blue, colors.lightGray)

bq:fill(1, H, W, 1, " ", colors.black, colors.lightGray)
bq:text(2, H, " Edit ", colors.black, colors.white)
bq:text(9, H, " Top ", colors.black, colors.white)
local more = st.offset < st.max and ("%d%%"):format(math.floor(100 * st.offset / st.max)) or "End"
bq:text(W - #more, H, more, colors.gray, colors.lightGray)
end

local win
win = c.createWindow({
kind = "welcome",
title = "Welcome!",
x = math.max(1, math.floor((b.w - math.min(44, b.w)) / 2) + 1),
y = 2,
w = math.min(44, b.w),
h = math.max(10, math.min(18, b.h - 1)),
resizable = false,
state = st,
onDraw = draw,
onClick = function(_, mx, my)
if my == st.H then
if mx >= 2 and mx <= 7 then c.closeWindow(win); edit()
elseif mx >= 9 and mx <= 13 then scroll(0) end
elseif mx == st.W then
if my == 1 then scroll(st.offset - 1)
elseif my == st.H - 1 then scroll(st.offset + 1)
else
local top, size = thumb()
local at = my - 1
if at > top and at <= top + size then st.drag = { y = my, offset = st.offset }
elseif at <= top then scroll(st.offset - st.page)
else scroll(st.offset + st.page) end
end
end
end,
onDrag = function(_, _, my)
if not st.drag then return end
local _, size, track = thumb()
if track > size then scroll(st.drag.offset + (my - st.drag.y) * st.max / (track - size)) end
end,
onMouseUp = function()
if st.drag then st.drag = nil return true end
return false
end,
onScroll = function(_, dir) scroll(st.offset + dir) end,
onKey = function(_, key)
if key == keys.up then scroll(st.offset - 1)
elseif key == keys.down then scroll(st.offset + 1)
elseif key == keys.pageUp then scroll(st.offset - st.page)
elseif key == keys.pageDown or key == keys.space then scroll(st.offset + st.page)
elseif key == keys.home then scroll(0)
elseif key == keys["end"] then scroll(st.max)
elseif key == keys.escape then c.closeWindow(win)
else return false end
return true
end,
})
end

function c.openSlimePaint()
if c.focus("slimepaint", function(f) return not f.state.isHelp end) then return end
if b.w < 34 or b.h < 19 then
a.alert("SlimePaint", "SlimePaint needs a larger screen (at least 34x19).")
return
end
local g = b.w
local h = math.max(12, b.h - 1)
local i = 1
local j = 2
local palette = {
colors.black, colors.gray, colors.lightGray, colors.white,
colors.red, colors.orange, colors.yellow, colors.lime,
colors.green, colors.cyan, colors.lightBlue, colors.blue,
colors.purple, colors.magenta, colors.pink, colors.brown,
}
local toHex, fromHex = {}, {}
for idx = 0, 15 do
local col = 2 ^ idx
local hx = string.format("%x", idx)
toHex[col] = hx
fromHex[hx] = col
end
local k = {
pixels = {},
frames = {},
curFrame = 1,
playing = false,
playNext = 0,
imageW = 0,
imageH = 0,
currentFile = nil,
currentMount = nil,
currentDiskId = nil,
dirty = false,
tool = "pencil",
fgColor = colors.black,
bgColor = colors.white,
drag = nil,
textEntry = nil,
selection = nil,
undo = {},
redo = {},
status = "Ready",
zoom = true,
ox = 0,
oy = 0,
cur = { x = 1, y = 1 },
size = 2,
statusUntil = 0,
prompt = nil,
}
local l, m = colors.black, colors.white
local n = {
{ id = "select",   label = "SEL", col = colors.cyan },
{ id = "pencil",   label = "PEN", col = colors.lime },
{ id = "brush",    label = "BRS", col = colors.yellow },
{ id = "eraser",   label = "ERS", col = colors.red },
{ id = "line",     label = "LIN", col = colors.lightBlue },
{ id = "rect",     label = "[ ]", col = colors.blue },
{ id = "fillrect", label = "[X]", col = colors.blue },
{ id = "oval",     label = "( )", col = colors.green },
{ id = "filloval", label = "(@)", col = colors.green },
{ id = "bucket",   label = "FIL", col = colors.magenta },
{ id = "spray",    label = "SPR", col = colors.purple },
{ id = "picker",   label = "PCK", col = colors.orange },
{ id = "text",     label = "TXT", col = colors.white },
}
local o = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,!?-+:/ "
local p = "2bed6bae39236b6e79a779a4396b5bed7497126a5bad49275fed5ffd2b6a6ba42b7b6bad388e74925b6f5b6a5bfd5aad5a9272a77b6f2c9762a7628e5bc9798e39aa72922aaa2ace000200142482628201c005d0041012a40000"
local function q(r)
k.status = tostring(r or "")
k.statusUntil = os.clock() + 3
end
local function s(w, ht)
local u = {}
for v = 1, ht do
u[v] = {}
for x = 1, w do u[v][x] = colors.white end
end
return u
end
local function x(y)
local z = {}
for v = 1, #y do
z[v] = {}
for w = 1, #y[v] do z[v][w] = y[v][w] end
end
return z
end
local function A(B)
local C, D = B.borderless and B.w or (B.w - 2), B.borderless and B.h or (B.h - 2)
return C, D, math.max(12, (C - 17) * 2), math.max(12, (D - 3) * 3)
end
local function E(B)
local _, _, G, H = A(B)
if k.imageW == 0 then
k.imageW, k.imageH = G, H
k.pixels = s(G, H)
return
end
local I, J = k.imageW, k.imageH
if G > I or H > J then
for v = 1, math.max(J, H) do
k.pixels[v] = k.pixels[v] or {}
for w = 1, math.max(I, G) do
if k.pixels[v][w] == nil then k.pixels[v][w] = colors.white end
end
end
k.imageW = math.max(I, G)
k.imageH = math.max(J, H)
if #k.frames == 0 then k.frames = { k.pixels }; k.curFrame = 1 end
end
end
local function setFrame(idx)
if #k.frames == 0 then k.frames = { k.pixels } end
k.curFrame = math.max(1, math.min(#k.frames, idx))
k.pixels = k.frames[k.curFrame]
k.selection = nil
end
local function K()
k.undo[#k.undo + 1] = x(k.pixels)
while #k.undo > 12 do table.remove(k.undo, 1) end
k.redo = {}
k.dirty = true
end
local function L(w, v, M)
M = M or k.pixels
return v >= 1 and v <= #M and w >= 1 and w <= #M[v]
end
local function N(M, w, v, col)
if L(w, v, M) then M[v][w] = col or colors.white end
end
local function P(M, w, v, Q, col)
Q = math.max(1, Q or 1)
local R = w - math.floor((Q - 1) / 2)
local S = v - math.floor((Q - 1) / 2)
for T = S, S + Q - 1 do
for U = R, R + Q - 1 do N(M, U, T, col) end
end
end
local function V(M, W, X, Y, Z, Q, col)
local dx, sx = math.abs(Y - W), W < Y and 1 or -1
local dy, sy = -math.abs(Z - X), X < Z and 1 or -1
local err = dx + dy
while true do
P(M, W, X, Q, col)
if W == Y and X == Z then break end
local e2 = 2 * err
if e2 >= dy then err = err + dy; W = W + sx end
if e2 <= dx then err = err + dx; X = X + sy end
end
end
local function a5(M, toolId, W, X, Y, Z, col)
local R, a7 = math.min(W, Y), math.max(W, Y)
local S, a8 = math.min(X, Z), math.max(X, Z)
if toolId == "line" then
V(M, W, X, Y, Z, 1, col)
return
end
if toolId == "rect" or toolId == "fillrect" then
for v = S, a8 do
for w = R, a7 do
if toolId == "fillrect" or w == R or w == a7 or v == S or v == a8 then
N(M, w, v, col)
end
end
end
return
end
if toolId == "oval" or toolId == "filloval" then
local cx, cy = (R + a7) / 2, (S + a8) / 2
local rx, ry = math.max(0.5, (a7 - R) / 2), math.max(0.5, (a8 - S) / 2)
local thr = math.max(0.08, 1 / math.max(rx, ry))
for v = S, a8 do
for w = R, a7 do
local nx, ny = (w - cx) / rx, (v - cy) / ry
local dd = nx * nx + ny * ny
if toolId == "filloval" and dd <= 1 then
N(M, w, v, col)
elseif toolId == "oval" and dd <= 1 and dd >= 1 - thr * 2 then
N(M, w, v, col)
end
end
end
end
end
local function af(w, v, col)
if not L(w, v) then return end
local ag = k.pixels
local target = ag[v][w]
if target == col then return end
local aj, ak = #ag[1], #ag
local al = { (v - 1) * aj + w }
local am, an = 1, 0
ag[v][w] = col
while am <= #al do
local ao = al[am]
am = am + 1
local ap = (ao - 1) % aj + 1
local aq = math.floor((ao - 1) / aj) + 1
an = an + 1
if ap > 1 and ag[aq][ap - 1] == target then ag[aq][ap - 1] = col; al[#al + 1] = ao - 1 end
if ap < aj and ag[aq][ap + 1] == target then ag[aq][ap + 1] = col; al[#al + 1] = ao + 1 end
if aq > 1 and ag[aq - 1][ap] == target then ag[aq - 1][ap] = col; al[#al + 1] = ao - aj end
if aq < ak and ag[aq + 1][ap] == target then ag[aq + 1][ap] = col; al[#al + 1] = ao + aj end
end
q("Filled " .. an)
end
local function ar(M, w, v, as, col)
local a9 = w
for at = 1, #as do
local au = as:sub(at, at):upper()
local av = o:find(au, 1, true) or o:find("?", 1, true)
local aw = tonumber(p:sub(av * 4 - 3, av * 4), 16)
for ax = 1, 5 do
for ay = 1, 3 do
if math.floor(aw / 2 ^ (15 - (ax - 1) * 3 - ay)) % 2 == 1 then
N(M, a9 + ay - 1, v + ax - 1, col)
end
end
end
a9 = a9 + 4
end
end
local function az()
if #k.undo == 0 then q("No undo") return end
k.redo[#k.redo + 1] = x(k.pixels)
k.pixels = table.remove(k.undo)
if #k.frames > 0 then k.frames[k.curFrame] = k.pixels end
k.selection = nil
k.dirty = true
q("Undo")
end
local function aA()
if #k.redo == 0 then q("No redo") return end
k.undo[#k.undo + 1] = x(k.pixels)
k.pixels = table.remove(k.redo)
if #k.frames > 0 then k.frames[k.curFrame] = k.pixels end
k.selection = nil
k.dirty = true
q("Redo")
end
local function aB(aC)
aC = tostring(aC or ""):gsub("^%s+", ""):gsub("%s+$", "")
if aC == "" then return nil end
local lo = aC:lower()
if not lo:match("%.nfp$") and not lo:match("%.nfa$") then
local ext = (#k.frames > 1) and ".nfa" or ".nfp"
aC = aC:gsub("%.[^%.]+$", "") .. ext
end
return fs.combine("", aC)
end
local function aD(aC)
aC = fs.combine("", aC or "")
for _, aE in ipairs(peripheral.getNames()) do
local aF, aG = pcall(peripheral.getType, aE)
if aF and aG == "drive" then
local aH, aI = pcall(disk.hasData, aE)
if aH and aI then
local aJ, aK = pcall(disk.getMountPath, aE)
if aJ and type(aK) == "string" and aK ~= "" then
aK = fs.combine("", aK)
if aC:sub(1, #aK + 1) == aK .. "/" then
local aL = nil
if type(disk.getID) == "function" then
local aM, aN = pcall(disk.getID, aE)
if aM then aL = aN end
end
return aK, aL, aE
end
end
end
end
end
end
local function aO(aC)
aC = aB(aC or k.currentFile or "")
if not aC then return false, "Enter a file name" end
if aC == k.currentFile and k.currentMount then
local aK, aL = aD(aC)
if aK ~= k.currentMount or (k.currentDiskId ~= nil and aL ~= k.currentDiskId) then
return false, "Floppy removed or replaced. Reinsert the same disk to save this picture."
end
end
local aP = fs.getDir(aC)
if aP ~= "" then
local aQ, aR = pcall(fs.exists, aP)
if not aQ then return false, "Cannot access the destination folder" end
if not aR then
local aS, aT = pcall(fs.makeDir, aP)
if not aS then return false, tostring(aT) end
end
end
local chunks = {}
local framesToSave = (#k.frames > 0) and k.frames or { k.pixels }
for fIdx, fr in ipairs(framesToSave) do
local aU = {}
for v = 1, #fr do
local aV = {}
for w = 1, #fr[v] do aV[w] = toHex[fr[v][w]] or "0" end
aU[v] = table.concat(aV)
end
chunks[#chunks + 1] = table.concat(aU, "\n")
end
local aW, aX = e.writeFile(aC, table.concat(chunks, "\n~\n"))
if not aW then return false, aX or "Cannot save file" end
k.currentFile = aC
k.currentMount, k.currentDiskId = aD(aC)
k.dirty = false
q("Saved " .. fs.getName(aC))
return true
end
local function aY(aC)
aC = aB(aC)
if not aC or not fs.exists(aC) or fs.isDir(aC) then return false, "NFP file not found" end
local aZ = fs.open(aC, "r")
if not aZ then return false, "Cannot read file" end
local raw = aZ.readAll()
aZ.close()
raw = raw:gsub("\r\n", "\n"):gsub("\r", "\n")
local frameLines = { {} }
for line in (raw .. "\n"):gmatch("(.-)\n") do
if line == "~" then
frameLines[#frameLines + 1] = {}
else
local fl = frameLines[#frameLines]
fl[#fl + 1] = line
end
end
while #frameLines > 1 and #frameLines[#frameLines] == 0 do table.remove(frameLines) end
local fw, ft = 0, 0
for _, fl in ipairs(frameLines) do
while #fl > 0 and fl[#fl] == "" do table.remove(fl) end
ft = math.max(ft, #fl)
for _, row in ipairs(fl) do fw = math.max(fw, #row) end
end
if fw < 1 or ft < 1 or fw > 512 or ft > 512 then return false, "Invalid NFP/NFA dimensions" end
local loadedFrames = {}
for _, fl in ipairs(frameLines) do
local ag = s(fw, ft)
for v = 1, #fl do
for w = 1, #fl[v] do
local b1 = fl[v]:sub(w, w):lower()
if fromHex[b1] then ag[v][w] = fromHex[b1] end
end
end
loadedFrames[#loadedFrames + 1] = ag
end
k.frames = loadedFrames
k.curFrame = 1
k.pixels = k.frames[1]
k.playing = false
k.imageW, k.imageH = fw, ft
k.ox, k.oy, k.cur = 0, 0, { x = 1, y = 1 }
k.undo, k.redo, k.selection = {}, {}, nil
k.currentFile = aC
k.currentMount, k.currentDiskId = aD(aC)
k.dirty = false
q("Opened " .. fs.getName(aC))
return true
end
local function b2(b3)
local b4 = k.currentFile or "Untitled.nfp"
k.prompt = { action = b3, text = b3 == "open" and (k.currentFile or "") or b4 }
end
local function b5()
if not k.pixels or k.imageW < 1 or k.imageH < 1 then q("Nothing") return false end
local b6 = nil
if peripheral and peripheral.find then
local b7, b8 = pcall(peripheral.find, "printer")
if b7 then b6 = b8 end
end
if not b6 then q("No printer") return false end
local b9, ba = c.printerDriver()
if not b9 then q(ba) return false end
local bb = k.currentFile and fs.getName(k.currentFile) or "SlimePaint"
local bc, bd, be = pcall(b9.image, b6, bb, k.pixels, k.imageW, k.imageH)
if not bc then pcall(b6.endPage) q("Print err") return false end
q(tostring(be))
return bd
end
local bf = {
File = { { "New", "new" }, { "Open...", "open" }, { "Save", "save" }, { "Save As...", "saveas" }, { "Print", "print" }, { "Revert", "revert" }, { "Quit", "quit" } },
Edit = { { "Undo", "undo" }, { "Redo", "redo" }, { "-", "-" }, { "Magnifier / 1:1", "zoomview" }, { "-", "-" }, { "Clear", "clear" }, { "Invert", "invert" } },
Sprite = { { "Flip Horiz", "flipx" }, { "Flip Vert", "flipy" }, { "Repaint BG->FG", "repaint" }, { "Repaint All", "repaintall" }, { "-", "-" }, { "Add Frame", "fadd" }, { "Clone Frame", "fdup" }, { "Delete Frame", "fdel" }, { "Play / Stop", "fplay" } },
Help = { { "Tool Guide", "help" } },
}
local bg = { "File", "Edit", "Sprite", "Help" }
local bh, B
local function bi(win, b3)
if b3 == "new" then
local _, _, G, H = A(win)
k.pixels = s(G, H)
k.frames = { k.pixels }
k.curFrame = 1
k.playing = false
k.imageW, k.imageH = G, H
k.ox, k.oy, k.cur = 0, 0, { x = 1, y = 1 }
k.undo, k.redo, k.selection = {}, {}, nil
k.currentFile, k.currentMount, k.currentDiskId = nil, nil, nil
k.dirty = false
q("New image")
elseif b3 == "open" then
b2("open")
elseif b3 == "save" then
if k.currentFile then
local bj, bk = aO(k.currentFile)
if not bj then a.alert("Save Error", tostring(bk)) end
else
b2("save")
end
elseif b3 == "saveas" then
b2("saveas")
elseif b3 == "print" then
b5()
elseif b3 == "revert" then
if k.currentFile then
local bj, bk = aY(k.currentFile)
if not bj then a.alert("Open Error", tostring(bk)) end
else
q("Not saved")
end
elseif b3 == "quit" then
c.closeWindow(win)
elseif b3 == "help" then
bh()
elseif b3 == "zoomview" then
k.zoom = not k.zoom
k.ox, k.oy = 0, 0
elseif b3 == "undo" then
az()
elseif b3 == "redo" then
aA()
elseif b3 == "clear" then
K()
k.pixels = s(k.imageW, k.imageH)
if #k.frames > 0 then k.frames[k.curFrame] = k.pixels end
k.selection = nil
q("Cleared")
elseif b3 == "invert" then
K()
for v = 1, #k.pixels do
for w = 1, #k.pixels[v] do
k.pixels[v][w] = k.pixels[v][w] == colors.white and colors.black or colors.white
end
end
q("Inverted")
elseif b3 == "flipx" then
K()
for v = 1, #k.pixels do
local row, rw = k.pixels[v], #k.pixels[v]
for w = 1, math.floor(rw / 2) do
row[w], row[rw - w + 1] = row[rw - w + 1], row[w]
end
end
q("Flipped H")
elseif b3 == "flipy" then
K()
local fh = #k.pixels
for v = 1, math.floor(fh / 2) do
k.pixels[v], k.pixels[fh - v + 1] = k.pixels[fh - v + 1], k.pixels[v]
end
q("Flipped V")
elseif b3 == "repaint" or b3 == "repaintall" then
K()
local oc, nc = k.bgColor, k.fgColor
local list = (b3 == "repaintall") and k.frames or { k.pixels }
for _, fr in ipairs(list) do
for v = 1, #fr do
for w = 1, #fr[v] do
if fr[v][w] == oc then fr[v][w] = nc end
end
end
end
q(b3 == "repaintall" and "Repainted All" or "Repainted")
elseif b3 == "fadd" then
table.insert(k.frames, k.curFrame + 1, s(k.imageW, k.imageH))
setFrame(k.curFrame + 1)
k.dirty = true
q("Frame " .. k.curFrame .. "/" .. #k.frames)
elseif b3 == "fdup" then
table.insert(k.frames, k.curFrame + 1, x(k.pixels))
setFrame(k.curFrame + 1)
k.dirty = true
q("Cloned " .. k.curFrame .. "/" .. #k.frames)
elseif b3 == "fdel" then
if #k.frames > 1 then
table.remove(k.frames, k.curFrame)
setFrame(k.curFrame)
k.dirty = true
q("Frame " .. k.curFrame .. "/" .. #k.frames)
else
q("1 frame min")
end
elseif b3 == "fplay" then
if #k.frames > 1 then
k.playing = not k.playing
k.playNext = os.clock() + 0.35
q(k.playing and "Playing" or "Stopped")
else
q("Add frames first")
end
end
end
bh = function()
if c.focus("slimepaint", function(f) return f.state.isHelp end) then return end
local bl = {
"TOOLS - drag on the canvas to use a tool",
"Pick a picture button on the left.",
"The blue bar below explains each tool.",
"Magnifier (M): 1 click = exactly 1 pixel",
"1:1 view: real size, 2x3 pixels per cell.",
"Arrows move the red pixel, Space draws.",
"CC shows only 2 colors in one screen cell.",
"",
"COLORS AND SHORTCUTS",
"Left click color = 1 | Right click = 2",
"Z Undo  Y Redo  N New  O Open  S Save",
"Q Quit  - / = Size  Wheel/arrows: move",
"SELECT: drag inside to move, arrows 1px",
"C Copy X Cut V Paste F Fill H Flip Del",
}
local bm = math.min(b.w - 2, 48)
local bn = math.min(b.h - 2, 17)
local bo = { isHelp = true, globalMenus = k.globalMenus, offset = 0 }
local bp
bp = c.createWindow({
kind = "slimepaint",
title = "SlimePaint Help",
x = math.max(1, math.floor((b.w - bm) / 2) + 1),
y = 2,
w = bm,
h = bn,
minW = math.min(30, bm),
minH = math.min(10, bn),
resizable = false,
state = bo,
onDraw = function(_, bq)
local C, D = bq:width(), bq:height()
bq:fill(1, 1, C, D, " ", l, m)
bq:fill(1, 1, C, 1, " ", m, colors.blue)
bq:text(2, 1, "SlimePaint - Tool Guide", m, colors.blue)
local br = math.max(1, D - 2)
local bs = math.max(0, #bl - br)
bo.offset = d(bo.offset, 0, bs)
for at = 1, br do
local bt = bl[bo.offset + at]
if bt then
local bu = bt == "TOOLS - drag on the canvas to use a tool" or bt == "COLORS AND SHORTCUTS"
bq:text(1, at + 1, bt, bu and colors.blue or l, bu and colors.lightGray or m)
end
end
local bv = "UP/DOWN or wheel: scroll | ESC: close"
bq:fill(1, D, C, 1, " ", l, colors.lightGray)
bq:text(2, D, bv, colors.gray, colors.lightGray)
end,
onScroll = function(win, bw)
local br = math.max(1, win.h - 4)
bo.offset = d(bo.offset + bw, 0, math.max(0, #bl - br))
end,
onKey = function(win, av)
if av == keys.down then bo.offset = bo.offset + 1
elseif av == keys.up then bo.offset = math.max(0, bo.offset - 1)
elseif av == keys.escape then c.closeWindow(win)
else return false end
return true
end,
})
bo.menuAction = function(b3)
bi(B, b3)
if b3 == "quit" then c.closeWindow(bp) end
end
end
k.globalMenus = {}
local bx = 5
for _, by in ipairs(bg) do
local bz = {}
for _, bA in ipairs(bf[by]) do
if bA[1] == "-" then bz[#bz + 1] = { sep = true }
else bz[#bz + 1] = { act = "paint:" .. bA[2], text = bA[1] } end
end
k.globalMenus[#k.globalMenus + 1] = { id = "paint_" .. by:lower(), label = " " .. by .. " ", x = bx, w = #by + 2, items = bz }
bx = bx + #by + 2
end
local function bB(bq, w, v, as, bC, bD)
if w < 1 or v < 1 or v > bq:height() then return end
as = tostring(as or "")
if w + #as - 1 > bq:width() then as = as:sub(1, math.max(0, bq:width() - w + 1)) end
if #as > 0 then bq:text(w, v, as, bC or l, bD or m) end
end
-- Pixelbox draws into any "terminal"; this one forwards to the window surface
local surf, ox0, oy0, cx0, cy0
local boxes = {}
local copyImage = x
local fakeTerm = {
getSize = function() return 1, 1 end,
getBackgroundColor = function() return colors.white end,
setCursorPos = function(x, y) cx0, cy0 = x, y end,
blit = function(t, fg, bg)
for n = 1, #t do
surf:text(ox0 + cx0 + n - 2, oy0 + cy0 - 1, t:sub(n, n), 2 ^ tonumber(fg:sub(n, n), 16), 2 ^ tonumber(bg:sub(n, n), 16))
end
end,
}
local function pbox(bq, x, y, w, h, fn)
local key = w .. "x" .. h
local box = boxes[key]
if not box then
box = pixelbox.new(fakeTerm, colors.white)
box:resize(w, h, colors.white)
boxes[key] = box
end
for j = 1, h * 3 do
for i = 1, w * 2 do box.canvas[j][i] = fn(i, j) end
end
surf, ox0, oy0 = bq, x, y
box:render()
end

local icons = {
select   = "##.##./#...#./....../#...#./##.##./......",
pencil   = "....#./...###/..###./.###../##..../......",
brush    = "....##/...##./..##../###.../##..../......",
eraser   = "..###./.####./####../#..#../###.../......",
line     = "#...../.#..../..#.../...#../....#./......",
rect     = "#####./#...#./#...#./#...#./#####./......",
fillrect = "#####./#####./#####./#####./#####./......",
oval     = ".###../#...#./#...#./#...#./.###../......",
filloval = ".###../#####./#####./#####./.###../......",
bucket   = "..#.../.###../#####./.###.#/..#..#/......",
spray    = "#.#.#./.#.#../#.#.#./...#../..##../......",
picker   = "....##/...##./..##../.#..../#...../......",
text     = "#####./..#.../..#.../..#.../..#.../......",
zoom     = ".##.../#..#../#..#../.###../....#./......",
}
local tips = {
select = "SELECT: mark area, drag inside to move",
pencil = "PENCIL: draw 1 pixel. Right click = 2nd color",
brush = "BRUSH: thick line, change Size on the right",
eraser = "ERASER: paints with the 2nd color",
line = "LINE: drag from start to end",
rect = "BOX: drag corner to corner",
fillrect = "FILLED BOX: drag corner to corner",
oval = "OVAL: drag corner to corner",
filloval = "FILLED OVAL: drag corner to corner",
bucket = "FILL: click an area to paint it",
spray = "SPRAY: hold and drag",
picker = "PICK: click a pixel to take its color",
text = "TEXT: click, type, then press Enter",
}
local topButtons = { { "New", "new" }, { "Open", "open" }, { "Save", "save" }, { "Undo", "undo" }, { "Redo", "redo" }, { "?", "help" } }
local frameButtons = { { "<", "fprev" }, { ">", "fnext" }, { "+New", "fadd" }, { "Copy", "fdup" }, { "Del", "fdel" }, { "Play", "fplay" } }

local function rect(sel)
return math.min(sel.x1, sel.x2), math.min(sel.y1, sel.y2), math.max(sel.x1, sel.x2), math.max(sel.y1, sel.y2)
end

local function grab()
local x1, y1, x2, y2 = rect(k.selection)
local data = {}
for v = y1, y2 do
local row = {}
for w = x1, x2 do row[#row + 1] = k.pixels[v][w] end
data[#data + 1] = row
end
return data, x1, y1
end

local function put(data, x1, y1)
for v = 1, #data do
for w = 1, #data[v] do N(k.pixels, x1 + w - 1, y1 + v - 1, data[v][w]) end
end
end

local function paint(col)
local x1, y1, x2, y2 = rect(k.selection)
for v = y1, y2 do
for w = x1, x2 do N(k.pixels, w, v, col) end
end
end

-- place a block inside the picture and select it
local function place(data, x1, y1)
local w, v = #data[1], #data
x1 = d(x1, 1, math.max(1, k.imageW - w + 1))
y1 = d(y1, 1, math.max(1, k.imageH - v + 1))
put(data, x1, y1)
k.selection = { x1 = x1, y1 = y1, x2 = math.min(k.imageW, x1 + w - 1), y2 = math.min(k.imageH, y1 + v - 1) }
end

local function startMove(w, v)
K()
local data, x1, y1 = grab()
paint(k.bgColor)
local base = {}
for n = 1, #k.pixels do
base[n] = {}
for m = 1, #k.pixels[n] do base[n][m] = k.pixels[n][m] end
end
put(data, x1, y1)
k.drag = { tool = "move", data = data, base = base, dx = w - x1, dy = v - y1 }
end

local function moveTo(drag, x1, y1)
for n = 1, #drag.base do
for m = 1, #drag.base[n] do k.pixels[n][m] = drag.base[n][m] end
end
place(drag.data, x1, y1)
end

local function nudge(dx, dy)
local x1, y1 = rect(k.selection)
startMove(x1, y1)
moveTo(k.drag, x1 + dx, y1 + dy)
k.drag = nil
end

local selButtons = { { "Copy", "copy" }, { "Cut", "cut" }, { "Paste", "paste" }, { "Del", "del" }, { "Fill", "fill" }, { "Flip", "flip" }, { "Done", "done" } }

local function selAction(act)
if act == "done" then k.selection = nil return end
if act == "paste" then
if not k.clip then q("Nothing copied yet") return end
K()
place(k.clip, k.cur.x, k.cur.y)
k.tool = "select"
q("Pasted. Drag it where you want")
return
end
if not k.selection then q("Select an area first") return end
if act == "copy" then k.clip = grab() q("Copied. Click a spot, then Paste")
elseif act == "cut" then K(); k.clip = grab(); paint(k.bgColor); q("Cut")
elseif act == "del" then K(); paint(k.bgColor)
elseif act == "fill" then K(); paint(k.fgColor)
elseif act == "flip" then
K()
local data, x1, y1 = grab()
for _, row in ipairs(data) do
for m = 1, math.floor(#row / 2) do row[m], row[#row - m + 1] = row[#row - m + 1], row[m] end
end
put(data, x1, y1)
end
end

local function showSelBar()
return k.tool == "select" or k.selection ~= nil
end

local short = { copy = "Cp", cut = "Ct", paste = "Ps", del = "Dl", fill = "Fl", flip = "Fp", done = "OK", fprev = "<", fnext = ">", fadd = "+", fdup = "Cp", fdel = "Dl", fplay = "Pl" }
local function frameLabel(C)
return (C < 44 and "%d/%d" or "Frame %d/%d"):format(k.curFrame, math.max(1, #k.frames))
end
local function frameText(b, C)
if C < 44 then return short[b[2]] end
return (b[2] == "fplay" and k.playing) and "Stop" or b[1]
end

local function view(win)
local C, D = A(win)
local cw, ch = C - 17, D - 3
local vw, vh = cw, ch
if not k.zoom then vw, vh = cw * 2, ch * 3 end
k.ox = math.max(0, math.min(k.ox, k.imageW - vw))
k.oy = math.max(0, math.min(k.oy, k.imageH - vh))
return C, D, cw, ch, vw, vh
end

local function keepVisible(win)
local _, _, _, _, vw, vh = view(win)
local c = k.cur
k.ox = math.max(c.x - vw, math.min(k.ox, c.x - 1))
k.oy = math.max(c.y - vh, math.min(k.oy, c.y - 1))
view(win)
end

local function toggleZoom(win)
k.zoom = not k.zoom
local _, _, _, _, vw, vh = view(win)
k.ox, k.oy = k.cur.x - math.floor(vw / 2), k.cur.y - math.floor(vh / 2)
view(win)
q(k.zoom and "Magnifier: 1 click = 1 pixel" or "1:1 view. Arrows move, Space draws")
end

local function pan(win, dx, dy)
k.ox, k.oy = k.ox + dx, k.oy + dy
view(win)
end

local function mini(win)
local C, D = A(win)
local w, h = 8, D - 10
local step = math.max(1, k.imageW / (w * 2), k.imageH / (h * 3))
return C - 7, 9, w, h, step
end

local function bE(win, bq)
E(win)
if k.playing and #k.frames > 1 and os.clock() >= k.playNext then
k.playNext = os.clock() + 0.35
setFrame((k.curFrame % #k.frames) + 1)
end
local C, D, cw, ch = view(win)
bq:fill(1, 1, C, D, " ", colors.black, colors.lightGray)

local x = 1
for _, b in ipairs(topButtons) do
local label = C < 40 and b[1] or " " .. b[1] .. " "
bB(bq, x, 1, label, colors.black, b[2] == "help" and colors.yellow or colors.white)
x = x + #label + 1
end
local name = (k.currentFile and fs.getName(k.currentFile) or "untitled") .. (k.dirty and " *" or "")
if x + #name < C - 3 then bB(bq, x, 1, name, colors.black, colors.lightGray) end

for n = 1, 14 do
local id = n == 14 and "zoom" or n and (({ "select", "pencil", "brush", "eraser", "line", "rect", "fillrect", "oval", "filloval", "bucket", "spray", "picker", "text" })[n])
local col, row = (n - 1) % 2, math.floor((n - 1) / 2)
local on = k.tool == id or (id == "zoom" and k.zoom)
local bits = icons[id]:gsub("/", "")
pbox(bq, 1 + col * 4, 2 + row * 2, 3, 2, function(i, j)
local hit = bits:sub((j - 1) * 6 + i, (j - 1) * 6 + i) == "#"
if on then return hit and colors.black or colors.lime end
return hit and colors.white or colors.gray
end)
end

local img = k.pixels
if k.drag and k.drag.preview and k.drag.tool ~= "select" then
img = copyImage(img)
a5(img, k.drag.tool, k.drag.x1, k.drag.y1, k.drag.x2, k.drag.y2, k.drag.color)
end
if k.textEntry then
img = copyImage(img)
ar(img, k.textEntry.x, k.textEntry.y, k.textEntry.text, k.fgColor)
if _G.SLIMEOS_CARET ~= false then
for i = 0, 4 do N(img, k.textEntry.x + #k.textEntry.text * 4, k.textEntry.y + i, k.fgColor) end
end
end
local sel = k.selection
if k.drag and k.drag.tool == "select" then sel = k.drag end
local tick = math.floor(os.clock() * 6)
local x1, y1, x2, y2
if sel then
x1, y1 = math.min(sel.x1, sel.x2), math.min(sel.y1, sel.y2)
x2, y2 = math.max(sel.x1, sel.x2), math.max(sel.y1, sel.y2)
end
local function at(w, v)
return img[v] and img[v][w] or colors.gray
end
local function ant(col)
if col == colors.black or col == colors.blue or col == colors.gray or col == colors.brown or col == colors.purple then return colors.white end
return colors.black
end
local function inSel(w, v)
return sel and w >= x1 and w <= x2 and v >= y1 and v <= y2
end
if k.zoom then
pbox(bq, 9, 2, cw, ch, function(i, j)
local w, v = k.ox + math.floor((i - 1) / 2) + 1, k.oy + math.floor((j - 1) / 3) + 1
local col = at(w, v)
if inSel(w, v) then
local side = (w == x1 and i % 2 == 1) or (w == x2 and i % 2 == 0)
local flat = (v == y1 and j % 3 == 1) or (v == y2 and j % 3 == 0)
if (side or flat) and (i + j + tick) % 4 < 2 then return ant(col) end
end
return col
end)
local i, j = k.cur.x - k.ox, k.cur.y - k.oy
local onEdge = inSel(k.cur.x, k.cur.y) and (k.cur.x == x1 or k.cur.x == x2 or k.cur.y == y1 or k.cur.y == y2)
if i >= 1 and i <= cw and j >= 1 and j <= ch and not onEdge then
local col = at(k.cur.x, k.cur.y)
bq:text(8 + i, 1 + j, "+", ant(col), col)
end
else
pbox(bq, 9, 2, cw, ch, function(i, j)
local w, v = k.ox + i, k.oy + j
local col = at(w, v)
if k.cur.x == w and k.cur.y == v and not sel then return col == colors.red and colors.black or colors.red end
if inSel(w, v) and (w == x1 or w == x2 or v == y1 or v == y2) and (w + v + tick) % 4 < 2 then return ant(col) end
return col
end)
end

local px = C - 7
for idx, col in ipairs(palette) do
local mark = col == k.fgColor and "1 " or col == k.bgColor and "2 " or "  "
local light = col == colors.white or col == colors.yellow or col == colors.lime or col == colors.lightGray or col == colors.pink or col == colors.lightBlue or col == colors.orange
bB(bq, px + (idx - 1) % 4 * 2, 2 + math.floor((idx - 1) / 4), mark, light and colors.black or colors.white, col)
end
bB(bq, px, 6, " 1 ", k.fgColor == colors.white and colors.black or colors.white, k.fgColor)
bB(bq, px + 3, 6, "<>", colors.black, colors.lightGray)
bB(bq, px + 5, 6, " 2 ", k.bgColor == colors.white and colors.black or colors.white, k.bgColor)
bB(bq, px, 7, "Size", colors.black, colors.lightGray)
bB(bq, px + 4, 7, "-" .. k.size .. " +", colors.black, colors.white)
bB(bq, px, 8, "Preview", colors.gray, colors.lightGray)
local mx, my, mw, mh, step = mini(win)
if mh > 0 then
pbox(bq, mx, my, mw, mh, function(i, j)
local row = img[math.floor((j - 1) * step) + 1]
return row and row[math.floor((i - 1) * step) + 1] or colors.lightGray
end)
end

x = 9
local narrow = C < 44
if showSelBar() then
for _, b in ipairs(selButtons) do
local label = narrow and short[b[2]] or b[1]
bB(bq, x, D - 1, label, colors.black, b[2] == "done" and colors.lime or colors.white)
x = x + #label + 1
end
else
local fl = frameLabel(C)
bB(bq, x, D - 1, fl, colors.black, colors.lightGray)
x = x + #fl + 1
for _, b in ipairs(frameButtons) do
local label = frameText(b, C)
bB(bq, x, D - 1, label, colors.black, colors.white)
x = x + #label + 1
end
end

local hint = os.clock() < k.statusUntil and k.status or tips[k.tool]
if k.textEntry then hint = "Type text. Enter = place, Esc = cancel" end
bq:fill(1, D, C, 1, " ", colors.white, colors.blue)
bB(bq, 1, D, " " .. hint, colors.white, colors.blue)
local pos = k.cur.x .. ":" .. k.cur.y .. " "
if #hint + #pos + 2 < C then bB(bq, C - #pos + 1, D, pos, colors.yellow, colors.blue) end

if k.prompt then
local w = math.min(C - 2, 32)
local bx = math.floor((C - w) / 2) + 1
bq:fill(bx, 5, w, 6, " ", colors.black, colors.white)
bq:fill(bx, 5, w, 1, " ", colors.white, colors.blue)
bB(bq, bx + 1, 5, k.prompt.action == "open" and "Open picture" or "Save picture", colors.white, colors.blue)
bB(bq, bx + 1, 6, "Type a file name:", colors.black, colors.white)
bq:fill(bx + 1, 7, w - 2, 1, " ", colors.black, colors.lightGray)
bB(bq, bx + 1, 7, (k.prompt.text .. (_G.SLIMEOS_CARET ~= false and "|" or " ")):sub(-(w - 2)), colors.black, colors.lightGray)
bB(bq, bx + 1, 9, "   OK   ", colors.white, colors.green)
bB(bq, bx + 11, 9, " Cancel ", colors.white, colors.red)
end
end

local function submitPrompt(ok)
local p0 = k.prompt
k.prompt = nil
if not ok then q("Cancelled") return end
local good, err
if p0.action == "open" then good, err = aY(p0.text) else good, err = aO(p0.text) end
if not good then a.alert(p0.action == "open" and "Open Error" or "Save Error", tostring(err)) end
end

-- ask for a second click before throwing away unsaved work
local function guard(what)
if not k.dirty or (k.confirm == what and os.clock() < k.statusUntil) then k.confirm = nil return true end
k.confirm = what
q("Not saved! Click again to " .. what)
return false
end

local function stampSize(tool)
return (tool == "brush" or tool == "eraser") and k.size or 1
end

local function stamp(w, v, tool, col)
if tool == "eraser" and not k.zoom and k.size <= 3 then
for j = -1, 1 do for i = 0, 1 do N(k.pixels, w + i, v + j, col) end end
else
P(k.pixels, w, v, stampSize(tool), col)
end
end

local function sprayAt(w, v, col, count)
for _ = 1, count do
local dx, dy = math.random(-4, 4), math.random(-4, 4)
if dx * dx + dy * dy <= 16 then N(k.pixels, w + dx, v + dy, col) end
end
end

local function press(w, v, button)
if not L(w, v) then return end
local col = (button == 2) and k.bgColor or k.fgColor
k.cur = { x = w, y = v }
if k.tool == "select" and k.selection and button ~= 2 then
local x1, y1, x2, y2 = rect(k.selection)
if w >= x1 and w <= x2 and v >= y1 and v <= y2 then startMove(w, v) return end
end
if k.tool == "select" then k.selection = nil end
if k.tool == "picker" then
if button == 2 then k.bgColor = k.pixels[v][w] else k.fgColor = k.pixels[v][w] end
q("Color picked")
elseif k.tool == "bucket" then
K(); af(w, v, col)
elseif k.tool == "text" then
k.textEntry = { x = w, y = v, text = "" }
elseif k.tool == "select" or k.tool == "line" or k.tool == "rect" or k.tool == "fillrect" or k.tool == "oval" or k.tool == "filloval" then
k.drag = { tool = k.tool, x1 = w, y1 = v, x2 = w, y2 = v, preview = true, color = col }
else
K()
if k.tool == "eraser" then col = k.bgColor end
if k.tool == "spray" then sprayAt(w, v, col, 14) else stamp(w, v, k.tool, col) end
k.drag = { tool = k.tool, lastX = w, lastY = v, color = col }
end
end

local function motion(w, v)
local d0 = k.drag
k.cur = { x = w, y = v }
if d0.tool == "move" then moveTo(d0, w - d0.dx, v - d0.dy) return end
if d0.preview then d0.x2, d0.y2 = w, v return end
if d0.tool == "spray" then
sprayAt(w, v, d0.color, 10)
else
V(k.pixels, d0.lastX, d0.lastY, w, v, stampSize(d0.tool), d0.color)
if d0.tool == "eraser" then stamp(w, v, d0.tool, d0.color) end
end
d0.lastX, d0.lastY = w, v
end

local function release()
local d0 = k.drag
k.drag = nil
if d0 and d0.preview then
if d0.tool == "select" then
k.selection = { x1 = d0.x1, y1 = d0.y1, x2 = d0.x2, y2 = d0.y2 }
local x1, y1, x2, y2 = rect(k.selection)
q(("%dx%d selected. Drag inside to move"):format(x2 - x1 + 1, y2 - y1 + 1))
else
K(); a5(k.pixels, d0.tool, d0.x1, d0.y1, d0.x2, d0.y2, d0.color)
end
end
end

local function toImage(mx, my)
local i, j = mx - 9, my - 2
if k.zoom then return k.ox + i + 1, k.oy + j + 1 end
return k.ox + i * 2 + 1, k.oy + j * 3 + 2
end

local function onCanvas(win, mx, my)
local _, _, cw, ch = view(win)
return mx >= 9 and mx < 9 + cw and my >= 2 and my < 2 + ch
end

local function click(win, mx, my, button)
local C, D = view(win)
if k.prompt then
local bx = math.floor((C - math.min(C - 2, 32)) / 2) + 1
if my == 9 and mx >= bx + 1 and mx <= bx + 8 then submitPrompt(true)
elseif my == 9 and mx >= bx + 11 and mx <= bx + 18 then submitPrompt(false) end
return
end
if onCanvas(win, mx, my) then
local w, v = toImage(mx, my)
press(w, v, button)
return
end
if my == 1 then
local x = 1
for _, b in ipairs(topButtons) do
local len = C < 40 and #b[1] or #b[1] + 2
if mx >= x and mx < x + len then
if b[2] ~= "new" or guard("start new") then bi(win, b[2]) end
return
end
x = x + len + 1
end
elseif my == D then
return
elseif my == D - 1 and mx >= 9 and showSelBar() then
local x = 9
for _, b in ipairs(selButtons) do
local len = #(C < 44 and short[b[2]] or b[1])
if mx >= x and mx < x + len then selAction(b[2]) return end
x = x + len + 1
end
elseif my == D - 1 and mx >= 9 then
local x = 9 + #frameLabel(C) + 1
for _, b in ipairs(frameButtons) do
local len = #frameText(b, C)
if mx >= x and mx < x + len then
if b[2] == "fprev" then setFrame(k.curFrame - 1)
elseif b[2] == "fnext" then setFrame(k.curFrame + 1)
else bi(win, b[2]) end
return
end
x = x + len + 1
end
elseif mx <= 7 then
if mx == 4 or my > 15 then return end
local n = math.floor((my - 2) / 2) * 2 + (mx > 4 and 2 or 1)
if n == 14 then toggleZoom(win) return end
local ids = { "select", "pencil", "brush", "eraser", "line", "rect", "fillrect", "oval", "filloval", "bucket", "spray", "picker", "text" }
if ids[n] then k.tool, k.textEntry, k.statusUntil = ids[n], nil, 0 end
elseif mx >= C - 7 then
local px = C - 7
if my >= 2 and my <= 5 then
local col = palette[(my - 2) * 4 + math.floor((mx - px) / 2) + 1]
if col then
if button == 2 then k.bgColor = col else k.fgColor = col end
end
elseif my == 6 then
k.fgColor, k.bgColor = k.bgColor, k.fgColor
elseif my == 7 then
if mx == px + 4 then k.size = math.max(1, k.size - 1)
elseif mx >= px + 6 then k.size = math.min(6, k.size + 1) end
else
local x0, y0, _, _, step = mini(win)
local w = math.floor((mx - x0) * 2 * step) + 1
local v = math.floor((my - y0) * 3 * step) + 1
if L(w, v) then
k.cur = { x = w, y = v }
local _, _, _, _, vw, vh = view(win)
k.ox, k.oy = w - math.floor(vw / 2), v - math.floor(vh / 2)
view(win)
end
end
end
end

B = c.createWindow({
kind = "slimepaint",
title = "Slime Paint 2.0",
x = i,
y = j,
w = g,
h = h,
minW = g,
minH = h,
resizable = false,
borderless = true,
state = k,
onDraw = bE,
onClick = click,
onDrag = function(win, mx, my)
if not k.drag then return end
local w, v = toImage(mx, my)
motion(d(w, 1, k.imageW), d(v, 1, k.imageH))
end,
onMouseUp = function()
if k.drag then release() return true end
return false
end,
onScroll = function(win, dir) pan(win, 0, dir * 3) end,
onCopy = function(_, cut)
local f = k.prompt or k.textEntry
if f then
local t = f.text
if cut then f.text = "" end
return t
end
selAction(cut and "cut" or "copy")
end,
onPaste = function(_, text)
local f = k.prompt or k.textEntry
if f then
f.text = (f.text .. text:gsub("[^%w%p ]", "")):sub(1, k.prompt and 180 or 40)
else
selAction("paste")
end
end,
onKey = function(win, av)
if k.prompt then
local b_ = k.prompt
if av == keys.escape then
k.prompt = nil; q("Cancelled")
elseif av == keys.backspace then
b_.text = b_.text:sub(1, -2)
elseif av == keys.enter or av == keys.numPadEnter then
submitPrompt(true)
end
return true
end
if k.textEntry then
local c0 = k.textEntry
if av == keys.enter then
if #c0.text > 0 then K(); ar(k.pixels, c0.x, c0.y, c0.text, k.fgColor) end
k.textEntry = nil; q("Text")
elseif av == keys.escape then
k.textEntry = nil; q("Cancelled")
elseif av == keys.backspace then
c0.text = c0.text:sub(1, -2)
end
return true
end
if av == keys.escape then
if k.selection then k.selection = nil else q("Ready") end
elseif av == keys.z then az()
elseif av == keys.y then aA()
elseif av == keys.n then if guard("start new") then bi(win, "new") end
elseif av == keys.m or av == keys.tab then toggleZoom(win)
elseif av == keys.minus then k.size = math.max(1, k.size - 1)
elseif av == keys.equals then k.size = math.min(6, k.size + 1)
elseif av == keys.c then selAction("copy")
elseif av == keys.x then selAction("cut")
elseif av == keys.v then selAction("paste")
elseif av == keys.f then selAction("fill")
elseif av == keys.h then selAction("flip")
elseif av == keys.delete then selAction("del")
elseif k.selection and k.tool == "select" and not k.drag and (av == keys.left or av == keys.right or av == keys.up or av == keys.down) then
nudge(av == keys.left and -1 or av == keys.right and 1 or 0, av == keys.up and -1 or av == keys.down and 1 or 0)
elseif av == keys.left or av == keys.right or av == keys.up or av == keys.down then
local dx = av == keys.left and -1 or av == keys.right and 1 or 0
local dy = av == keys.up and -1 or av == keys.down and 1 or 0
k.cur = { x = d(k.cur.x + dx, 1, k.imageW), y = d(k.cur.y + dy, 1, k.imageH) }
if k.drag then motion(k.cur.x, k.cur.y) end
keepVisible(win)
elseif av == keys.space then
if k.drag then release()
else
press(k.cur.x, k.cur.y, 1)
if k.drag and not k.drag.preview and k.drag.tool ~= "move" then k.drag = nil end
end
elseif av == keys.s then bi(win, "save")
elseif av == keys.o then bi(win, "open")
elseif av == keys.q then if guard("close") then c.closeWindow(win) end
else return false end
return true
end,
onChar = function(_, au)
if k.prompt then
if #k.prompt.text < 180 and au:match("^[%w%p /_%-]$") then k.prompt.text = k.prompt.text .. au end
elseif k.textEntry then
if #k.textEntry.text < 40 and au:match("^[%w%p ]$") then k.textEntry.text = k.textEntry.text .. au end
end
end,
onClose = function() k.drag = nil end,
})
k.menuAction = function(b3) bi(B, b3) end
E(B)
end
