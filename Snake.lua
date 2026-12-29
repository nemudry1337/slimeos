-- Snake 2.0 for SlimeOS / CC:Tweaked
-- Standalone game: copy onto a separate floppy disk and run in SlimeOS or the shell.

-- @slimeos-icon-begin
-- ............
-- .EEEEEE.....
-- .EKKKEE.....
-- .EEEEEE.....
-- .....EE.....
-- .....EE.RRR.
-- .EEEEEE.RRR.
-- .EE.........
-- .EEEEEEEEE..
-- ............
-- ............
-- ............
-- @slimeos-icon-end

local W, H = term.getSize()
local winW, winH, winX, winY, boardW, boardH, boardX, boardY

local _bl = {}
for i = 0, 15 do
  local v = 2 ^ i
  _bl[v] = colors.toBlit(v)
end

local frame, prevFrame = {}, {}

local function configureLayout()
  W, H = term.getSize()
  winW = math.min(W - 2, 42)
  winH = math.min(H - 2, 18)
  winX = math.max(2, math.floor((W - winW) / 2) + 1)
  winY = math.max(2, math.floor((H - winH) / 2) + 1)
  boardW = math.max(10, winW - 4)
  boardH = math.max(6, winH - 6)
  boardX = winX + 2
  boardY = winY + 3
  prevFrame = {}
end
configureLayout()

local function beginFrame()
  local blank = " " .. _bl[colors.black] .. _bl[colors.lightGray]
  for y = 1, H do
    local row = frame[y]
    if not row then row = {}; frame[y] = row end
    for x = 1, W do row[x] = blank end
    for x = W + 1, #row do row[x] = nil end
  end
  for y = H + 1, #frame do frame[y] = nil end
end

local function writeAt(x, y, text, fg, bg)
  if y < 1 or y > H or x > W then return end
  text = tostring(text or "")
  if x < 1 then text = text:sub(2 - x); x = 1 end
  local avail = W - x + 1
  if avail <= 0 or #text == 0 then return end
  if #text > avail then text = text:sub(1, avail) end
  local row = frame[y]
  local fc = _bl[fg or colors.black] or "f"
  local bc = _bl[bg or colors.white] or "0"
  for i = 1, #text do
    row[x + i - 1] = text:sub(i, i) .. fc .. bc
  end
end

local function fillRect(x, y, w, h, ch, fg, bg)
  if w <= 0 or h <= 0 then return end
  local fc = _bl[fg or colors.black] or "f"
  local bc = _bl[bg or colors.white] or "0"
  local cell = (ch or " ") .. fc .. bc
  local x1, x2 = math.max(1, x), math.min(W, x + w - 1)
  local y1, y2 = math.max(1, y), math.min(H, y + h - 1)
  for ry = y1, y2 do
    local row = frame[ry]
    for rx = x1, x2 do row[rx] = cell end
  end
end

local function renderFrame()
  if term.setCursorBlink then term.setCursorBlink(false) end
  for y = 1, H do
    local row = frame[y]
    local old = prevFrame[y]
    if not old then old = {}; prevFrame[y] = old end
    local x = 1
    while x <= W do
      if old[x] == row[x] then
        x = x + 1
      else
        local first = x
        local cs, fs, bs = {}, {}, {}
        while x <= W and old[x] ~= row[x] do
          local cell = row[x]
          old[x] = cell
          cs[#cs + 1] = cell:sub(1, 1)
          fs[#fs + 1] = cell:sub(2, 2)
          bs[#bs + 1] = cell:sub(3, 3)
          x = x + 1
        end
        term.setCursorPos(first, y)
        term.blit(table.concat(cs), table.concat(fs), table.concat(bs))
      end
    end
  end
end

-- Speaker & retro chiptune music
local speaker = nil
local function findSpeaker()
  if not peripheral or type(peripheral.find) ~= "function" then return nil end
  local ok, s = pcall(peripheral.find, "speaker")
  if ok and s and type(s.playNote) == "function" then return s end
  return nil
end
speaker = findSpeaker()
local soundOn = speaker ~= nil

local MUSIC_INTERVAL = 0.17
local MUSIC_NOTES = {
  12, 0, 16, 19, 0, 16, 14, 0,
  12, 0, 14, 16, 0, 19, 21, 0,
  24, 0, 21, 19, 0, 17, 16, 0,
  14, 16, 17, 19, 16, 0, 14, 0,
}
local musicStep = 0
local musicTimer = nil

local function stopSpeaker()
  if speaker and type(speaker.stop) == "function" then pcall(speaker.stop) end
end

local function stopMusic()
  if musicTimer then pcall(os.cancelTimer, musicTimer); musicTimer = nil end
end

local function startMusic()
  if soundOn and speaker and not musicTimer then
    musicTimer = os.startTimer(MUSIC_INTERVAL)
  end
end

local function playSfx(inst, vol, pitch)
  if not soundOn or not speaker then return end
  local ok = pcall(speaker.playNote, inst, vol, pitch)
  if not ok then speaker = nil; stopMusic() end
end

local function loadBest()
  if not fs or not shell then return 0 end
  local ok, p = pcall(function()
    return fs.combine(fs.getDir(shell.getRunningProgram() or "Snake.lua"), ".snake_highscore")
  end)
  if not ok or not fs.exists(p) or fs.isDir(p) then return 0 end
  local f = fs.open(p, "r")
  if not f then return 0 end
  local v = tonumber(f.readAll() or "0") or 0
  f.close()
  return math.max(0, math.floor(v))
end

local function saveBest(v)
  if not fs or not shell then return end
  pcall(function()
    local p = fs.combine(fs.getDir(shell.getRunningProgram() or "Snake.lua"), ".snake_highscore")
    local f = fs.open(p, "w")
    if f then f.write(tostring(v)); f.close() end
  end)
end

local snake, occ, dir, dirQueue, food, score, best, over, won, paused, timerId
best = loadBest()

local function setOcc(x, y, val)
  if not occ[y] then occ[y] = {} end
  occ[y][x] = val
end

local function placeFood()
  local free = {}
  for y = 1, boardH do
    local row = occ[y]
    for x = 1, boardW do
      if not (row and row[x]) then free[#free + 1] = { x = x, y = y } end
    end
  end
  if #free == 0 then
    food, over, won = nil, true, true
    stopMusic()
    playSfx("pling", 1.2, 24)
    return
  end
  local f = free[math.random(#free)]
  f.gold = (math.random(6) == 1)
  food = f
end

local function tickDelay()
  return math.max(0.08, 0.21 - math.min(score, 35) * 0.0035)
end

local function resetGame()
  if timerId then pcall(os.cancelTimer, timerId); timerId = nil end
  stopMusic()
  local cx = math.floor((boardW + 1) / 2)
  local cy = math.floor((boardH + 1) / 2)
  snake = { { x = cx + 1, y = cy }, { x = cx, y = cy }, { x = cx - 1, y = cy } }
  occ = {}
  for _, s in ipairs(snake) do setOcc(s.x, s.y, true) end
  dir = { x = 1, y = 0 }
  dirQueue = {}
  score = 0
  musicStep = 0
  over, won, paused = false, false, false
  placeFood()
  timerId = os.startTimer(tickDelay())
  playSfx("pling", 0.8, 12)
  startMusic()
end

local function togglePause()
  if over then return end
  paused = not paused
  if timerId then pcall(os.cancelTimer, timerId); timerId = nil end
  if paused then
    stopMusic()
    stopSpeaker()
  else
    timerId = os.startTimer(tickDelay())
    startMusic()
  end
end

local function stepGame()
  if over or paused then return end
  if #dirQueue > 0 then
    dir = table.remove(dirQueue, 1)
    playSfx("hat", 0.3, 18)
  end
  local head = snake[1]
  local nx, ny = head.x + dir.x, head.y + dir.y
  if nx < 1 or nx > boardW or ny < 1 or ny > boardH then
    over = true
    stopMusic()
    playSfx("bass", 1.1, 4)
    return
  end
  local ate = food and nx == food.x and ny == food.y
  local tail = snake[#snake]
  if occ[ny] and occ[ny][nx] and (ate or nx ~= tail.x or ny ~= tail.y) then
    over = true
    stopMusic()
    playSfx("bass", 1.1, 4)
    return
  end
  if not ate then
    table.remove(snake)
    setOcc(tail.x, tail.y, nil)
  end
  table.insert(snake, 1, { x = nx, y = ny })
  setOcc(nx, ny, true)
  if ate then
    score = score + (food.gold and 3 or 1)
    if score > best then
      best = score
      saveBest(best)
    end
    playSfx("pling", 1.0, food.gold and 24 or math.min(22, 14 + (score % 9)))
    placeFood()
  end
end

local function headChar()
  if dir.x == 1 then return ">"
  elseif dir.x == -1 then return "<"
  elseif dir.y == -1 then return "^"
  else return "v" end
end

local function draw()
  beginFrame()
  -- Mac OS 9.0 Platinum window + drop shadow
  fillRect(winX + 1, winY + 1, winW, winH, " ", colors.gray, colors.gray)
  fillRect(winX, winY, winW, winH, " ", colors.black, colors.white)
  fillRect(winX, winY, winW, 1, "=", colors.lightBlue, colors.blue)

  local title = " Snake 2.0 "
  writeAt(winX + math.floor((winW - #title) / 2), winY, title, colors.white, colors.blue)

  -- Score, Best, Speed & Music bar
  writeAt(winX + 2, winY + 1, "Score:" .. score, colors.blue, colors.white)
  writeAt(winX + 12, winY + 1, "Best:" .. best, colors.gray, colors.white)
  local lv = math.min(9, math.floor(score / 5) + 1)
  writeAt(winX + 22, winY + 1, "Spd:" .. lv, colors.orange, colors.white)
  local snd = speaker and (soundOn and " MUS " or " MUTE") or " --- "
  writeAt(winX + winW - #snd - 1, winY + 1, snd, soundOn and colors.white or colors.gray, soundOn and colors.green or colors.lightGray)

  -- Board frame & subtle checkerboard field
  fillRect(boardX - 1, boardY - 1, boardW + 2, boardH + 2, " ", colors.gray, colors.lightGray)
  for by = 1, boardH do
    local row = frame[boardY + by - 1]
    for bx = 1, boardW do
      local bg = ((bx + by) % 2 == 0) and colors.black or colors.gray
      row[boardX + bx - 1] = " " .. _bl[colors.white] .. _bl[bg]
    end
  end

  if food then
    local fbg = ((food.x + food.y) % 2 == 0) and colors.black or colors.gray
    local fcol = food.gold and colors.yellow or colors.red
    writeAt(boardX + food.x - 1, boardY + food.y - 1, food.gold and "$" or "@", fcol, fbg)
  end

  local n = #snake
  for i = 1, n do
    local s = snake[i]
    local sx, sy = boardX + s.x - 1, boardY + s.y - 1
    if i == 1 then
      writeAt(sx, sy, headChar(), colors.black, colors.lime)
    elseif i == n then
      writeAt(sx, sy, "o", colors.lime, colors.green)
    elseif i % 2 == 0 then
      writeAt(sx, sy, " ", colors.green, colors.green)
    else
      writeAt(sx, sy, " ", colors.lime, colors.lime)
    end
  end

  if over or paused then
    local msg = won and " YOU WIN! Press R " or (over and " GAME OVER - Press R " or " PAUSED - Space ")
    local mx = boardX + math.max(0, math.floor((boardW - #msg) / 2))
    local my = boardY + math.floor(boardH / 2)
    writeAt(mx, my, msg:sub(1, boardW), colors.black, colors.yellow)
  end

  -- Footer
  local footY = winY + winH - 1
  fillRect(winX, footY, winW, 1, " ", colors.black, colors.lightGray)
  local hint = "WASD/Arrows | P:Pause | M:Music | Q:Exit"
  writeAt(winX + 1, footY, hint:sub(1, winW - 2), colors.black, colors.lightGray)

  renderFrame()
end

math.randomseed(math.floor(os.clock() * 1000) + (os.getComputerID and os.getComputerID() * 7919 or 0))
resetGame()
draw()

while true do
  local ev = { os.pullEventRaw() }
  if ev[1] == "terminate" then
    break
  elseif ev[1] == "timer" and ev[2] == timerId then
    stepGame()
    if not over and not paused then
      timerId = os.startTimer(tickDelay())
    else
      timerId = nil
    end
    draw()
  elseif ev[1] == "timer" and musicTimer and ev[2] == musicTimer then
    musicTimer = nil
    if soundOn and not paused and not over then
      musicStep = (musicStep % #MUSIC_NOTES) + 1
      local note = MUSIC_NOTES[musicStep]
      if note > 0 then
        playSfx("bit", 0.65, note)
      end
      startMusic()
    end
  elseif ev[1] == "key" then
    local k = ev[2]
    if k == keys.q or k == keys.escape then
      break
    elseif k == keys.r or k == keys.enter or k == keys.numPadEnter then
      resetGame()
      draw()
    elseif k == keys.space or k == keys.p then
      togglePause()
      draw()
    elseif k == keys.m then
      if not speaker then speaker = findSpeaker() end
      if speaker then
        soundOn = not soundOn
        if soundOn and not paused and not over then
          startMusic()
        else
          stopMusic()
          stopSpeaker()
        end
      end
      draw()
    elseif not over and not paused then
      local dx, dy
      if k == keys.up or k == keys.w then dx, dy = 0, -1
      elseif k == keys.down or k == keys.s then dx, dy = 0, 1
      elseif k == keys.left or k == keys.a then dx, dy = -1, 0
      elseif k == keys.right or k == keys.d then dx, dy = 1, 0 end
      if dx then
        local last = dirQueue[#dirQueue] or dir
        if (dx ~= last.x or dy ~= last.y) and not (dx == -last.x and dy == -last.y) and #dirQueue < 2 then
          dirQueue[#dirQueue + 1] = { x = dx, y = dy }
        end
      end
    end
  elseif ev[1] == "peripheral" or ev[1] == "peripheral_detach" then
    speaker = findSpeaker()
    if not speaker then
      stopMusic()
    elseif soundOn and not paused and not over then
      startMusic()
    end
    draw()
  elseif ev[1] == "term_resize" then
    configureLayout()
    draw()
  end
end

if timerId then pcall(os.cancelTimer, timerId) end
stopMusic()
stopSpeaker()
