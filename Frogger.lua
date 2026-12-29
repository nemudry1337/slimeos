-- Frogger for CC:Tweaked / SlimeOS
-- Standalone game: no SlimeOS files, settings, or system components are changed.
-- Controls: Arrow keys or WASD, P = pause, M = toggle speaker music, Q = quit.
-- Handles terminal resizing during play and safely stops audio on exit/pause.

-- @slimeos-icon-begin
-- ...##....##.
-- ...##....##.
-- ..###....###
-- ..########..
-- .##########.
-- ############
-- ############
-- .##########.
-- ..########..
-- ...##..##...
-- ..###..###..
-- ............
-- @slimeos-icon-end

local WANTED_WIDTH = 43
local FIELD_HEIGHT = 13
local FIELD_WIDTH = WANTED_WIDTH
local TICK_SECONDS = 0.16
local START_LIVES = 3
local START_TIME = 45

local C = colors
local function colorCode(name, fallback)
  local value = C and C[name]
  if not value then return fallback end
  local map = {
    [C.white] = "f", [C.orange] = "e", [C.magenta] = "d", [C.lightBlue] = "c",
    [C.yellow] = "b", [C.lime] = "a", [C.pink] = "9", [C.gray] = "8",
    [C.lightGray] = "7", [C.cyan] = "6", [C.purple] = "5", [C.blue] = "4",
    [C.brown] = "3", [C.green] = "2", [C.red] = "1", [C.black] = "0"
  }
  return map[value] or fallback
end

local COL = {
  black = colorCode("black", "0"), white = colorCode("white", "f"),
  green = colorCode("green", "2"), lime = colorCode("lime", "a"),
  blue = colorCode("blue", "4"), lightBlue = colorCode("lightBlue", "c"),
  brown = colorCode("brown", "3"), yellow = colorCode("yellow", "b"),
  gray = colorCode("gray", "8"), lightGray = colorCode("lightGray", "7"),
  red = colorCode("red", "1"), orange = colorCode("orange", "e")
}

-- Optional CC:Tweaked speaker support. The game remains fully playable without one.
local speaker = nil
if peripheral and type(peripheral.find) == "function" then
  local ok, found = pcall(peripheral.find, "speaker")
  if ok and found and type(found.playNote) == "function" then speaker = found end
end
local soundEnabled = speaker ~= nil
local MUSIC_INTERVAL = 0.18

-- Original short chiptune loop (Minecraft Note Block "bit" instrument).
-- 0 entries are rests. Pitches are semitones in the CC:Tweaked speaker API.
local MUSIC_NOTES = {
  19, 0, 19, 22, 0, 19, 17, 0,
  15, 0, 17, 19, 0, 17, 15, 0,
  12, 0, 12, 15, 0, 17, 19, 0,
  22, 0, 21, 19, 17, 0, 15, 0
}

local function playTone(instrument, volume, pitch)
  if not soundEnabled or not speaker then return false end
  -- A speaker may be unplugged while the game is running. Never let audio
  -- errors interrupt gameplay or leave a dead music loop running.
  local ok, accepted = pcall(speaker.playNote, instrument or "bit", volume or 0.9, pitch or 12)
  if not ok then
    soundEnabled = false
    return false
  end
  -- CC:Tweaked returns false when its per-tick note budget is full.
  return accepted ~= false
end

local function stopSpeaker()
  -- stop() is not present on every older CC:Tweaked build, so guard it.
  if speaker and type(speaker.stop) == "function" then
    pcall(speaker.stop)
  end
end

local function safeSetCursor(x, y)
  local tw, th = term.getSize()
  if x >= 1 and x <= tw and y >= 1 and y <= th then term.setCursorPos(x, y) end
end

local function centerText(y, text, fg, bg)
  local tw, th = term.getSize()
  if y < 1 or y > th then return end
  local x = math.max(1, math.floor((tw - #text) / 2) + 1)
  term.setTextColor(fg or C.white)
  term.setBackgroundColor(bg or C.black)
  safeSetCursor(x, y)
  term.write(text:sub(1, math.max(0, tw - x + 1)))
end

local drawTitle

local function waitForStart()
  while true do
    local event, key = os.pullEventRaw()
    if event == "terminate" then return false end
    if event == "term_resize" then return "resize" end
    if event == "key" and (key == keys.enter or key == keys.space) then return true end
    if event == "key" and key == keys.q then return false end
    if event == "key" and key == keys.m and speaker then
      soundEnabled = not soundEnabled
      if not soundEnabled then stopSpeaker() end
      drawTitle()
    end
  end
end

local function makeLane(y, kind, direction, interval, length, spacing, offset)
  local lane = {
    y = y, kind = kind, dir = direction, interval = interval,
    length = length, items = {}
  }
  local count = math.max(2, math.floor((FIELD_WIDTH + spacing - 1) / spacing))
  for i = 0, count - 1 do
    local x = ((offset + i * spacing - 1) % FIELD_WIDTH) + 1
    lane.items[#lane.items + 1] = { x = x, len = length }
  end
  return lane
end

local function itemCovers(lane, x)
  for i = 1, #lane.items do
    local item = lane.items[i]
    local distance = (x - item.x) % FIELD_WIDTH
    if distance < item.len then return true end
  end
  return false
end

local function moveLane(lane)
  for i = 1, #lane.items do
    local item = lane.items[i]
    item.x = ((item.x - 1 + lane.dir) % FIELD_WIDTH) + 1
  end
end

local function newLanes(level)
  local speedUp = math.floor((level - 1) / 2)
  local lanes = {}
  local water = {
    {2, 1, 4, 7, 12, 1},
    {3, -1, 5, 6, 11, 4},
    {4, 1, 3, 8, 13, 7},
    {5, -1, 4, 6, 12, 2}
  }
  local road = {
    {7, -1, 2, 3, 10, 4},
    {8, 1, 3, 3, 12, 1},
    {9, -1, 2, 2, 9, 6},
    {10, 1, 4, 3, 11, 3},
    {11, -1, 3, 2, 10, 8}
  }
  for i = 1, #water do
    local v = water[i]
    lanes[#lanes + 1] = makeLane(v[1], "water", v[2], math.max(1, v[3] - speedUp), v[4], v[5], v[6])
  end
  for i = 1, #road do
    local v = road[i]
    lanes[#lanes + 1] = makeLane(v[1], "road", v[2], math.max(1, v[3] - speedUp), v[4], v[5], v[6])
  end
  return lanes
end

local function homeCenters()
  local result = {}
  for i = 1, 5 do
    result[i] = 2 + math.floor(((FIELD_WIDTH - 3) * (i - 1) / 4) + 0.5)
  end
  return result
end

local function buildRow(fillChar, fg, bg)
  local chars, fgs, bgs = {}, {}, {}
  for x = 1, FIELD_WIDTH do
    chars[x], fgs[x], bgs[x] = fillChar or " ", fg or COL.white, bg or COL.black
  end
  return chars, fgs, bgs
end

local function put(chars, fgs, bgs, x, ch, fg, bg)
  if x >= 1 and x <= FIELD_WIDTH then
    chars[x], fgs[x], bgs[x] = ch, fg, bg
  end
end

local function writeFieldRow(screenY, chars, fgs, bgs, left)
  term.setCursorPos(left, screenY)
  term.blit(table.concat(chars), table.concat(fgs), table.concat(bgs))
end

drawTitle = function()
  local tw, th = term.getSize()
  term.setBackgroundColor(C.black)
  term.setTextColor(C.white)
  term.clear()
  centerText(math.max(2, math.floor(th / 2) - 4), "F R O G G E R", C.lime, C.black)
  centerText(math.max(3, math.floor(th / 2) - 1), "CROSS THE ROAD. CROSS THE RIVER.", C.white, C.black)
  centerText(math.max(4, math.floor(th / 2) + 2), "ARROWS / WASD  -  MOVE", C.lightBlue, C.black)
  local soundLabel = speaker and (soundEnabled and "ON" or "OFF") or "NO SPEAKER"
  centerText(math.max(5, math.floor(th / 2) + 3), "P - PAUSE     M - SOUND " .. soundLabel, C.lightBlue, C.black)
  centerText(math.max(6, math.floor(th / 2) + 4), "Q - QUIT", C.lightBlue, C.black)
  centerText(math.max(7, math.floor(th / 2) + 6), "PRESS ENTER OR SPACE", C.yellow, C.black)
  centerText(th, "A small retro game for CC:Tweaked", C.gray, C.black)
end

local function drawSmallScreen()
  term.setBackgroundColor(C.black)
  term.setTextColor(C.white)
  term.clear()
  local tw, th = term.getSize()
  centerText(math.floor(th / 2) - 1, "FROGGER NEEDS A LARGER TERMINAL", C.yellow, C.black)
  centerText(math.floor(th / 2) + 1, "Use at least 28 columns and 18 rows.", C.white, C.black)
  centerText(th, "Press Q to quit", C.gray, C.black)
end

local function runGame()
  local level, score, lives = 1, 0, START_LIVES
  local homes = {false, false, false, false, false}
  local frog = { x = math.floor(FIELD_WIDTH / 2), y = FIELD_HEIGHT }
  local lanes = newLanes(level)
  local ticks, timeLeft = 0, START_TIME
  local furthestRow = FIELD_HEIGHT
  local paused, gameOver = false, false
  local message, messageTicks = "", 0
  local musicStep = 0
  local musicTimer = soundEnabled and os.startTimer(MUSIC_INTERVAL) or nil
  -- A separate one-second timer keeps the displayed countdown accurate.
  -- World animation ticks are 0.16s and must not be used as a clock.
  local lifeTimer = os.startTimer(1)

  local function resetLifeTimer()
    if lifeTimer then pcall(os.cancelTimer, lifeTimer) end
    lifeTimer = os.startTimer(1)
  end

  local function stopLifeTimer()
    if lifeTimer then
      pcall(os.cancelTimer, lifeTimer)
      lifeTimer = nil
    end
  end

  local function stopMusic()
    if musicTimer then
      pcall(os.cancelTimer, musicTimer)
      musicTimer = nil
    end
  end

  local function startMusic()
    if soundEnabled and not paused and not gameOver and not musicTimer then
      musicTimer = os.startTimer(MUSIC_INTERVAL)
    end
  end

  local function toggleSound()
    if not speaker then return end
    soundEnabled = not soundEnabled
    if soundEnabled then
      startMusic()
      playTone("bit", 0.9, 19)
    else
      stopMusic()
      if type(speaker.stop) == "function" then pcall(speaker.stop) end
    end
  end

  local function resetFrog()
    frog.x = math.floor(FIELD_WIDTH / 2)
    frog.y = FIELD_HEIGHT
    timeLeft = START_TIME
    furthestRow = FIELD_HEIGHT
    resetLifeTimer()
  end

  local function loseLife(reason)
    lives = lives - 1
    playTone("bit", 1.15, 5)
    message = reason or "SPLASH!"
    messageTicks = 9
    resetFrog()
    if lives <= 0 then gameOver = true end
  end

  local function finishHome()
    local centers = homeCenters()
    local chosen
    for i = 1, #centers do
      if math.abs(frog.x - centers[i]) <= 1 then chosen = i break end
    end
    if not chosen or homes[chosen] then
      loseLife("WRONG HOME!")
      return false
    end
    homes[chosen] = true
    playTone("pling", 1.0, 21)
    score = score + 50 + timeLeft * 2
    message = "NICE! HOME " .. chosen
    messageTicks = 12
    if homes[1] and homes[2] and homes[3] and homes[4] and homes[5] then
      level = level + 1
      homes = {false, false, false, false, false}
      lanes = newLanes(level)
      score = score + 100
      playTone("pling", 1.3, 24)
      message = "LEVEL " .. level .. "!"
      messageTicks = 18
    end
    resetFrog()
    return true
  end

  local function checkCurrentTile()
    -- Resolve hazards immediately after a player move. Waiting for the next
    -- world timer allowed rapid key presses to leave a dangerous tile first.
    if frog.y >= 2 and frog.y <= 5 then
      for i = 1, #lanes do
        local lane = lanes[i]
        if lane.y == frog.y and lane.kind == "water" and not itemCovers(lane, frog.x) then
          loseLife("SPLASH! MISSED A LOG")
          return false
        end
      end
    elseif frog.y >= 7 and frog.y <= 11 then
      for i = 1, #lanes do
        local lane = lanes[i]
        if lane.y == frog.y and lane.kind == "road" and itemCovers(lane, frog.x) then
          loseLife("HIT BY A CAR!")
          return false
        end
      end
    end
    return true
  end

  local function moveFrog(dx, dy)
    if paused or gameOver then return end
    local nx, ny = frog.x + dx, frog.y + dy
    if nx < 1 or nx > FIELD_WIDTH or ny < 1 or ny > FIELD_HEIGHT then return end
    frog.x, frog.y = nx, ny
    playTone("bit", 0.8, dy < 0 and 19 or (dy > 0 and 13 or 16))

    -- Resolve the destination before awarding points. A step into a car,
    -- water, or an invalid home must never grant forward-progress points.
    local earnsProgress = dy < 0 and ny < furthestRow
    if frog.y == 1 then
      local completedHome = finishHome()
      if completedHome and earnsProgress then score = score + 10 end
      return
    end
    if not checkCurrentTile() then return end

    -- Award forward progress only after the destination is confirmed safe.
    -- Moving back and forth over already reached rows cannot farm points.
    if earnsProgress then
      score = score + 10
      furthestRow = ny
    end
  end

  local function screenFits()
    local sw, sh = term.getSize()
    return sw >= FIELD_WIDTH + 2 and sh >= 18
  end

  local function draw()
    local sw, sh = term.getSize()
    if not screenFits() then
      term.setBackgroundColor(C.black)
      term.setTextColor(C.white)
      term.clear()
      centerText(math.max(2, math.floor(sh / 2) - 2), "FROGGER PAUSED: TERMINAL TOO SMALL", C.yellow, C.black)
      centerText(math.max(3, math.floor(sh / 2)), "Restore the previous terminal size.", C.white, C.black)
      centerText(math.max(4, math.floor(sh / 2) + 2), "The game timer is stopped.", C.lightBlue, C.black)
      centerText(sh, "Q - QUIT", C.gray, C.black)
      return
    end
    term.setBackgroundColor(C.black)
    term.setTextColor(C.white)
    term.clear()
    local left = math.max(1, math.floor((sw - FIELD_WIDTH) / 2) + 1)
    local top = 4

    centerText(1, string.format("FROGGER   SCORE %05d   LIVES %d   LEVEL %d   TIME %02d", score, lives, level, timeLeft), C.white, C.black)
    centerText(2, "FILL THE FIVE HOME SPOTS", C.lightBlue, C.black)

    for row = 1, FIELD_HEIGHT do
      local chars, fgs, bgs
      if row == 1 or row == 6 or row >= 12 then
        chars, fgs, bgs = buildRow(" ", COL.white, COL.green)
      elseif row >= 2 and row <= 5 then
        chars, fgs, bgs = buildRow("~", COL.lightBlue, COL.blue)
      else
        chars, fgs, bgs = buildRow(" ", COL.white, COL.gray)
      end

      if row == 1 then
        local centers = homeCenters()
        for i = 1, #centers do
          local center = centers[i]
          local marker = homes[i] and "*" or "O"
          put(chars, fgs, bgs, center - 1, "[", COL.black, COL.lime)
          put(chars, fgs, bgs, center, marker, homes[i] and COL.yellow or COL.white, COL.green)
          put(chars, fgs, bgs, center + 1, "]", COL.black, COL.lime)
        end
      end

      local lane
      for i = 1, #lanes do if lanes[i].y == row then lane = lanes[i] break end end
      if lane then
        for i = 1, #lane.items do
          local item = lane.items[i]
          for dx = 0, item.len - 1 do
            local x = ((item.x + dx - 1) % FIELD_WIDTH) + 1
            if lane.kind == "water" then
              local ch = (dx == 0 and item.len > 2) and "[" or ((dx == item.len - 1 and item.len > 2) and "]" or "=")
              put(chars, fgs, bgs, x, ch, COL.yellow, COL.brown)
            else
              local ch = item.len >= 3 and (dx == 0 and "[" or (dx == item.len - 1 and "]" or "=")) or "="
              put(chars, fgs, bgs, x, ch, COL.white, COL.red)
            end
          end
        end
      end

      if frog.y == row then
        put(chars, fgs, bgs, frog.x, "@", COL.yellow, row >= 2 and row <= 5 and COL.blue or (row >= 7 and row <= 11 and COL.gray or COL.green))
      end
      writeFieldRow(top + row - 1, chars, fgs, bgs, left)
    end

    local footer = "ARROWS/WASD MOVE  P PAUSE  M SOUND  Q QUIT"
    centerText(top + FIELD_HEIGHT + 1, footer, C.lightBlue, C.black)
    if messageTicks > 0 and message ~= "" then
      centerText(top + FIELD_HEIGHT + 2, message, C.yellow, C.black)
    end
    if paused then centerText(math.floor(sh / 2), "   PAUSED - PRESS P TO CONTINUE   ", C.yellow, C.black) end
  end

  local function updateWorld()
    ticks = ticks + 1
    local riverLane
    for i = 1, #lanes do
      local lane = lanes[i]
      if lane.y == frog.y and lane.kind == "water" then riverLane = lane break end
    end

    local carry = 0
    if riverLane then
      if not itemCovers(riverLane, frog.x) then
        loseLife("SPLASH! MISSED A LOG")
        return
      end
      if ticks % riverLane.interval == 0 then carry = riverLane.dir end
    end

    for i = 1, #lanes do
      local lane = lanes[i]
      if ticks % lane.interval == 0 then moveLane(lane) end
    end

    if riverLane then
      frog.x = frog.x + carry
      if frog.x < 1 or frog.x > FIELD_WIDTH or not itemCovers(riverLane, frog.x) then
        loseLife("SPLASH! THE LOG MOVED AWAY")
        return
      end
    end

    for i = 1, #lanes do
      local lane = lanes[i]
      if lane.y == frog.y and lane.kind == "road" and itemCovers(lane, frog.x) then
        loseLife("HIT BY A CAR!")
        return
      end
    end

    if messageTicks > 0 then messageTicks = messageTicks - 1 end
  end

  draw()
  local timer = os.startTimer(TICK_SECONDS)
  playTone("bit", 0.9, 16)
  while not gameOver do
    local event, p1 = os.pullEventRaw()
    if event == "terminate" then
      stopMusic()
      stopLifeTimer()
      stopSpeaker()
      return "quit"
    elseif event == "timer" and p1 == timer then
      if not paused and screenFits() then updateWorld() end
      draw()
      timer = os.startTimer(TICK_SECONDS)
    elseif event == "timer" and p1 == lifeTimer then
      lifeTimer = nil
      if not paused and screenFits() then
        timeLeft = timeLeft - 1
        if timeLeft <= 0 then loseLife("TIME'S UP!") end
      end
      -- loseLife/resetFrog may already have scheduled a fresh timer.
      if not lifeTimer then lifeTimer = os.startTimer(1) end
    elseif event == "timer" and musicTimer and p1 == musicTimer then
      musicTimer = nil
      if soundEnabled and not paused then
        musicStep = musicStep % #MUSIC_NOTES + 1
        local note = MUSIC_NOTES[musicStep]
        if note > 0 then playTone("bit", 0.75, note) end
        startMusic()
      end
    elseif event == "key" then
      if p1 == keys.q then
        stopMusic()
        stopLifeTimer()
        stopSpeaker()
        return "quit"
      elseif p1 == keys.p then
        paused = not paused
        if paused then
          stopMusic()
          stopSpeaker()
        else
          startMusic()
        end
        draw()
      elseif p1 == keys.m then
        toggleSound()
        draw()
      elseif not paused and screenFits() then
        if p1 == keys.up or p1 == keys.w then moveFrog(0, -1)
        elseif p1 == keys.down or p1 == keys.s then moveFrog(0, 1)
        elseif p1 == keys.left or p1 == keys.a then moveFrog(-1, 0)
        elseif p1 == keys.right or p1 == keys.d then moveFrog(1, 0) end
        draw()
      end
    elseif event == "term_resize" then
      if not screenFits() then
        stopMusic()
        stopSpeaker()
      elseif not paused then
        startMusic()
      end
      draw()
    end
  end

  stopMusic()
  stopLifeTimer()
  stopSpeaker()
  playTone("bit", 1.1, 4)

  local function drawGameOver()
    local _, height = term.getSize()
    term.setBackgroundColor(C.black)
    term.setTextColor(C.white)
    term.clear()
    centerText(math.max(2, math.floor(height / 2) - 2), "GAME OVER", C.orange, C.black)
    centerText(math.max(3, math.floor(height / 2)), string.format("FINAL SCORE: %d", score), C.white, C.black)
    centerText(math.max(4, math.floor(height / 2) + 2), "ENTER - PLAY AGAIN     Q - QUIT", C.lightBlue, C.black)
  end

  drawGameOver()
  while true do
    local event, key = os.pullEventRaw()
    if event == "terminate" then return "quit" end
    if event == "term_resize" then
      drawGameOver()
    elseif event == "key" then
      if key == keys.q then return "quit" end
      if key == keys.enter or key == keys.space then return "restart" end
    end
  end
end

local oldX, oldY = term.getCursorPos()
local oldText, oldBg = term.getTextColor(), term.getBackgroundColor()
local ok, err = xpcall(function()
  local launchGame = false
  while true do
    local sw, sh = term.getSize()
    FIELD_WIDTH = math.max(26, math.min(WANTED_WIDTH, sw - 2))
    if sw < 28 or sh < 18 then
      launchGame = false
      drawSmallScreen()
      while true do
        local event, key = os.pullEventRaw()
        if event == "terminate" or (event == "key" and key == keys.q) then return end
        if event == "term_resize" then break end
      end
    else
      if not launchGame then
        drawTitle()
        local startChoice = waitForStart()
        if startChoice == false then return end
        if startChoice == "resize" then
          -- Recalculate the playfield and redraw the title on the next loop.
        else
          launchGame = true
        end
      end
      if launchGame then
        launchGame = false
        local result = runGame()
        if result == "quit" then return end
        -- Game-over Enter immediately starts a fresh game, with no second
        -- trip through the title screen.
        if result == "restart" then launchGame = true end
      end
    end
  end
end, function(e)
  return tostring(e) .. "\n" .. (debug and debug.traceback and debug.traceback() or "")
end)

stopSpeaker()
term.setBackgroundColor(oldBg)
term.setTextColor(oldText)
term.setCursorBlink(false)
term.clear()
term.setCursorPos(1, 1)
if not ok then printError("Frogger error: " .. tostring(err)) end
