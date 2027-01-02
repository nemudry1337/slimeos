local dialogs, G, screen, wm = ...
local READY_MSG = "Ready - paste a link or GitHub repo"
local function parseUrl(input)
local s = tostring(input or ""):gsub("^%s+", ""):gsub("%s+$", "")
s = s:gsub('^["\']', ""):gsub('["\']$', "")
s = s:gsub("^wget%s+run%s+", "")
s = s:gsub("^wget%s+", "")
s = s:gsub('^["\']', ""):gsub('["\']$', "")
s = s:gsub("^%s+", ""):gsub("%s+$", "")
if not s:match("^https?://") then return nil end
return s
end
local function parseGitHubRepo(url)
local clean = url:match("^([^?#]+)") or url
clean = clean:gsub("/+$", "")
local owner, repo, branch = clean:match("^https?://github%.com/([^/]+)/([^/]+)/tree/([^/]+)")
if not owner then
owner, repo = clean:match("^https?://github%.com/([^/]+)/([^/]+)$")
end
if not owner or not repo then return nil end
repo = repo:gsub("%.git$", "")
if owner == "" or repo == "" then return nil end
return { owner = owner, repo = repo, branch = branch }
end
local function fileNameFromUrl(url)
local clean = url:match("^([^?#]+)") or url
local name = clean:match("([^/]+)$") or "program.lua"
if name == "" then name = "program.lua" end
if not name:find(".", 1, true) then name = name .. ".lua" end
return name
end
local function listDrives()
local out = {}
for _, side in ipairs(peripheral.getNames()) do
local okT, tp = pcall(peripheral.getType, side)
if okT and tp == "drive" then
local okD, has = pcall(disk.hasData, side)
if okD and has then
local okM, mp = pcall(disk.getMountPath, side)
if okM and type(mp) == "string" and mp ~= "" and fs.isDir(mp) then
out[#out + 1] = { side = side, mount = fs.combine("", mp) }
end
end
end
end
table.sort(out, function(a, b) return a.side < b.side end)
return out
end
local function fetch(url, headers)
if not http then return nil, "HTTP API is disabled." end
local okCheck, checkErr = http.checkURL(url)
if not okCheck then return nil, "URL blocked: " .. tostring(checkErr) end
local res, err = http.get(url, headers)
if not res then return nil, "Download failed: " .. tostring(err) end
local code = res.getResponseCode and res.getResponseCode() or 200
local data = res.readAll()
res.close()
if code ~= 200 or not data then return nil, "HTTP error " .. tostring(code) end
return data
end
-- find extra files the program needs and download them from the same folder
local function fetchDeps(url, source, setStatusHook)
local base = (url:match("^([^?#]+)") or url):match("^(https?://.+/)")
local found, missing, seen = {}, {}, {}
if not base then return found, missing end
local function scan(code)
code = code:gsub("%-%-%[%[.-%]%]", ""):gsub("%-%-[^\n]*", "")
local want = {}
for name in code:gmatch("require%s*%(?%s*[\"']([%w_%-%./]+)[\"']") do
if name:sub(1, 3) ~= "cc." then
if not name:find("/", 1, true) then name = name:gsub("%.", "/") end
want[#want + 1] = { name .. ".lua", name .. "/init.lua", need = true }
end
end
for name in code:gmatch("shell%.run%s*%(%s*[\"']([%w_%-%./]+)[\"']") do
if not name:match("%.lua$") then name = name .. ".lua" end
want[#want + 1] = { name }
end
for _, item in ipairs(want) do
local key = item[1]
if not seen[key] and #found < 60 and key:sub(1, 1) ~= "/" and not key:find("..", 1, true) then
seen[key] = true
local got = false
for _, rel in ipairs(item) do
setStatusHook("Getting " .. rel)
local data = fetch(base .. rel)
if data then
found[#found + 1] = { rel = rel, data = data }
scan(data)
got = true
break
end
end
if not got and item.need then missing[#missing + 1] = key end
end
end
end
scan(source)
return found, missing
end
local function parseJson(raw)
local fn = textutils and (textutils.unserialiseJSON or textutils.unserializeJSON)
if type(fn) ~= "function" then return nil, "JSON parser unavailable" end
local ok, res = pcall(fn, raw)
if not ok or type(res) ~= "table" then return nil, "Invalid JSON from GitHub" end
return res
end
local function fetchGitHubTree(gh)
local branches = gh.branch and { gh.branch } or { "main", "master" }
local hdr = { ["User-Agent"] = "SlimeOS-Downloader" }
local lastErr = "Repository not found"
for _, br in ipairs(branches) do
local api = ("https://api.github.com/repos/%s/%s/git/trees/%s?recursive=1"):format(gh.owner, gh.repo, br)
local raw, err = fetch(api, hdr)
if raw then
local tbl, jerr = parseJson(raw)
if tbl and type(tbl.tree) == "table" then
local files = {}
for _, item in ipairs(tbl.tree) do
if item.type == "blob" and type(item.path) == "string" and item.path ~= "" then
files[#files + 1] = item.path
end
end
return { owner = gh.owner, repo = gh.repo, branch = br, files = files }
elseif jerr then
lastErr = jerr
end
elseif err then
lastErr = err
end
end
return nil, lastErr
end
local function saveData(path, data)
local dir = fs.getDir(path)
if dir ~= "" and not fs.exists(dir) then fs.makeDir(dir) end
local h, err = fs.open(path, "w")
if not h then return false, "Cannot write " .. path .. ": " .. tostring(err) end
h.write(data)
h.close()
return true
end
local bgCacheKey, bgCacheCells
local function drawScenicBackdrop(F, W, H)
local key = W .. ":" .. H
if key ~= bgCacheKey then
bgCacheKey = key
bgCacheCells = {}
local pw, ph = W * 2, H * 3
local px = {}
local horizon = math.floor(ph * 0.60)
local beachY = math.floor(ph * 0.85)
local clouds = {
{ x = 0.14, y = 0.10, rx = 0.09, ry = 0.04 },
{ x = 0.78, y = 0.13, rx = 0.10, ry = 0.04 },
{ x = 0.34, y = 0.25, rx = 0.08, ry = 0.035 },
{ x = 0.60, y = 0.20, rx = 0.07, ry = 0.03 },
{ x = 0.10, y = 0.42, rx = 0.07, ry = 0.03 },
{ x = 0.88, y = 0.40, rx = 0.08, ry = 0.035 },
}
local function paintPalm(cx, baseY, h, lean)
for i = 0, h do
local tx = math.floor(cx + (i / h) * lean + 0.5)
local ty = baseY - i
if ty >= 0 and ty < ph and tx >= 0 and tx < pw then
px[ty][tx] = colors.brown
if tx + 1 < pw then px[ty][tx + 1] = colors.black end
end
end
local topX, topY = math.floor(cx + lean + 0.5), baseY - h
for dy = -3, 2 do
for dx = -5, 5 do
local dist = (dx * dx) / 25 + (dy * dy) / 9
if dist <= 1 and (dy <= 0 or math.abs(dx) >= 2) then
local lx, ly = topX + dx, topY + dy
if ly >= 0 and ly < ph and lx >= 0 and lx < pw then
px[ly][lx] = ((lx + ly) % 2 == 0) and colors.green or colors.lime
end
end
end
end
end
for y = 0, ph - 1 do
px[y] = {}
for x = 0, pw - 1 do
local col = colors.blue
if y < horizon then
for _, cl in ipairs(clouds) do
local dx = (x - cl.x * pw) / (cl.rx * pw)
local dy = (y - cl.y * ph) / (cl.ry * ph)
if dx * dx + dy * dy <= 1 then
col = (dy > 0.35) and colors.lightBlue or colors.white
break
end
end
elseif y < beachY then
local t = (y - horizon) / math.max(1, beachY - horizon)
local dx = math.abs(x - pw * 0.5) / (pw * (0.14 + t * 0.24))
if dx < 0.55 then
col = colors.lightBlue
elseif dx < 1.15 and ((x * 3 + y * 5) % 3 == 0) then
col = colors.cyan
elseif dx < 1.35 and ((x + y * 2) % 4 == 0) then
col = colors.lightBlue
else
col = colors.blue
end
else
local wave = math.sin(x * 0.14) * 1.3
if y > beachY + wave then
col = ((x + y) % 6 == 0) and colors.yellow or colors.orange
else
col = colors.blue
end
end
px[y][x] = col
end
end
local b1x, b1y = math.floor(pw * 0.20), math.floor(ph * 0.32)
for _, o in ipairs({ { -2, 0 }, { -1, 0 }, { 0, 1 }, { 1, 0 }, { 2, 0 } }) do
local bx, by = b1x + o[1], b1y + o[2]
if by >= 0 and by < ph and bx >= 0 and bx < pw then px[by][bx] = colors.white end
end
local sx, sy = math.floor(pw * 0.16), horizon + 2
for dx = -2, 2 do
if sy < ph and sx + dx >= 0 and sx + dx < pw then px[sy][sx + dx] = colors.black end
end
for dy = 1, 3 do
if sy - dy >= 0 and sx < pw then px[sy - dy][sx] = colors.black end
if sy - dy >= 0 and sx + 1 < pw and dy <= 2 then px[sy - dy][sx + 1] = colors.white end
end
paintPalm(4, beachY + 1, math.max(8, math.floor(ph * 0.28)), 2)
paintPalm(pw - 6, beachY + 1, math.max(9, math.floor(ph * 0.30)), -3)
if pw >= 70 then
paintPalm(pw - 13, beachY + 2, math.max(6, math.floor(ph * 0.20)), -2)
end
for cy = 0, H - 1 do
local row = {}
bgCacheCells[cy + 1] = row
for cx = 0, W - 1 do
local p, cnt = {}, {}
for i = 0, 5 do
local v = px[cy * 3 + math.floor(i / 2)][cx * 2 + i % 2]
p[i + 1] = v
cnt[v] = (cnt[v] or 0) + 1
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
row[cx + 1] = { string.char(128 + bits), fg, bg }
end
end
end
for cy = 1, H do
local row = bgCacheCells[cy]
for cx = 1, W do
local cell = row[cx]
F:text(cx, cy, cell[1], cell[2], cell[3])
end
end
end
local function cardRect(t, u)
local cw = math.min(40, math.max(32, t - 6))
local ch = math.min(11, math.max(9, u - 3))
local cx = math.max(2, math.floor((t - cw) / 2) + 1)
local cy = math.max(2, math.floor(((u - 1) - ch) / 2) + 1)
return cx, cy, cw, ch
end
return function()
if wm.focus("url_installer") then return end
local winW = screen.w
local winH = math.max(12, screen.h - 1)
local st = {
step = "url",
url = "",
cursor = 0,
fname = "",
fcursor = 0,
data = nil,
ghTree = nil,
progIdx = 0,
progTotal = 0,
progFile = "",
progFailed = 0,
drives = listDrives(),
targetIdx = 0,
status = READY_MSG,
statusCol = colors.gray,
}
local function setStatus(msg, col)
st.status = tostring(msg or "")
st.statusCol = col or colors.gray
end
local function activeText()
if st.step == "url" then return st.url, st.cursor else return st.fname, st.fcursor end
end
local function setActiveText(txt, cur)
cur = math.max(0, math.min(#txt, cur))
if st.step == "url" then st.url, st.cursor = txt, cur else st.fname, st.fcursor = txt, cur end
end
local function drawInput(F, x, y, w, txt, cur, active)
F:fill(x, y, w, 1, " ", colors.black, colors.lightGray)
local visW = math.max(4, w - 2)
local disp = txt
local cpos = cur
if active and G.caretVisible then
disp = txt:sub(1, cur) .. "|" .. txt:sub(cur + 1)
cpos = cur + 1
end
local scroll = 0
if cpos > visW then scroll = cpos - visW end
local shown = disp:sub(scroll + 1, scroll + visW)
F:text(x + 1, y, shown, colors.black, colors.lightGray)
end
local function startDownload()
local url = parseUrl(st.url)
if not url then
setStatus("Invalid URL (need http:// or https://)", colors.red)
return
end
local gh = parseGitHubRepo(url)
if gh then
setStatus("Fetching GitHub repo tree...", colors.blue)
wm.drawAll()
local tree, err = fetchGitHubTree(gh)
if not tree then
setStatus(err or "GitHub fetch failed", colors.red)
return
end
if #tree.files == 0 then
setStatus("Repository has 0 files", colors.red)
return
end
st.ghTree = tree
st.data = nil
st.fname = tree.repo
st.fcursor = #st.fname
st.drives = listDrives()
st.targetIdx = 0
st.step = "repo"
setStatus(("Found %d files (%s)"):format(#tree.files, tree.branch), colors.green)
return
end
setStatus("Downloading...", colors.blue)
wm.drawAll()
local data, err = fetch(url)
if not data then
setStatus(err or "Download failed", colors.red)
return
end
st.ghTree = nil
st.data = data
st.fname = fileNameFromUrl(url)
st.fcursor = #st.fname
st.drives = listDrives()
st.targetIdx = 0
st.step = "action"
local deps, missing = fetchDeps(url, data, function(msg) setStatus(msg, colors.blue) wm.drawAll() end)
st.deps = deps
if #missing > 0 then
setStatus("Missing: " .. table.concat(missing, ", "), colors.orange)
elseif #deps > 0 then
setStatus("Downloaded program + " .. #deps .. " module(s)", colors.green)
else
setStatus("Downloaded " .. #data .. " bytes", colors.green)
end
end
local function saveDeps(dir)
for _, f in ipairs(st.deps or {}) do
local ok, err = saveData(fs.combine(dir, f.rel), f.data)
if not ok then return false, err end
end
return true
end
local function runTemp()
if not st.data then return end
local tmp = "/.slimeos_url_tmp.lua"
local dir
if st.deps and #st.deps > 0 then
dir = "/.slimeos_url_tmp"
pcall(fs.delete, dir)
tmp = fs.combine(dir, "main.lua")
end
local ok, err = saveData(tmp, st.data)
if ok and dir then ok, err = saveDeps(dir) end
if ok then G.runLuaFile(tmp) else setStatus(err, colors.red) end
pcall(fs.delete, dir or tmp)
end
local function saveProgram(andRun)
if not st.data then return end
local trimmed = st.fname:gsub("^%s+", ""):gsub("%s+$", "")
local fname = trimmed ~= "" and trimmed or "program.lua"
if not fname:lower():match("%.lua$") then fname = fname .. ".lua" end
local destDir = "Downloads"
if st.targetIdx > 0 and st.drives[st.targetIdx] then
destDir = fs.combine(st.drives[st.targetIdx].mount, "Downloads")
end
if st.deps and #st.deps > 0 then destDir = fs.combine(destDir, (fname:sub(1, -5))) end
local fullPath = fs.combine(destDir, fname)
local ok, err = saveData(fullPath, st.data)
if ok then ok, err = saveDeps(destDir) end
if not ok then setStatus(err, colors.red) return end
G.refreshFS()
setStatus("Saved: /" .. fullPath, colors.green)
if andRun then G.runLuaFile(fullPath) end
end
local function downloadRepo()
local tree = st.ghTree
if not tree then return end
local folder = st.fname:gsub("^%s+", ""):gsub("%s+$", ""):gsub("[/\\]+", "_")
if folder == "" then folder = tree.repo end
local destDir = "Downloads"
if st.targetIdx > 0 and st.drives[st.targetIdx] then
destDir = fs.combine(st.drives[st.targetIdx].mount, "Downloads")
end
local baseDir = fs.combine(destDir, folder)
st.step = "progress"
st.progTotal = #tree.files
st.progIdx = 0
st.progFailed = 0
st.progFile = ""
setStatus("Downloading repository...", colors.blue)
wm.drawAll()
for i, relPath in ipairs(tree.files) do
st.progIdx = i
st.progFile = relPath
wm.drawAll()
local rawUrl = ("https://raw.githubusercontent.com/%s/%s/%s/%s"):format(tree.owner, tree.repo, tree.branch, relPath)
local data = fetch(rawUrl)
if data then
local ok = saveData(fs.combine(baseDir, relPath), data)
if not ok then st.progFailed = st.progFailed + 1 end
else
st.progFailed = st.progFailed + 1
end
end
G.refreshFS()
if st.progFailed > 0 then
setStatus(("Done with %d error(s) -> /%s"):format(st.progFailed, baseDir), colors.orange)
else
setStatus(("Done! %d files -> /%s"):format(st.progTotal, baseDir), colors.green)
end
wm.drawAll()
end
wm.createWindow({
kind = "url_installer",
title = "URL / GitHub Downloader",
x = 1,
y = 2,
w = winW,
h = winH,
minW = winW,
minH = winH,
resizable = false,
state = st,
onDraw = function(w, F, focused)
local t, u = F:width(), F:height()
drawScenicBackdrop(F, t, u - 1)
local cx, cy, cw, ch = cardRect(t, u)
F:fill(cx + 1, cy + 1, cw, ch, " ", colors.gray, colors.gray)
F:fill(cx, cy, cw, ch, " ", colors.black, colors.white)
local ix, iw = cx + 1, cw - 2
if st.step == "url" then
F:text(ix, cy + 1, "Paste File URL, 'wget run' or GitHub:", colors.blue, colors.white)
drawInput(F, ix, cy + 2, iw, st.url, st.cursor, focused)
F:text(ix, cy + 4, "Ctrl+V paste  |  Enter download", colors.gray, colors.white)
F:text(ix, cy + 6, " Download ", colors.white, colors.blue)
F:text(ix + 12, cy + 6, " Clear ", colors.black, colors.lightGray)
if ch >= 10 then
F:text(ix, cy + 8, ("Ex: https://github.com/user/repo"):sub(1, iw), colors.gray, colors.white)
end
elseif st.step == "action" or st.step == "repo" then
local isRepo = st.step == "repo"
F:text(ix, cy + 1, isRepo and "Folder name:" or "File name (.lua):", colors.blue, colors.white)
drawInput(F, ix, cy + 2, iw, st.fname, st.fcursor, focused)
F:text(ix, cy + 4, isRepo and "Save repo to:" or "Save to:", colors.blue, colors.white)
local on0 = st.targetIdx == 0
F:text(ix, cy + 5, (on0 and "(*) " or "( ) ") .. "Computer (/Downloads)", on0 and colors.blue or colors.black, colors.white)
local maxD = math.min(#st.drives, ch - 8)
for i = 1, maxD do
local on = st.targetIdx == i
local lbl = (on and "(*) " or "( ) ") .. "Disk: /" .. st.drives[i].mount .. "/Downloads"
F:text(ix, cy + 5 + i, lbl:sub(1, iw), on and colors.blue or colors.black, colors.white)
end
local by = cy + ch - 2
if isRepo then
F:text(ix, by, " Download All ", colors.white, colors.blue)
F:text(ix + 16, by, " Back ", colors.black, colors.lightGray)
else
F:text(ix, by, " Run Now ", colors.white, colors.blue)
F:text(ix + 10, by, " Save ", colors.white, colors.cyan)
F:text(ix + 17, by, " Save&Run ", colors.white, colors.green)
F:text(ix + 28, by, " Back ", colors.black, colors.lightGray)
end
elseif st.step == "progress" then
local gh = st.ghTree
local title = gh and (gh.owner .. "/" .. gh.repo .. " (" .. gh.branch .. ")") or "Repository"
F:text(ix, cy + 1, title:sub(1, iw), colors.blue, colors.white)
local pct = st.progTotal > 0 and math.floor((st.progIdx / st.progTotal) * 100) or 0
F:text(ix, cy + 3, ("Progress: %d%% (%d/%d)"):format(pct, st.progIdx, st.progTotal), colors.black, colors.white)
local filled = math.floor(iw * (st.progTotal > 0 and (st.progIdx / st.progTotal) or 0) + 0.5)
F:fill(ix, cy + 4, iw, 1, " ", colors.black, colors.lightGray)
if filled > 0 then F:fill(ix, cy + 4, filled, 1, " ", colors.white, colors.blue) end
F:text(ix, cy + 6, ("File: " .. st.progFile):sub(1, iw), colors.gray, colors.white)
if st.progIdx >= st.progTotal and st.progTotal > 0 then
F:text(ix, cy + ch - 2, " Back ", colors.white, colors.blue)
end
end
F:fill(1, u, t, 1, " ", colors.black, colors.white)
F:text(2, u, st.status:sub(1, t - 2), st.statusCol, colors.white)
end,
onClick = function(w, x, y)
local t, u = w.w - 2, w.h - 2
local cx, cy, cw, ch = cardRect(t, u)
local ix = cx + 1
if st.step == "url" then
if y == cy + 6 and x >= ix and x <= ix + 9 then
startDownload()
elseif y == cy + 6 and x >= ix + 12 and x <= ix + 18 then
st.url, st.cursor = "", 0
setStatus("Cleared", colors.gray)
end
elseif st.step == "action" then
local by = cy + ch - 2
if y == cy + 5 then
st.targetIdx = 0
elseif y >= cy + 6 and y <= cy + 5 + math.min(#st.drives, ch - 8) then
st.targetIdx = y - (cy + 5)
elseif y == by then
if x >= ix and x <= ix + 8 then
runTemp()
elseif x >= ix + 10 and x <= ix + 15 then
saveProgram(false)
elseif x >= ix + 17 and x <= ix + 26 then
saveProgram(true)
elseif x >= ix + 28 and x <= ix + 33 then
st.step = "url"
setStatus(READY_MSG, colors.gray)
end
end
elseif st.step == "repo" then
local by = cy + ch - 2
if y == cy + 5 then
st.targetIdx = 0
elseif y >= cy + 6 and y <= cy + 5 + math.min(#st.drives, ch - 8) then
st.targetIdx = y - (cy + 5)
elseif y == by then
if x >= ix and x <= ix + 13 then
downloadRepo()
elseif x >= ix + 16 and x <= ix + 21 then
st.step = "url"
setStatus(READY_MSG, colors.gray)
end
end
elseif st.step == "progress" then
if st.progIdx >= st.progTotal and st.progTotal > 0 and y == cy + ch - 2 and x >= ix and x <= ix + 5 then
st.step = "url"
setStatus(READY_MSG, colors.gray)
end
end
end,
onChar = function(w, ch)
if st.step == "progress" then return end
local txt, cur = activeText()
setActiveText(txt:sub(1, cur) .. ch .. txt:sub(cur + 1), cur + #ch)
end,
onKey = function(w, key)
if st.step == "progress" then return false end
local txt, cur = activeText()
if key == keys.backspace then
if cur > 0 then setActiveText(txt:sub(1, cur - 1) .. txt:sub(cur + 1), cur - 1) end
return true
elseif key == keys.delete then
if cur < #txt then setActiveText(txt:sub(1, cur) .. txt:sub(cur + 2), cur) end
return true
elseif key == keys.left then
setActiveText(txt, cur - 1)
return true
elseif key == keys.right then
setActiveText(txt, cur + 1)
return true
elseif key == keys.home then
setActiveText(txt, 0)
return true
elseif key == keys["end"] then
setActiveText(txt, #txt)
return true
elseif key == keys.enter then
if st.step == "url" then startDownload()
elseif st.step == "repo" then downloadRepo()
else saveProgram(true) end
return true
end
end,
onCopy = function(w, cut)
if st.step == "progress" then return end
local txt = activeText()
if cut then setActiveText("", 0) end
return txt
end,
onPaste = function(w, text)
if st.step == "progress" then return end
local clean = tostring(text or ""):gsub("[\r\n]+", "")
local txt, cur = activeText()
setActiveText(txt:sub(1, cur) .. clean .. txt:sub(cur + 1), cur + #clean)
end,
})
end
