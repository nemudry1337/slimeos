-- Tetris for SlimeOS
-- A standalone Macintosh-style game for CC:Tweaked.
-- Open this file from Finder. No System Pack changes are required.

-- @slimeos-icon-begin
-- ###.###.###.
-- ###.###.###.
-- ###.###.###.
-- ............
-- ....###.....
-- ....###.....
-- ....###.....
-- ............
-- ............
-- ............
-- ............
-- ............
-- @slimeos-icon-end

local BOARD_W = 10
local MAX_BOARD_H = 20

local SHAPES = {
  I = { {0,1}, {1,1}, {2,1}, {3,1} },
  O = { {1,0}, {2,0}, {1,1}, {2,1} },
  T = { {1,0}, {0,1}, {1,1}, {2,1} },
  S = { {1,0}, {2,0}, {0,1}, {1,1} },
  Z = { {0,0}, {1,0}, {1,1}, {2,1} },
  J = { {0,0}, {0,1}, {1,1}, {2,1} },
  L = { {2,0}, {0,1}, {1,1}, {2,1} },
}

local PIECE_ORDER = { "I", "O", "T", "S", "Z", "J", "L" }

local W, H = term.getSize()
local BOARD_H, BOARD_X, BOARD_Y, PANEL_X
local SIDE_LAYOUT = false

-- Two-column arcade layout: the statistics cabinet has been removed,
-- leaving a larger, centered board with the score/next/level panel at right.
local function configureLayout()
  SIDE_LAYOUT = W >= 50 and H >= 18
  if SIDE_LAYOUT then
    BOARD_H = math.max(8, math.min(MAX_BOARD_H, H - 7))
    BOARD_Y = 3
    local layoutWidth = 36
    local layoutX = math.max(1, math.floor((W - layoutWidth) / 2) + 1)
    BOARD_X = layoutX
    PANEL_X = layoutX + 24
  else
    BOARD_H = math.max(8, math.min(MAX_BOARD_H, H - 5))
    BOARD_X, BOARD_Y = 2, 2
    PANEL_X = BOARD_X + BOARD_W * 2 + 5
  end
end
configureLayout()

-- A tiny character-cell framebuffer. Only changed runs are sent to the
-- terminal, avoiding the clear/redraw flash on every gravity tick.
local frame = {}
local previousFrame = {}

-- Strict monochrome palette: black cabinet, white frames and white blocks.
local FG = colors.white
local BG = colors.black
local DIM = colors.gray
local INVERT_FG = colors.black
local INVERT_BG = colors.white

local score = 0
local best = 0
local lines = 0
local level = 1
local board
local active
local nextPieces
local heldPiece
local holdUsed = false
local paused = false
local gameOver = false
local quit = false
local timerId = nil

local function safeCancelTimer(id)
  if id then pcall(os.cancelTimer, id) end
end

-- Tetris Main Theme, extracted directly from the supplied NBS v5 file.
-- NBS timing is preserved: 9.86 ticks/second, 384 ticks per loop.
-- Only the lead melody is played (NBS layer 3); bass, chords and percussion are skipped.
local MUSIC_TPS = 9.86
local MUSIC_LOOP_TICKS = 384
local MUSIC_DATA = "\001\003\001\019\002\050\003\055\002\002\000\051\001\031\002\003\001\019\002\047\003\050\002\004\000\051\001\031\002\048\003\051\002\003\001\019\002\050\003\053\002\003\000\051\001\031\002\055\001\002\000\051\002\053\001\003\001\019\002\048\003\051\002\004\000\051\001\031\002\047\003\050\002\003\001\024\002\043\003\048\002\002\000\051\001\036\002\003\001\024\002\043\003\048\002\004\000\051\001\036\002\048\003\051\002\003\001\024\002\051\003\055\002\002\000\051\001\036\002\004\000\051\001\024\002\050\003\053\002\004\000\051\001\036\002\048\003\051\002\003\001\023\002\047\003\050\002\003\000\051\001\035\002\043\002\003\001\023\002\047\003\050\002\004\000\051\001\035\002\048\003\051\002\003\001\019\002\050\003\053\002\002\000\051\001\031\001\001\000\051\001\003\001\019\002\051\003\055\002\002\000\051\001\031\002\003\001\024\002\048\003\051\002\002\000\051\001\036\002\003\001\024\002\043\003\048\002\002\000\051\001\036\002\003\001\024\002\043\003\048\002\002\000\051\001\036\002\002\000\051\001\026\002\002\000\051\001\027\002\001\001\029\002\004\000\051\001\017\002\044\003\053\004\004\000\051\001\017\002\048\003\056\002\002\002\051\003\060\002\004\000\051\001\017\002\051\003\060\001\002\000\051\002\051\001\003\001\024\002\050\003\058\002\004\000\051\001\020\002\048\003\056\002\003\001\015\002\046\003\055\002\002\000\051\001\027\004\004\000\051\001\027\002\043\003\051\002\003\001\015\002\046\003\055\002\004\000\051\001\022\002\048\003\055\001\001\002\046\001\003\000\051\002\044\003\053\002\003\000\051\002\043\003\051\002\003\001\026\002\047\003\050\002\003\000\051\001\038\002\043\002\002\002\047\003\050\002\004\000\051\001\038\002\048\003\051\002\002\002\050\003\053\002\003\000\051\001\031\002\047\001\001\000\051\001\002\002\051\003\055\002\003\000\051\001\035\002\047\002\003\001\024\002\048\003\051\001\001\002\051\001\003\000\051\001\031\002\043\002\003\001\024\002\043\003\048\002\002\000\051\001\031\002\003\001\024\002\043\003\048\002\001\000\051\002\001\000\051\002\001\000\051\002\003\001\019\002\050\003\055\002\002\000\051\001\031\002\003\001\019\002\047\003\050\002\004\000\051\001\031\002\048\003\051\002\003\001\019\002\050\003\053\002\003\000\051\001\031\002\055\001\002\000\051\002\053\001\003\001\019\002\048\003\051\002\004\000\051\001\031\002\047\003\050\002\003\001\024\002\043\003\048\002\002\000\051\001\036\002\003\001\024\002\043\003\048\002\004\000\051\001\036\002\048\003\051\002\003\001\024\002\051\003\055\002\002\000\051\001\036\002\004\000\051\001\024\002\050\003\053\002\004\000\051\001\036\002\048\003\051\002\003\001\023\002\047\003\050\002\003\000\051\001\035\002\043\002\003\001\023\002\047\003\050\002\004\000\051\001\035\002\048\003\051\002\003\001\019\002\050\003\053\002\002\000\051\001\031\001\001\000\051\001\003\001\019\002\051\003\055\002\002\000\051\001\031\002\003\001\024\002\048\003\051\002\002\000\051\001\036\002\003\001\024\002\043\003\048\002\002\000\051\001\036\002\003\001\024\002\043\003\048\002\002\000\051\001\036\002\002\000\051\001\026\002\002\000\051\001\027\002\001\001\029\002\004\000\051\001\017\002\044\003\053\004\004\000\051\001\017\002\048\003\056\002\002\002\051\003\060\002\004\000\051\001\017\002\051\003\060\001\002\000\051\002\051\001\003\001\024\002\050\003\058\002\004\000\051\001\020\002\048\003\056\002\003\001\015\002\046\003\055\002\002\000\051\001\027\004\004\000\051\001\027\002\043\003\051\002\003\001\015\002\046\003\055\002\004\000\051\001\022\002\048\003\055\001\001\002\046\001\003\000\051\002\044\003\053\002\003\000\051\002\043\003\051\002\003\001\026\002\047\003\050\002\003\000\051\001\038\002\043\002\002\002\047\003\050\002\004\000\051\001\038\002\048\003\051\002\002\002\050\003\053\002\003\000\051\001\031\002\047\001\001\000\051\001\002\002\051\003\055\002\003\000\051\001\035\002\047\002\003\001\024\002\048\003\051\001\001\002\051\001\003\000\051\001\031\002\043\002\003\001\024\002\043\003\048\002\002\000\051\001\031\002\003\001\024\002\043\003\048\002\001\000\051\002\001\000\051\002\001\000\051\002\003\001\036\002\039\003\051\002\002\000\051\001\043\002\001\001\036\002\002\000\051\001\043\002\003\001\036\002\036\003\048\002\002\000\051\001\043\001\001\000\051\001\001\001\036\002\002\000\051\001\043\002\003\001\035\002\038\003\050\002\002\000\051\001\043\002\001\001\035\002\002\000\051\001\043\002\003\001\035\002\035\003\047\002\002\000\051\001\043\002\002\000\051\001\035\002\002\000\051\001\043\002\003\001\036\002\036\003\048\002\002\000\051\001\043\002\001\001\036\002\002\000\051\001\043\002\003\001\036\002\031\003\043\002\002\000\051\001\043\001\001\000\051\001\001\001\036\002\002\000\051\001\043\002\001\001\035\002\002\000\051\001\043\002\001\001\035\002\002\000\051\001\043\002\002\002\038\003\050\002\001\000\051\002\001\000\051\002\001\000\051\002\003\001\036\002\039\003\051\002\002\000\051\001\043\002\001\001\036\002\002\000\051\001\043\002\003\001\036\002\036\003\048\002\002\000\051\001\043\001\001\000\051\001\001\001\036\002\002\000\051\001\043\002\003\001\035\002\038\003\050\002\002\000\051\001\043\002\001\001\035\002\002\000\051\001\043\002\003\001\035\002\035\003\047\002\002\000\051\001\043\002\002\000\051\001\035\002\002\000\051\001\043\002\003\001\036\002\036\003\048\002\002\000\051\001\043\002\003\001\036\002\039\003\051\002\002\000\051\001\043\002\003\001\036\002\043\003\055\002\002\000\051\001\043\001\001\000\051\001\001\001\036\002\002\000\051\001\043\002\003\001\035\002\041\003\053\002\002\000\051\001\043\002\001\001\035\002\002\000\051\001\043\004\001\000\051\002\001\000\051\002\001\000\051\001\001\000\051"

local MUSIC_EVENTS = {}
do
  local p, tick = 1, -1
  while p <= #MUSIC_DATA do
    local delta = string.byte(MUSIC_DATA, p)
    local count = string.byte(MUSIC_DATA, p + 1)
    if not delta or not count then break end
    p = p + 2
    tick = tick + delta

    local group = { tick = tick, notes = {} }
    for i = 1, count do
      local layer = string.byte(MUSIC_DATA, p)
      local key = string.byte(MUSIC_DATA, p + 1)
      if not layer or not key then break end
      -- Layer 3 is the lead melody. Ignore accompaniment and percussion
      -- so the Speaker receives only one note at a time.
      if layer == 3 then
        group.notes[#group.notes + 1] = { layer, key }
      end
      p = p + 2
    end
    if #group.notes > 0 then
      MUSIC_EVENTS[#MUSIC_EVENTS + 1] = group
    end
  end
end

-- The lead melody is a single Bit voice. No chords, bass or percussion.
local MELODY_LAYER = 3
local MELODY_VOLUME = 0.85

local musicEnabled = true
local musicIndex = 1
local musicTimerId = nil
local musicBaseTime = nil
local musicPauseAt = nil
local speaker = nil

local function findGameSpeaker()
  if not peripheral or type(peripheral.find) ~= "function" then return nil end
  local ok, found = pcall(peripheral.find, "speaker")
  if ok then return found end
  return nil
end

local function stopMusicTimer()
  safeCancelTimer(musicTimerId)
  musicTimerId = nil
end

local function stopMusic()
  stopMusicTimer()
  if speaker and type(speaker.stop) == "function" then
    pcall(speaker.stop)
  end
  musicBaseTime = nil
  musicPauseAt = nil
  musicIndex = 1
end

local function playMusicGroup(group)
  if not speaker or #group.notes == 0 then return end
  -- Exactly one melody note is sent for each event.
  local note = group.notes[1]
  local pitch = math.max(0, math.min(24, note[2] - 33))
  local ok = pcall(speaker.playNote, "bit", MELODY_VOLUME, pitch)
  if not ok then
    speaker = nil
    stopMusicTimer()
  end
end

local function scheduleMusicEvent()
  if not musicEnabled or not speaker or paused or quit or not musicBaseTime then return end

  if musicIndex > #MUSIC_EVENTS then
    musicBaseTime = musicBaseTime + MUSIC_LOOP_TICKS / MUSIC_TPS
    musicIndex = 1
  end

  local group = MUSIC_EVENTS[musicIndex]
  local targetTime = musicBaseTime + group.tick / MUSIC_TPS
  local now = os.clock()
  local delay = targetTime - now

  if delay > 0 then
    stopMusicTimer()
    musicTimerId = os.startTimer(math.max(0.01, delay))
    return
  end

  -- Drop a note if the computer was delayed by more than half a tick.
  -- This prevents a backlog from becoming a rapid burst of notes.
  if delay >= -(0.5 / MUSIC_TPS) then
    playMusicGroup(group)
  end
  musicIndex = musicIndex + 1

  -- Always yield to the event loop; never recursively process a music backlog.
  stopMusicTimer()
  musicTimerId = os.startTimer(0.01)
end

local function startMusic(restart)
  if not musicEnabled or not speaker or paused or quit then return end
  stopMusicTimer()
  if restart or not musicBaseTime then
    if restart and speaker and type(speaker.stop) == "function" then
      pcall(speaker.stop)
    end
    musicIndex = 1
    musicBaseTime = os.clock()
  end
  musicPauseAt = nil
  scheduleMusicEvent()
end

local function pauseMusic()
  if musicBaseTime and not musicPauseAt then musicPauseAt = os.clock() end
  stopMusicTimer()
  if speaker and type(speaker.stop) == "function" then
    pcall(speaker.stop)
  end
end

local function resumeMusic()
  if not musicEnabled or not speaker or quit then return end
  if musicPauseAt and musicBaseTime then
    musicBaseTime = musicBaseTime + (os.clock() - musicPauseAt)
    musicPauseAt = nil
  elseif not musicBaseTime then
    musicIndex = 1
    musicBaseTime = os.clock()
  end
  scheduleMusicEvent()
end

local function toggleMusic()
  musicEnabled = not musicEnabled
  if musicEnabled then
    speaker = findGameSpeaker()
    startMusic(true)
  else
    stopMusic()
  end
end

local function beginFrame()
  frame = {}
  local blank = " " .. colors.toBlit(FG) .. colors.toBlit(BG)
  for y = 1, H do
    local row = {}
    for x = 1, W do row[x] = blank end
    frame[y] = row
  end
end

local function writeAt(x, y, value, fg, bg)
  if y < 1 or y > H or x > W then return end
  value = tostring(value or "")
  if x < 1 then
    value = value:sub(2 - x)
    x = 1
  end
  local available = W - x + 1
  if available <= 0 then return end
  if #value > available then value = value:sub(1, available) end
  if #value == 0 then return end

  local row = frame[y]
  if not row then return end
  local fgCode = colors.toBlit(fg or FG)
  local bgCode = colors.toBlit(bg or BG)
  for i = 1, #value do
    row[x + i - 1] = value:sub(i, i) .. fgCode .. bgCode
  end
end

local function renderFrame()
  if term.setCursorBlink then term.setCursorBlink(false) end

  for y = 1, H do
    local row = frame[y]
    local old = previousFrame[y]
    local x = 1

    while x <= W do
      if old and row[x] == old[x] then
        x = x + 1
      else
        local first = x
        local chars, foreground, background = {}, {}, {}

        while x <= W and (not old or row[x] ~= old[x]) do
          local cell = row[x]
          chars[#chars + 1] = cell:sub(1, 1)
          foreground[#foreground + 1] = cell:sub(2, 2)
          background[#background + 1] = cell:sub(3, 3)
          x = x + 1
        end

        term.setCursorPos(first, y)
        term.blit(table.concat(chars), table.concat(foreground), table.concat(background))
      end
    end

    previousFrame[y] = row
  end
end

local function emptyRow()
  local row = {}
  for x = 1, BOARD_W do row[x] = false end
  return row
end

local function makeBoard()
  local result = {}
  for y = 1, BOARD_H do result[y] = emptyRow() end
  return result
end

local function cellsFor(kind, rotation)
  local source = SHAPES[kind]
  local result = {}
  -- Most tetrominoes use a 3x3 rotation box. The I piece needs 4x4.
  -- Using a 4x4 box for every shape made T/J/L/S/Z drift sideways on rotate.
  local edge = kind == "I" and 3 or 2
  for i = 1, #source do
    local x, y = source[i][1], source[i][2]
    for _ = 1, rotation % 4 do
      x, y = edge - y, x
    end
    result[i] = { x, y }
  end
  return result
end

local function canPlace(kind, px, py, rotation)
  local cells = cellsFor(kind, rotation)
  for i = 1, #cells do
    local x = px + cells[i][1]
    local y = py + cells[i][2]
    if x < 1 or x > BOARD_W or y > BOARD_H then return false end
    if y >= 1 and board[y][x] then return false end
  end
  return true
end

local function refillBag()
  local bag = {}
  for i = 1, #PIECE_ORDER do bag[i] = PIECE_ORDER[i] end
  for i = #bag, 2, -1 do
    local j = math.random(i)
    bag[i], bag[j] = bag[j], bag[i]
  end
  for i = 1, #bag do nextPieces[#nextPieces + 1] = bag[i] end
end

local function takeNext()
  while #nextPieces < 7 do refillBag() end
  return table.remove(nextPieces, 1)
end

local function gravityDelay()
  return math.max(0.10, 0.72 - (level - 1) * 0.055)
end

local function startTimer()
  safeCancelTimer(timerId)
  timerId = nil
  if not paused and not gameOver and not quit then
    timerId = os.startTimer(gravityDelay())
  end
end

local function loadBest()
  if not fs or not shell then return 0 end
  local ok, path = pcall(function()
    local running = shell.getRunningProgram() or "Tetris.lua"
    return fs.combine(fs.getDir(running), ".tetris_highscore")
  end)
  if not ok or not path or not fs.exists(path) or fs.isDir(path) then return 0 end
  local good, value = pcall(function()
    local file = fs.open(path, "r")
    if not file then return 0 end
    local raw = file.readAll()
    file.close()
    return math.max(0, math.floor(tonumber(raw) or 0))
  end)
  return good and value or 0
end

local function saveBest()
  if not fs or not shell then return end
  pcall(function()
    local running = shell.getRunningProgram() or "Tetris.lua"
    local path = fs.combine(fs.getDir(running), ".tetris_highscore")
    local file = fs.open(path, "w")
    if file then
      file.write(tostring(best))
      file.close()
    end
  end)
end

local function updateBest()
  if score > best then
    best = score
    saveBest()
  end
end

local function spawnPiece(kind)
  active = { kind = kind or takeNext(), x = 4, y = 0, rotation = 0 }
  holdUsed = false
  if not canPlace(active.kind, active.x, active.y, active.rotation) then
    gameOver = true
    safeCancelTimer(timerId)
    timerId = nil
  end
end

local function resetGame()
  safeCancelTimer(timerId)
  timerId = nil
  score, lines, level = 0, 0, 1
  board = makeBoard()
  nextPieces = {}
  heldPiece = nil
  holdUsed = false
  paused = false
  gameOver = false
  spawnPiece()
  startTimer()
end

local function clearCompletedLines()
  local kept = {}
  local cleared = 0

  for y = BOARD_H, 1, -1 do
    local full = true
    for x = 1, BOARD_W do
      if not board[y][x] then
        full = false
        break
      end
    end
    if full then
      cleared = cleared + 1
    else
      table.insert(kept, 1, board[y])
    end
  end

  for _ = 1, cleared do table.insert(kept, 1, emptyRow()) end
  board = kept

  if cleared > 0 then
    local points = ({ [1] = 100, [2] = 300, [3] = 500, [4] = 800 })[cleared] or 0
    score = score + points * level
    lines = lines + cleared
    level = math.floor(lines / 10) + 1
    updateBest()
  end
end

local function lockPiece()
  local cells = cellsFor(active.kind, active.rotation)
  for i = 1, #cells do
    local x = active.x + cells[i][1]
    local y = active.y + cells[i][2]
    if y < 1 then
      gameOver = true
      active = nil
      safeCancelTimer(timerId)
      timerId = nil
      return
    end
    board[y][x] = true
  end

  clearCompletedLines()
  spawnPiece()
end

local function moveDown(manual)
  if not active then return false end
  if canPlace(active.kind, active.x, active.y + 1, active.rotation) then
    active.y = active.y + 1
    if manual then
      score = score + 1
      updateBest()
    end
    return true
  end
  lockPiece()
  return false
end

local function hardDrop()
  if not active then return end
  local distance = 0
  while canPlace(active.kind, active.x, active.y + 1, active.rotation) do
    active.y = active.y + 1
    distance = distance + 1
  end
  score = score + distance * 2
  updateBest()
  lockPiece()
end

local function moveSideways(dx)
  if active and canPlace(active.kind, active.x + dx, active.y, active.rotation) then
    active.x = active.x + dx
  end
end

local function rotatePiece(direction)
  if not active or active.kind == "O" then return end
  local rotated = (active.rotation + direction) % 4
  local kicks = { 0, -1, 1, -2, 2 }
  for i = 1, #kicks do
    local nx = active.x + kicks[i]
    if canPlace(active.kind, nx, active.y, rotated) then
      active.x = nx
      active.rotation = rotated
      return
    end
  end
  if canPlace(active.kind, active.x, active.y - 1, rotated) then
    active.y = active.y - 1
    active.rotation = rotated
  end
end

local function holdCurrent()
  if not active or holdUsed then return end
  local current = active.kind
  if heldPiece then
    local swap = heldPiece
    heldPiece = current
    spawnPiece(swap)
  else
    heldPiece = current
    spawnPiece()
  end
  holdUsed = true
end

local function ghostY()
  if not active then return nil end
  local y = active.y
  while canPlace(active.kind, active.x, y + 1, active.rotation) do
    y = y + 1
  end
  return y
end

local function drawBlock(x, y, solid, ghost)
  local px = BOARD_X + 1 + (x - 1) * 2
  local py = BOARD_Y + y
  if solid then
    writeAt(px, py, "  ", INVERT_FG, INVERT_BG)
  elseif ghost then
    writeAt(px, py, "..", DIM, BG)
  else
    writeAt(px, py, "  ", FG, BG)
  end
end

local function drawMiniPiece(kind, x, y)
  if not kind then
    writeAt(x, y + 1, "(empty)", DIM, BG)
    return
  end
  local cells = cellsFor(kind, 0)
  for i = 1, #cells do
    local cx, cy = cells[i][1], cells[i][2]
    writeAt(x + cx * 2, y + cy, "  ", INVERT_FG, INVERT_BG)
  end
end

-- Small reusable cabinet/panel drawing helpers. All decoration is made from
-- terminal cells; no external image, blit texture or additional file is needed.
local function fitText(value, width)
  value = tostring(value or "")
  if #value > width then return value:sub(1, width) end
  return value
end

local function centeredFill(value, width, fill)
  value = fitText(value, width)
  local remain = width - #value
  local left = math.floor(remain / 2)
  return string.rep(fill, left) .. value .. string.rep(fill, remain - left)
end

local function drawPanelBox(x, y, width, height, title)
  if width < 3 or height < 2 then return end
  writeAt(x, y, "+" .. centeredFill(title or "", width - 2, "-") .. "+", FG, BG)
  for row = y + 1, y + height - 2 do
    writeAt(x, row, "|", FG, BG)
    writeAt(x + width - 1, row, "|", FG, BG)
  end
  writeAt(x, y + height - 1, "+" .. string.rep("-", width - 2) .. "+", FG, BG)
end

local function drawOuterFrame()
  if not SIDE_LAYOUT or W < 4 or H < 4 then return end
  writeAt(1, 1, "+" .. string.rep("=", W - 2) .. "+", FG, BG)
  for y = 2, H - 1 do
    writeAt(1, y, "|", FG, BG)
    writeAt(W, y, "|", FG, BG)
  end
  writeAt(1, H, "+" .. string.rep("=", W - 2) .. "+", FG, BG)
end

local function drawRightPanel()
  local x = PANEL_X
  local totalHeight = BOARD_H + 2
  local scoreHeight = math.max(6, math.floor(totalHeight * 0.36))
  local nextHeight = math.max(4, math.floor(totalHeight * 0.32))
  local levelHeight = totalHeight - scoreHeight - nextHeight

  local scoreY = BOARD_Y
  drawPanelBox(x, scoreY, 12, scoreHeight, "SCOREBOARD")
  writeAt(x + 1, scoreY + 1, "TOP", DIM, BG)
  writeAt(x + 1, scoreY + 2, fitText(best, 10), FG, BG)
  writeAt(x + 1, scoreY + 3, "SCORE", DIM, BG)
  writeAt(x + 1, scoreY + 4, fitText(score, 10), FG, BG)
  if scoreHeight >= 7 then
    writeAt(x + 1, scoreY + 5, "LINES " .. tostring(lines), DIM, BG)
  end

  local nextY = scoreY + scoreHeight
  drawPanelBox(x, nextY, 12, nextHeight, "NEXT")
  drawMiniPiece(nextPieces[1], x + 2, nextY + 1)

  local levelY = nextY + nextHeight
  drawPanelBox(x, levelY, 12, levelHeight, "LEVEL")
  if levelHeight >= 3 then
    writeAt(x + 2, levelY + 1, string.format("%02d", level), FG, BG)
  end
  if levelHeight >= 4 then
    writeAt(x + 1, levelY + 2, musicEnabled and "MUSIC ON" or "MUSIC OFF", DIM, BG)
  end
end

local function drawCompactPanel()
  local x = PANEL_X
  writeAt(x, 2, "TETRIS", FG, BG)

  if H < 30 then
    writeAt(x, 4, "NEXT", DIM, BG)
    drawMiniPiece(nextPieces[1], x, 5)
    writeAt(x, 10, "SCORE: " .. tostring(score), FG, BG)
    writeAt(x, 11, "BEST:  " .. tostring(best), FG, BG)
    writeAt(x, 12, "LINES: " .. tostring(lines), FG, BG)
    writeAt(x, 13, "LEVEL: " .. tostring(level), FG, BG)
    writeAt(x, 14, "HOLD:  " .. tostring(heldPiece or "-"), DIM, BG)
    writeAt(x, 15, musicEnabled and "MUSIC: ON" or "MUSIC: OFF", DIM, BG)
  else
    writeAt(x, 5, "SCORE", DIM, BG)
    writeAt(x, 6, tostring(score), FG, BG)
    writeAt(x, 8, "BEST", DIM, BG)
    writeAt(x, 9, tostring(best), FG, BG)
    writeAt(x, 11, "LINES", DIM, BG)
    writeAt(x, 12, tostring(lines), FG, BG)
    writeAt(x, 14, "LEVEL", DIM, BG)
    writeAt(x, 15, tostring(level), FG, BG)
    writeAt(x, 17, "NEXT", DIM, BG)
    drawMiniPiece(nextPieces[1], x, 18)
    writeAt(x, 23, "HOLD", DIM, BG)
    drawMiniPiece(heldPiece, x, 24)
    writeAt(x, 27, musicEnabled and "MUSIC: ON" or "MUSIC: OFF", DIM, BG)
  end
end

local function drawPanel()
  if SIDE_LAYOUT then
    drawRightPanel()
  else
    drawCompactPanel()
  end
end

local function drawBoard()
  local innerWidth = BOARD_W * 2
  local boardTitle = fitText("LINES-" .. string.format("%03d", lines), innerWidth)
  local remaining = innerWidth - #boardTitle
  local border = "+" .. string.rep("-", math.floor(remaining / 2)) .. boardTitle ..
    string.rep("-", remaining - math.floor(remaining / 2)) .. "+"
  writeAt(BOARD_X, BOARD_Y, border, FG, BG)
  for y = 1, BOARD_H do
    writeAt(BOARD_X, BOARD_Y + y, "|", FG, BG)
    writeAt(BOARD_X + BOARD_W * 2 + 1, BOARD_Y + y, "|", FG, BG)
    for x = 1, BOARD_W do
      drawBlock(x, y, board[y][x], false)
    end
  end
  writeAt(BOARD_X, BOARD_Y + BOARD_H + 1, border, FG, BG)

  if active and not gameOver then
    local gy = ghostY()
    local cells = cellsFor(active.kind, active.rotation)
    for i = 1, #cells do
      local x = active.x + cells[i][1]
      local y = gy + cells[i][2]
      if y >= 1 and y <= BOARD_H and not board[y][x] then
        drawBlock(x, y, false, true)
      end
    end
    for i = 1, #cells do
      local x = active.x + cells[i][1]
      local y = active.y + cells[i][2]
      if y >= 1 and y <= BOARD_H then drawBlock(x, y, true, false) end
    end
  end
end

local function drawStatus()
  if SIDE_LAYOUT then
    writeAt(3, H - 2, "ARROWS MOVE   UP/Z ROTATE   DOWN SOFT   R RESET", DIM, BG)
    writeAt(3, H - 1, "SPACE DROP   C HOLD   P PAUSE   M MUSIC   Q EXIT", DIM, BG)
  else
    local footerY = H - 1
    writeAt(2, footerY, "Arrows move  Up/Z rotate  X reverse  Down soft", FG, BG)
    writeAt(2, H, "Space drop  C hold  M music  P pause  R reset  Q quit", DIM, BG)
  end

  if paused then
    writeAt(BOARD_X + 3, BOARD_Y + math.floor(BOARD_H / 2), "   PAUSED   ", INVERT_FG, INVERT_BG)
  elseif gameOver then
    writeAt(BOARD_X + 2, BOARD_Y + math.floor(BOARD_H / 2), "  GAME OVER  ", INVERT_FG, INVERT_BG)
    writeAt(BOARD_X + 2, BOARD_Y + math.floor(BOARD_H / 2) + 1, " Press R to retry ", FG, BG)
  end
end

local function draw()
  beginFrame()
  if SIDE_LAYOUT then
    drawOuterFrame()
    local title = "T E T R I S"
    writeAt(math.max(2, math.floor((W - #title) / 2) + 1), 2, title, FG, BG)
  else
    writeAt(2, 1, "TETRIS", FG, BG)
  end
  drawBoard()
  drawPanel()
  drawStatus()
  renderFrame()
end

local function keyIs(code, name)
  return keys and keys[name] ~= nil and code == keys[name]
end

local function handleKey(code)
  if keyIs(code, "q") or keyIs(code, "escape") then
    quit = true
    return
  end

  if keyIs(code, "r") then
    resetGame()
    if musicEnabled then
      startMusic(true)
    end
    return
  end

  if keyIs(code, "p") then
    if not gameOver then
      paused = not paused
      startTimer()
      if paused then
        pauseMusic()
      elseif musicEnabled then
        resumeMusic()
      end
    end
    return
  end

  if keyIs(code, "m") then
    toggleMusic()
    return
  end

  if paused or gameOver or not active then return end

  if keyIs(code, "left") or keyIs(code, "a") then
    moveSideways(-1)
  elseif keyIs(code, "right") or keyIs(code, "d") then
    moveSideways(1)
  elseif keyIs(code, "down") or keyIs(code, "s") then
    moveDown(true)
  elseif keyIs(code, "up") or keyIs(code, "z") then
    rotatePiece(1)
  elseif keyIs(code, "x") then
    rotatePiece(-1)
  elseif keyIs(code, "space") then
    hardDrop()
  elseif keyIs(code, "c") then
    holdCurrent()
  end
end

-- Seed the random generator without relying on optional APIs.
local seed = math.floor(os.clock() * 1000)
if os.getComputerID then seed = seed + os.getComputerID() * 7919 end
math.randomseed(seed)

best = loadBest()
resetGame()
speaker = findGameSpeaker()
if not speaker then musicEnabled = false end
if musicEnabled then startMusic(true) end
draw()

while not quit do
  local event, a = os.pullEventRaw()

  if event == "terminate" then
    quit = true
  elseif event == "key" then
    handleKey(a)
    if not quit then draw() end
  elseif event == "timer" and a == timerId then
    timerId = nil
    if not paused and not gameOver then
      moveDown(false)
      startTimer()
      draw()
    end
  elseif event == "timer" and a == musicTimerId then
    musicTimerId = nil
    scheduleMusicEvent()
  elseif event == "peripheral" then
    local hadSpeaker = speaker ~= nil
    speaker = findGameSpeaker()
    if speaker and not hadSpeaker and musicEnabled and not paused then
      startMusic(true)
    end
  elseif event == "peripheral_detach" then
    speaker = findGameSpeaker()
    if not speaker then
      stopMusicTimer()
      musicBaseTime = nil
      musicPauseAt = nil
      musicIndex = 1
    end
  elseif event == "term_resize" then
    W, H = term.getSize()
    previousFrame = {}
    configureLayout()
    -- Keep the stack anchored to the bottom when the terminal is resized.
    -- If the field grows, empty rows are added at the top; if it shrinks,
    -- only rows above the visible field are removed. Move the active piece
    -- by the same offset so it cannot be left below the new board boundary.
    local oldHeight = #board
    local newHeight = BOARD_H
    local offset = newHeight - oldHeight
    local resized = makeBoard()
    for oldY = 1, oldHeight do
      local newY = oldY + offset
      if newY >= 1 and newY <= newHeight then
        for x = 1, BOARD_W do
          resized[newY][x] = board[oldY][x]
        end
      end
    end
    board = resized
    if active then active.y = active.y + offset end
    draw()
  end
end

safeCancelTimer(timerId)
stopMusic()
beginFrame()
writeAt(2, 2, "TETRIS", FG, BG)
writeAt(2, 4, "Game closed. Returning to SlimeOS...", DIM, BG)
renderFrame()
