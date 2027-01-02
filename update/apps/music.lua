local screen, wm, dialog, system, store = ...

-- DFPWM Music Player for SlimeOS
-- Decodes raw DFPWM streams (48 kHz, 1 bit per sample) and streams PCM to a speaker.

local CHUNK_BYTES = 8192 -- 65536 samples, about 1.37 seconds at 48 kHz
local BYTES_PER_SECOND = 6000 -- 48000 samples/s, 8 samples per byte

local nativeDfpwm = nil
if type(require) == "function" then
	local ok, mod = pcall(require, "cc.audio.dfpwm")
	if ok and type(mod) == "table" and type(mod.make_decoder) == "function" then
		local tok, dec = pcall(mod.make_decoder)
		if tok and type(dec) == "function" then
			nativeDfpwm = mod
		end
	end
end

-- Pure-Lua DFPWM decoder used when cc.audio.dfpwm is not available.
local function makeFallbackDecoder()
	local PREC = 10
	local PREC_POW = 2 ^ PREC
	local PREC_HALF = 2 ^ (PREC - 1)
	local STRENGTH_MIN = 2 ^ (PREC - 8 + 1)
	local charge, strength, previous_bit = 0, 0, false
	local low_pass_charge = 0
	local prev_charge, prev_bit = 0, false
	local bits = {}
	for b = 0, 255 do
		local t = {}
		local v = b
		for i = 1, 8 do
			t[i] = (v % 2) == 1
			v = (v - v % 2) / 2
		end
		bits[b] = t
	end
	local floor = math.floor
	return function(input)
		local output, n = {}, 0
		for i = 1, #input do
			local t = bits[string.byte(input, i)]
			for j = 1, 8 do
				local current_bit = t[j]
				local target = current_bit and 127 or -128
				local next_charge = charge + floor((strength * (target - charge) + PREC_HALF) / PREC_POW)
				if next_charge == charge and next_charge ~= target then
					next_charge = next_charge + (current_bit and 1 or -1)
				end
				local z = current_bit == previous_bit and PREC_POW - 1 or 0
				local next_strength = strength
				if next_strength ~= z then
					next_strength = next_strength + (current_bit == previous_bit and 1 or -1)
				end
				if next_strength < STRENGTH_MIN then
					next_strength = STRENGTH_MIN
				end
				charge, strength, previous_bit = next_charge, next_strength, current_bit
				local antijerk = charge
				if current_bit ~= prev_bit then
					antijerk = floor((charge + prev_charge + 1) / 2)
				end
				prev_charge, prev_bit = charge, current_bit
				low_pass_charge = low_pass_charge + floor(((antijerk - low_pass_charge) * 140 + 128) / 256)
				n = n + 1
				output[n] = low_pass_charge
			end
		end
		return output
	end
end

local function newDecoder()
	if nativeDfpwm then
		local ok, dec = pcall(nativeDfpwm.make_decoder)
		if ok and type(dec) == "function" then
			return dec
		end
	end
	return makeFallbackDecoder()
end

local now
if type(os.epoch) == "function" then
	local ok, t = pcall(os.epoch, "utc")
	if ok and type(t) == "number" then
		now = function()
			return os.epoch("utc") / 1000
		end
	end
end
now = now or os.clock

local function clamp(v, lo, hi)
	if v < lo then
		return lo
	end
	if v > hi then
		return hi
	end
	return v
end

local function fit(s, width)
	s = tostring(s or "")
	if width <= 0 then
		return ""
	end
	if #s > width then
		if width > 2 then
			return s:sub(1, width - 2) .. ".."
		end
		return s:sub(1, width)
	end
	return s
end

local function fmtTime(sec)
	sec = math.max(0, math.floor((tonumber(sec) or 0) + 0.0001))
	local m = math.floor(sec / 60)
	local s = sec % 60
	if m >= 60 then
		local h = math.floor(m / 60)
		m = m % 60
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%02d:%02d", m, s)
end

local function normPath(p)
	p = fs.combine("", tostring(p or ""))
	p = p:gsub("^/+", "")
	return p
end

local function findSpeaker()
	if type(peripheral) ~= "table" or type(peripheral.find) ~= "function" then
		return nil
	end
	local ok, sp = pcall(peripheral.find, "speaker")
	if ok and sp and type(sp.playAudio) == "function" then
		return sp
	end
	return nil
end

local function stopSpeaker()
	local sp = findSpeaker()
	if sp and type(sp.stop) == "function" then
		pcall(sp.stop)
	end
end

local function currentVolume()
	if not system or not system.level then
		return 1
	end
	local max = system.max or 7
	if max <= 0 then
		return 0
	end
	return clamp(3 * (system.level() or 0) / max, 0, 3)
end

local function volumeLevel()
	if not system or not system.level then
		return 0
	end
	local max = system.max or 7
	return clamp(math.floor((system.level() or 0) + 0.5), 0, max)
end

local function trackDuration(st)
	if not st.path then
		return 0
	end
	return math.max(0, (st.size or 0) / BYTES_PER_SECOND)
end

local function playPosition(st)
	if st.status == "playing" then
		local left = math.max(0, (st.playEnd or 0) - now())
		return clamp(math.floor((st.queuedEnd or 0) - left * BYTES_PER_SECOND), st.startByte or 0, st.size or 0)
	end
	return st.chunkStart or 0
end

local function elapsedTime(st)
	if not st.path then
		return 0
	end
	if st.status == "ended" then
		return trackDuration(st)
	end
	return math.min(trackDuration(st), playPosition(st) / BYTES_PER_SECOND)
end

local function statusName(st)
	if not st.path then
		return "NO TRACK"
	end
	if st.status == "loading" then
		return "LOADING"
	end
	if st.status == "playing" then
		return "PLAYING"
	elseif st.status == "paused" then
		return "PAUSED"
	elseif st.status == "ended" then
		return "ENDED"
	end
	return "STOPPED"
end

local function scanTracks(priorityPath)
	local tracks, seen = {}, {}
	local function add(p)
		if type(p) ~= "string" or p == "" then
			return
		end
		p = normPath(p)
		if p == "" or seen[p] then
			return
		end
		local existsOk, exists = pcall(fs.exists, p)
		if not existsOk or not exists then
			return
		end
		local dirOk, isDir = pcall(fs.isDir, p)
		if not dirOk or isDir then
			return
		end
		local name = fs.getName(p)
		if name:sub(-6):lower() ~= ".dfpwm" then
			return
		end
		seen[p] = true
		tracks[#tracks + 1] = { path = p, name = name }
	end
	local first = type(priorityPath) == "string" and priorityPath ~= "" and normPath(priorityPath) or nil
	if first then
		add(first)
	end
	local dirCount, limit = 0, 250
	local function walk(dir, depth)
		if depth > 8 or dirCount >= limit or #tracks >= 400 then
			return
		end
		dirCount = dirCount + 1
		local ok, list = pcall(fs.list, dir)
		if not ok or type(list) ~= "table" then
			return
		end
		table.sort(list, function(a, b)
			local al, bl = a:lower(), b:lower()
			if al == bl then
				return a < b
			end
			return al < bl
		end)
		for _, name in ipairs(list) do
			if name:sub(1, 1) ~= "." and name ~= "rom" and name ~= "System Folder" and name:sub(-5) ~= ".meta" then
				local p = fs.combine(dir, name)
				local isDirOk, isDir = pcall(fs.isDir, p)
				if isDirOk then
					if isDir then
						walk(p, depth + 1)
					else
						add(p)
					end
				end
			end
		end
	end
	walk("", 0)
	table.sort(tracks, function(a, b)
		local al, bl = a.name:lower(), b.name:lower()
		if al == bl then
			return a.path < b.path
		end
		return al < bl
	end)
	return tracks
end

local function indexOfTrack(tracks, path)
	for i, t in ipairs(tracks) do
		if t.path == path then
			return i
		end
	end
	return nil
end

-- SlimeCloud: .dfpwm files from the repository connected in SlimeCloud are
-- streamed into memory, so they take no disk space
local CLOUD_CONFIG = ".slimeos/slimecloud.tbl"

local function cloudRepo()
	if not fs.exists(CLOUD_CONFIG) then
		return nil
	end
	local f = fs.open(CLOUD_CONFIG, "r")
	if not f then
		return nil
	end
	local data = textutils.unserialize(f.readAll() or "")
	f.close()
	if type(data) == "table" and type(data.repo) == "string" and data.repo ~= "" then
		return data.repo
	end
end

local function encodeUrl(path)
	return (path:gsub("[^%w%-%._~/]", function(c)
		return string.format("%%%02X", c:byte())
	end))
end

local function alert(msg)
	if dialog and type(dialog.alert) == "function" then
		dialog.alert("Slime Player", msg)
	end
end

local function httpGet(url)
	url = url .. (url:find("?", 1, true) and "&" or "?") .. "t=" .. os.epoch("utc")
	http.request({ url = url, binary = true })
	return url
end

local function loadCloudList(win)
	local st = win.state
	local repo = cloudRepo()
	if not repo or not http or st.listRequest then
		return
	end
	st.listRepo = repo
	st.listRequest = httpGet("https://api.github.com/repos/" .. repo .. "/git/trees/HEAD?recursive=1")
end

local function setCloudTracks(st, tree)
	local current = st.current and st.tracks[st.current]
	local selected = st.tracks[st.selected or 1]
	local tracks = {}
	for _, t in ipairs(st.tracks) do
		if not t.url then
			tracks[#tracks + 1] = t
		end
	end
	for _, v in ipairs(tree) do
		if v.type == "blob" and v.path:sub(-6):lower() == ".dfpwm" then
			local name = v.path:match("[^/]+$")
			tracks[#tracks + 1] = {
				path = "cloud:" .. v.path,
				name = "@ " .. name,
				size = v.size or 0,
				url = "https://raw.githubusercontent.com/" .. st.listRepo .. "/HEAD/" .. encodeUrl(v.path),
			}
		end
	end
	st.tracks = tracks
	st.current = current and indexOfTrack(tracks, current.path) or nil
	st.selected = selected and indexOfTrack(tracks, selected.path) or 1
end

-- a file-like object over a downloaded string
local function memoryFile(data)
	local pos = 0
	return {
		read = function(n)
			if pos >= #data then
				return nil
			end
			local chunk = data:sub(pos + 1, pos + n)
			pos = pos + #chunk
			return chunk
		end,
		seek = function(_, offset)
			pos = offset
			return pos
		end,
		close = function() end,
	}
end

local function closeStream(win)
	local st = win.state
	if st.handle then
		pcall(st.handle.close)
		st.handle = nil
	end
	st.decoder = nil
	st.pending = nil
end

local function failPlayback(win, msg)
	local st = win.state
	stopSpeaker()
	closeStream(win)
	st.timer = nil
	if st.path then
		st.status = "stopped"
	end
	if dialog and type(dialog.alert) == "function" then
		dialog.alert("Slime Player", msg)
	end
end

local function openStream(win, startByte)
	local st = win.state
	local f, err
	if st.cloudPath == st.path and st.cloudData then
		f = memoryFile(st.cloudData)
	else
		f, err = fs.open(st.path, "rb")
	end
	if not f then
		return false, err or "Cannot open file"
	end
	local target = clamp(math.floor(startByte or 0), 0, st.size or 0)
	if target > 0 then
		if f.seek then
			f.seek("set", target)
		else
			local left = target
			while left > 0 do
				local data = f.read(math.min(CHUNK_BYTES, left))
				if not data or data == "" then
					break
				end
				left = left - #data
			end
		end
	end
	st.handle = f
	st.decoder = newDecoder()
	st.pos = target
	st.startByte = target
	st.queuedEnd = target
	st.playEnd = 0
	st.chunkStart = target
	st.pending = nil
	return true
end

local function prefetchChunk(win)
	local st = win.state
	if st.pending or not st.handle then
		return true
	end
	if st.pos >= st.size then
		return true
	end
	local want = math.min(CHUNK_BYTES, st.size - st.pos)
	local data = st.handle.read(want)
	if not data or data == "" then
		st.pos = st.size
		pcall(st.handle.close)
		st.handle = nil
		return true
	end
	local ok, pcm = pcall(st.decoder, data)
	if not ok or type(pcm) ~= "table" then
		failPlayback(win, "Could not decode this DFPWM file:\n" .. tostring(pcm):sub(1, 160))
		return false
	end
	local startPos = st.pos
	st.pending = { buf = pcm, start = startPos, finish = startPos + #data }
	st.pos = startPos + #data
	return true
end

local function submitPending(win)
	local st = win.state
	if not st.pending then
		return false
	end
	local sp = findSpeaker()
	if not sp then
		failPlayback(win, "No speaker attached.\nAttach a speaker peripheral to play DFPWM audio.")
		return false
	end
	local ok, res = pcall(sp.playAudio, st.pending.buf, currentVolume())
	if not ok then
		failPlayback(win, "The speaker could not play audio:\n" .. tostring(res):sub(1, 160))
		return false
	end
	if not res then
		return false -- speaker buffer is full, retry on speaker_audio_empty
	end
	local dur = (st.pending.finish - st.pending.start) / BYTES_PER_SECOND
	st.playEnd = math.max(now(), st.playEnd or 0) + dur
	st.queuedEnd = st.pending.finish
	st.pending = nil
	return true
end

local function startTicker(win)
	local st = win.state
	if st.status == "playing" and st.timer == nil then
		st.timer = os.startTimer(0.25)
	end
end

local finishTrack, servicePlayback

local function beginPlayback(win, startByte)
	local st = win.state
	if not st.path then
		return false
	end
	stopSpeaker()
	closeStream(win)
	st.timer = nil
	if (st.size or 0) <= 0 then
		st.status = "stopped"
		if dialog and type(dialog.alert) == "function" then
			dialog.alert("Slime Player", "This DFPWM file is empty.")
		end
		return false
	end
	local ok, err = openStream(win, startByte)
	if not ok then
		st.status = "stopped"
		if dialog and type(dialog.alert) == "function" then
			dialog.alert(
				"Slime Player",
				"Unable to open " .. tostring(st.path) .. ":\n" .. tostring(err or "unknown error")
			)
		end
		return false
	end
	st.status = "playing"
	servicePlayback(win)
	startTicker(win)
	return true
end

local function startTrack(win, index, autoPlay)
	local st = win.state
	local t = st.tracks[index]
	if not t then
		return false
	end
	stopSpeaker()
	closeStream(win)
	st.timer = nil
	st.current = index
	st.selected = index
	st.path = t.path
	st.loading = nil
	if t.url and st.cloudPath ~= t.path then
		-- download first; onHttp starts playback when the file arrives
		st.size = t.size
		st.pos = 0
		st.chunkStart = 0
		st.status = "loading"
		st.cloudData, st.cloudPath = nil, nil
		if not http then
			st.status = "stopped"
			alert("HTTP is disabled on this computer.")
			return false
		end
		st.loading = { path = t.path, url = httpGet(t.url), play = autoPlay }
		return true
	end
	local ok, size = true, st.cloudData and #st.cloudData
	if not t.url then
		ok, size = pcall(fs.getSize, t.path)
	end
	if not ok or type(size) ~= "number" then
		size = 0
	end
	st.size = size
	st.pos = 0
	st.chunkStart = 0
	st.pending = nil
	st.status = "stopped"
	if autoPlay then
		return beginPlayback(win, 0)
	end
	return true
end

finishTrack = function(win)
	local st = win.state
	closeStream(win)
	st.timer = nil
	if st.current and st.current < #st.tracks and st.autoAdvance ~= false then
		startTrack(win, st.current + 1, true)
	else
		st.status = "ended"
		st.chunkStart = st.size or 0
		st.pos = st.size or 0
	end
end

servicePlayback = function(win)
	local st = win.state
	if st.status ~= "playing" or not prefetchChunk(win) then
		return
	end
	if st.pending then
		if submitPending(win) then
			prefetchChunk(win) -- decode the next chunk in advance
		end
	elseif st.pos >= st.size and now() >= (st.playEnd or 0) then
		-- wait for the tail to be heard before moving on
		finishTrack(win)
	end
end

local function pausePlayback(win)
	local st = win.state
	if st.status ~= "playing" then
		return
	end
	local resumeAt = playPosition(st)
	stopSpeaker()
	closeStream(win)
	st.timer = nil
	resumeAt = clamp(resumeAt or 0, 0, st.size or 0)
	st.pos = resumeAt
	st.chunkStart = resumeAt
	st.pending = nil
	st.status = "paused"
end

local function stopPlayback(win)
	local st = win.state
	stopSpeaker()
	closeStream(win)
	st.timer = nil
	st.pending = nil
	st.loading = nil
	st.pos = 0
	st.chunkStart = 0
	if st.path then
		st.status = "stopped"
	end
end

local function seekTo(win, byte)
	local st = win.state
	if not st.path then
		return
	end
	local size = st.size or 0
	if size <= 0 or st.status == "loading" then
		return
	end
	byte = clamp(math.floor(byte or 0), 0, size - 1)
	if st.status == "playing" then
		beginPlayback(win, byte)
	else
		closeStream(win)
		st.timer = nil
		st.pos = byte
		st.chunkStart = byte
		if st.status == "ended" then
			st.status = "stopped"
		end
	end
end

local function togglePlay(win)
	local st = win.state
	if st.status == "playing" then
		pausePlayback(win)
		return
	end
	if st.status == "loading" then
		return
	end
	local track = st.current and st.tracks[st.current]
	if track and track.url and st.cloudPath ~= st.path then
		startTrack(win, st.current, true)
		return
	end
	if not st.path or not st.current then
		local idx = st.selected or 1
		if st.tracks[idx] then
			startTrack(win, idx, true)
		elseif dialog and type(dialog.alert) == "function" then
			dialog.alert("Slime Player", "No .dfpwm files found.\nCopy .dfpwm files to a folder and reopen the player.")
		end
		return
	end
	if st.status == "paused" then
		beginPlayback(win, st.chunkStart or 0)
	elseif st.status == "ended" then
		beginPlayback(win, 0)
	else
		beginPlayback(win, st.chunkStart or 0)
	end
end

local function prevTrack(win)
	local st = win.state
	if not st.current then
		local idx = st.selected or 1
		if st.tracks[idx] then
			startTrack(win, idx, true)
		end
		return
	end
	if elapsedTime(st) > 3 or st.current <= 1 then
		startTrack(win, st.current, true)
	else
		startTrack(win, st.current - 1, true)
	end
end

local function nextTrack(win)
	local st = win.state
	if not st.current then
		local idx = st.selected or 1
		if st.tracks[idx] then
			startTrack(win, idx, true)
		end
		return
	end
	if st.current < #st.tracks then
		startTrack(win, st.current + 1, true)
	end
end

local function setVolume(win, lv)
	if not system or not system.setLevel then
		return
	end
	local max = system.max or 7
	lv = clamp(math.floor((lv or 0) + 0.5), 0, max)
	system.setLevel(lv)
	if store and type(store.save) == "function" then
		pcall(store.save)
	elseif type(system.save) == "function" then
		pcall(system.save)
	end
end

local function adjustVolume(win, delta)
	setVolume(win, volumeLevel() + delta)
end

local function moveSelection(win, delta)
	local st = win.state
	local n = #st.tracks
	if n == 0 then
		return
	end
	st.selected = clamp((st.selected or 1) + delta, 1, n)
end

local function seekBy(win, seconds)
	local st = win.state
	if not st.path then
		return
	end
	local target = math.floor((elapsedTime(st) + seconds) * BYTES_PER_SECOND)
	seekTo(win, target)
end

local function layoutFor(win, W, H)
	local L = { W = W, H = H }
	local maxVol = math.max(1, math.floor((system and system.max) or 7))
	L.volCells = maxVol
	L.list = { x = 2, y = 2, w = W - 2, rows = math.max(1, H - 7) }
	L.panelY = H - 5 -- pixel panel: scrubber, 3 rows of buttons, margin
	L.timeY = H - 5
	L.bar = { x = 9, y = H - 5, w = math.max(4, W - 16) }
	L.big = W >= 36 -- room for the volume wedge beside the buttons
	if L.big then
		L.vol = { x = 2, y = H - 4, w = maxVol + 1, h = 3 }
	else
		L.vol = { x = 2, y = H - 1, w = maxVol + 1 }
	end
	local sizes = { { "prev", 4 }, { "play", 5 }, { "stop", 4 }, { "next", 4 } }
	local bx = math.max(1, math.floor((W - 20) / 2) + 1)
	if L.big then
		bx = math.max(bx, L.vol.x + L.vol.w + 1)
	end
	L.buttons = {}
	for _, b in ipairs(sizes) do
		L.buttons[#L.buttons + 1] = { id = b[1], x = bx, y = H - 4, w = b[2], h = 3 }
		bx = bx + b[2] + 1
	end
	local fullHint = "Space Play  N/P Track  +/- Vol  C Cloud"
	L.hint = (#fullHint <= W) and fullHint or "Space  N/P  +/-  C"
	L.hintY = H
	return L
end

local function drawList(c, L, st)
	local list = L.list
	local rows = list.rows
	local n = #st.tracks
	local sel = clamp(st.selected or 1, 1, math.max(1, n))
	local scroll = st.scroll or 0
	if n <= rows then
		scroll = 0
	else
		if sel - 1 < scroll then
			scroll = sel - 1
		end
		if sel > scroll + rows then
			scroll = sel - rows
		end
		scroll = clamp(scroll, 0, n - rows)
	end
	st.scroll = scroll
	c:fill(list.x, list.y, list.w, rows, " ", colors.white, colors.black)
	if n == 0 then
		c:text(list.x + 1, list.y, fit("No .dfpwm files", list.w - 1), colors.lightGray, colors.black)
		return
	end
	for r = 0, rows - 1 do
		local idx = scroll + r + 1
		local t = st.tracks[idx]
		if t then
			local y = list.y + r
			local isCur = st.current == idx
			local bg = idx == sel and colors.blue or colors.black
			local fg = (isCur and idx ~= sel) and colors.lightBlue or colors.white
			c:fill(list.x, y, list.w, 1, " ", fg, bg)
			if isCur then
				c:text(list.x, y, st.status == "paused" and "||" or "\16", fg, bg)
			end
			c:text(list.x + 2, y, fit(t.name, math.max(1, list.w - 2)), fg, bg)
		end
	end
end

-- Pixelbox draws into a "terminal"; this one forwards to the window canvas
local pixelbox
do
	local chunk = loadfile(".slimeos/lib/pixelbox.lua")
	if chunk then
		pixelbox = chunk()
	end
end

local surface, originY, cursorX, cursorY
local box
local fakeTerm = {
	getSize = function()
		return 1, 1
	end,
	getBackgroundColor = function()
		return colors.lightGray
	end,
	setCursorPos = function(x, y)
		cursorX, cursorY = x, y
	end,
	blit = function(text, fg, bg)
		for i = 1, #text do
			surface:text(
				cursorX + i - 1,
				originY + cursorY - 1,
				text:sub(i, i),
				2 ^ tonumber(fg:sub(i, i), 16),
				2 ^ tonumber(bg:sub(i, i), 16)
			)
		end
	end,
}

local ICONS = {
	play = { "#..", "##.", "###", "##.", "#.." },
	pause = { "#.#", "#.#", "#.#", "#.#", "#.#" },
	stop = { "####", "####", "####", "####" },
	prev = { "#..#", "#.#.", "##..", "#.#.", "#..#" },
	next = { "#..#", ".#.#", "..##", ".#.#", "#..#" },
}

local function put(x, y, color)
	local line = box.canvas[y]
	if x >= 1 and x <= box.width and y >= 1 and y <= box.height then
		line[x] = color
	end
end

local function drawIcon(name, x, y, color)
	for j, line in ipairs(ICONS[name]) do
		for i = 1, #line do
			if line:sub(i, i) == "#" then
				put(x + i - 1, y + j - 1, color)
			end
		end
	end
end

local function drawButton(b, playing)
	local left = (b.x - 1) * 2 + 1
	local top = 4 -- first pixel row of the button cells
	local d = b.id == "play" and 9 or 8
	local primary = b.id == "play"
	local ox = left
	local r = d / 2
	for j = 0, d - 1 do
		for i = 0, d - 1 do
			local dx, dy = i + 0.5 - r, j + 0.5 - r
			if dx * dx + dy * dy <= r * r + 0.5 then
				local color = primary and colors.blue or colors.white
				-- light on top, shade at the bottom edge
				if primary and j == 0 then
					color = colors.lightBlue
				end
				put(ox + i, top + j, color)
			end
		end
	end
	local name = b.id
	if primary and playing then
		name = "pause"
	end
	local iw, ih = #ICONS[name][1], #ICONS[name]
	drawIcon(
		name,
		ox + math.floor((d - iw) / 2 + 0.5),
		top + math.floor((d - ih) / 2),
		primary and colors.white or colors.black
	)
end

local function drawPanel(c, L, st, frac)
	local W = L.W
	if not box then
		box = pixelbox.new(fakeTerm, colors.lightGray)
	end
	box:resize(W, 4, colors.lightGray)
	for y = 1, box.height do
		for x = 1, box.width do
			box.canvas[y][x] = colors.lightGray
		end
	end
	-- scrubber: groove, played part and a round knob
	local from = (L.bar.x - 1) * 2 + 1
	local width = L.bar.w * 2
	local knob = from + math.floor(frac * (width - 2) + 0.5)
	for x = from, from + width - 1 do
		put(x, 2, x < knob and colors.blue or colors.gray)
	end
	for y = 1, 3 do
		put(knob, y, colors.blue)
		put(knob + 1, y, colors.blue)
	end
	for _, b in ipairs(L.buttons) do
		drawButton(b, st.status == "playing")
	end
	-- volume wedge: one rising bar per level
	local lv = clamp(volumeLevel(), 0, L.volCells)
	if L.big then
		for i = 1, L.volCells do
			local x = (L.vol.x + i - 1) * 2 + 1
			local h = 2 + math.floor(i * 7 / L.volCells)
			for y = 13 - h, 12 do
				put(x, y, i <= lv and colors.blue or colors.white)
			end
		end
	end
	surface, originY = c, L.panelY
	box:render()
	c:text(L.vol.x, L.big and (L.vol.y + 2) or L.vol.y, "x", lv == 0 and colors.red or colors.gray, colors.lightGray)
	if not L.big then
		for i = 1, L.volCells do
			c:text(L.vol.x + i, L.vol.y, "|", i <= lv and colors.blue or colors.white, colors.lightGray)
		end
	end
end

local function drawWindow(win, c)
	local W, H = c:width(), c:height()
	local st = win.state
	local L = layoutFor(win, W, H)
	local metal = colors.lightGray

	c:fill(1, 1, W, H, " ", colors.black, metal)

	local t = st.current and st.tracks[st.current] or nil
	local name = fit(t and t.name or "Slime Player", W - 2)
	c:text(math.floor((W - #name) / 2) + 1, 1, name, colors.black, metal)

	drawList(c, L, st)

	local el, dur = elapsedTime(st), trackDuration(st)
	local frac = (st.path and dur > 0) and clamp(el / dur, 0, 1) or 0
	drawPanel(c, L, st, frac)
	c:text(2, L.timeY, " " .. fit(fmtTime(el), 5) .. " ", colors.lime, colors.black)
	c:text(L.bar.x + L.bar.w + 1, L.timeY, fit(fmtTime(dur), 5), colors.black, metal)

	local status = findSpeaker() and statusName(st) or "NO SPEAKER"
	c:text(W - #status, H - 1, status, colors.gray, metal)
	c:text(math.max(1, math.floor((W - #L.hint) / 2) + 1), L.hintY, fit(L.hint, W), colors.gray, metal)
end

local function handleButton(win, id)
	if id == "play" then
		togglePlay(win)
	elseif id == "stop" then
		stopPlayback(win)
	elseif id == "prev" then
		prevTrack(win)
	elseif id == "next" then
		nextTrack(win)
	end
end

return function(path)
	local existing = wm.find("music")
	if existing then
		wm.focus("music")
		if type(path) == "string" and path ~= "" then
			local p = normPath(path)
			if p ~= "" and fs.exists(p) and not fs.isDir(p) then
				local tracks = scanTracks(p)
				local idx = indexOfTrack(tracks, p)
				if idx then
					existing.state.tracks = tracks
					existing.state.current = nil
					loadCloudList(existing)
					startTrack(existing, idx, true)
				end
			end
		end
		return existing
	end

	local p = type(path) == "string" and path ~= "" and normPath(path) or nil
	if p == "" then
		p = nil
	end
	if p and (not fs.exists(p) or fs.isDir(p)) then
		if dialog and type(dialog.alert) == "function" then
			dialog.alert("Slime Player", "The audio file could not be found.")
		end
		p = nil
	end
	local tracks = scanTracks(p)
	local initial = nil
	if p then
		initial = indexOfTrack(tracks, p)
		if not initial then
			tracks[#tracks + 1] = { path = p, name = fs.getName(p) }
			initial = #tracks
		end
	end

	local w = math.min(45, math.max(24, screen.w - 4))
	if w > screen.w then
		w = screen.w
	end
	local h = math.min(16, math.max(11, screen.h - 3))
	if h > screen.h - 1 then
		h = math.max(8, screen.h - 1)
	end
	local x = math.max(1, math.floor((screen.w - w) / 2) + 1)
	local y = 2
	if y + h > screen.h then
		y = math.max(2, screen.h - h + 1)
	end

	local st = {
		tracks = tracks,
		selected = initial or 1,
		current = initial,
		path = p,
		size = 0,
		scroll = 0,
		status = "stopped",
		pos = 0,
		chunkStart = 0,
		pending = nil,
		timer = nil,
		autoAdvance = true,
	}

	local win = wm.createWindow({
		kind = "music",
		title = "Slime Player",
		x = x,
		y = y,
		w = w,
		h = h,
		minW = 26,
		minH = 11,
		resizable = true,
		state = st,
		onDraw = function(self, c)
			drawWindow(self, c)
		end,
		onClick = function(self, cx, cy, button)
			if button ~= 1 then
				return
			end
			local state = self.state
			local L = layoutFor(self, self.w - 2, self.h - 2)
			for _, b in ipairs(L.buttons) do
				if cy >= b.y and cy < b.y + b.h and cx >= b.x and cx < b.x + b.w then
					handleButton(self, b.id)
					return
				end
			end
			local bar = L.bar
			if cy == bar.y and cx >= bar.x and cx < bar.x + bar.w and state.path and (state.size or 0) > 0 then
				local frac = (cx - bar.x + 0.5) / bar.w
				seekTo(self, math.floor(clamp(frac, 0, 1) * state.size))
				return
			end
			local vol = L.vol
			if vol and cy >= vol.y and cy < vol.y + (vol.h or 1) and cx >= vol.x and cx < vol.x + vol.w then
				setVolume(self, cx - vol.x)
				return
			end
			local list = L.list
			if cx >= list.x and cx < list.x + list.w and cy >= list.y and cy < list.y + list.rows then
				local idx = (state.scroll or 0) + (cy - list.y) + 1
				if state.tracks[idx] then
					startTrack(self, idx, true)
				end
			end
		end,
		onScroll = function(self, dir)
			local state = self.state
			local L = layoutFor(self, self.w - 2, self.h - 2)
			local rows = L.list.rows
			local n = #state.tracks
			if n <= rows then
				return
			end
			local s = (state.scroll or 0) - (dir or 0)
			state.scroll = clamp(s, 0, n - rows)
		end,
		onCopy = function(self)
			local t = self.state.tracks[self.state.selected or 0]
			return t and t.name
		end,
		onKey = function(self, key)
			local state = self.state
			if key == keys.enter or key == keys.numPadEnter then
				local idx = state.selected or 0
				if state.tracks[idx] then
					startTrack(self, idx, true)
				elseif state.path and state.status == "paused" then
					togglePlay(self)
				end
				return true
			elseif key == keys.up then
				moveSelection(self, -1)
				return true
			elseif key == keys.down then
				moveSelection(self, 1)
				return true
			elseif key == keys.home then
				state.selected = 1
				return true
			elseif key == keys["end"] then
				state.selected = math.max(1, #state.tracks)
				return true
			elseif key == keys.left then
				seekBy(self, -5)
				return true
			elseif key == keys.right then
				seekBy(self, 5)
				return true
			end
			return false
		end,
		onChar = function(self, ch)
			local lower = ch:lower()
			if ch == " " then
				togglePlay(self)
				return true
			elseif lower == "n" then
				nextTrack(self)
				return true
			elseif lower == "p" then
				prevTrack(self)
				return true
			elseif lower == "c" then
				if cloudRepo() then
					loadCloudList(self)
				else
					alert("Connect a repository in SlimeCloud first.")
				end
				return true
			elseif lower == "s" then
				stopPlayback(self)
				return true
			elseif ch == "+" or ch == "=" then
				adjustVolume(self, 1)
				return true
			elseif ch == "-" or ch == "_" then
				adjustVolume(self, -1)
				return true
			end
			return false
		end,
		onTimer = function(self, id)
			local state = self.state
			if state.timer == nil or state.timer ~= id then
				return false
			end
			state.timer = nil
			if state.status ~= "playing" then
				return false
			end
			servicePlayback(self)
			if state.status == "playing" then
				startTicker(self)
			end
			return true
		end,
		onAudioEmpty = function(self)
			local state = self.state
			if state.status ~= "playing" then
				return false
			end
			servicePlayback(self)
			-- restart the ticker in case its timer event was lost
			state.timer = nil
			startTicker(self)
			return true
		end,
		onClose = function(self)
			local state = self.state
			state.timer = nil
			stopSpeaker()
			closeStream(self)
			state.pending = nil
			if state.path then
				state.status = "stopped"
			end
		end,
	})

	win.onHttp = function(self, event, url, res, errRes)
		local state = self.state
		local isList = url == state.listRequest
		local job = state.loading
		if not isList and not (job and job.url == url) then
			return false
		end
		if isList then
			state.listRequest = nil
		else
			state.loading = nil
		end
		if event ~= "http_success" then
			if errRes then
				errRes.close()
			end
			if not isList then
				state.status = "stopped"
			end
			alert("SlimeCloud: " .. tostring(res))
			return true
		end
		local data = res.readAll() or ""
		res.close()
		if isList then
			local answer = textutils.unserializeJSON(data)
			if type(answer) == "table" and type(answer.tree) == "table" then
				setCloudTracks(state, answer.tree)
			else
				alert("SlimeCloud: bad answer from GitHub")
			end
		else
			state.cloudData, state.cloudPath = data, job.path
			state.status = "stopped"
			local idx = indexOfTrack(state.tracks, job.path)
			if idx and job.play then
				startTrack(self, idx, true)
			end
		end
		return true
	end

	if initial then
		startTrack(win, initial, true)
	end
	loadCloudList(win)
	return win
end
