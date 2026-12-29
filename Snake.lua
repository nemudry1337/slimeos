-- Standalone Snake for SlimeOS / CC:Tweaked
-- Copy this file onto a separate floppy disk and run it in SlimeOS or the shell.

local W, H = term.getSize()
local winW = math.min(W - 2, 36)
local winH = math.min(H - 2, 17)
local winX = math.max(2, math.floor((W - winW) / 2) + 1)
local winY = math.max(2, math.floor((H - winH) / 2) + 1)

local boardW = math.max(10, winW - 4)
local boardH = math.max(6, winH - 6)
local boardX = winX + 2
local boardY = winY + 3

local snake, dir, nextDir, food, score, over, won, paused
local timerId

local function fillRect(x, y, w, h, bg, fg, ch)
  term.setBackgroundColor(bg)
  if fg then term.setTextColor(fg) end
  local line = string.rep(ch or " ", w)
  for r = 0, h - 1 do
    term.setCursorPos(x, y + r)
    term.write(line)
  end
end

local function placeFood()
  local free = {}
  for y = 1, boardH do
    for x = 1, boardW do
      local hit = false
      for _, s in ipairs(snake) do
        if s.x == x and s.y == y then hit = true; break end
      end
      if not hit then free[#free + 1] = { x = x, y = y } end
    end
  end
  if #free == 0 then
    food, over, won = nil, true, true
    return
  end
  food = free[math.random(#free)]
end

local function resetGame()
  local cx = math.floor((boardW + 1) / 2)
  local cy = math.floor((boardH + 1) / 2)
  snake = { { x = cx + 1, y = cy }, { x = cx, y = cy }, { x = cx - 1, y = cy } }
  dir = { x = 1, y = 0 }
  nextDir = { x = 1, y = 0 }
  score = 0
  over, won, paused = false, false, false
  placeFood()
  if timerId then pcall(os.cancelTimer, timerId) end
  timerId = os.startTimer(0.25)
end

local function togglePause()
  if over then return end
  paused = not paused
  if timerId then pcall(os.cancelTimer, timerId) end
  timerId = not paused and os.startTimer(0.25) or nil
end

local function stepGame()
  if over or paused then return end
  dir = nextDir or dir
  local head = snake[1]
  local nx, ny = head.x + dir.x, head.y + dir.y
  if nx < 1 or nx > boardW or ny < 1 or ny > boardH then
    over = true
    return
  end
  local ate = food and nx == food.x and ny == food.y
  for idx, s in ipairs(snake) do
    if s.x == nx and s.y == ny and (ate or idx < #snake) then
      over = true
      return
    end
  end
  table.insert(snake, 1, { x = nx, y = ny })
  if ate then
    score = score + 1
    placeFood()
  else
    table.remove(snake)
  end
end

local function draw()
  if term.setCursorBlink then term.setCursorBlink(false) end
  -- Platinum desktop background
  fillRect(1, 1, W, H, colors.lightGray, colors.gray, " ")
  -- Drop shadow
  fillRect(winX + 1, winY + 1, winW, winH, colors.gray)
  -- Window body
  fillRect(winX, winY, winW, winH, colors.white)
  -- Mac OS 9.0 blue title bar
  fillRect(winX, winY, winW, 1, colors.blue, colors.lightBlue, "=")
  local title = " Snake "
  term.setCursorPos(winX + math.floor((winW - #title) / 2), winY)
  term.setTextColor(colors.white)
  term.setBackgroundColor(colors.blue)
  term.write(title)

  -- Score & controls row
  term.setCursorPos(winX + 2, winY + 1)
  term.setBackgroundColor(colors.white)
  term.setTextColor(colors.blue)
  term.write("Score: " .. tostring(score))
  local rightBtns = "[P] Pause  [R] Reset"
  if winW >= #rightBtns + 14 then
    term.setCursorPos(winX + winW - #rightBtns - 1, winY + 1)
    term.setTextColor(colors.gray)
    term.write(rightBtns)
  end

  -- Board
  fillRect(boardX, boardY, boardW, boardH, colors.black)
  if food then
    term.setCursorPos(boardX + food.x - 1, boardY + food.y - 1)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.red)
    term.write("*")
  end
  for idx, s in ipairs(snake) do
    term.setCursorPos(boardX + s.x - 1, boardY + s.y - 1)
    term.setBackgroundColor(colors.black)
    term.setTextColor(idx == 1 and colors.lime or colors.green)
    term.write(idx == 1 and "O" or "o")
  end

  if over or paused then
    local msg = won and "YOU WIN! Press R" or (over and "GAME OVER - Press R" or "PAUSED - Space")
    term.setCursorPos(boardX + math.max(0, math.floor((boardW - #msg) / 2)), boardY + math.floor(boardH / 2))
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.yellow)
    term.write(msg:sub(1, boardW))
  end

  -- Footer
  local footY = winY + winH - 1
  fillRect(winX, footY, winW, 1, colors.lightGray, colors.black, " ")
  local hint = "WASD/Arrows: Move | Q/Esc: Exit"
  term.setCursorPos(winX + 1, footY)
  term.write(hint:sub(1, winW - 2))
end

resetGame()
draw()

while true do
  local ev = { os.pullEvent() }
  if ev[1] == "timer" and ev[2] == timerId then
    stepGame()
    if not over and not paused then
      timerId = os.startTimer(math.max(0.14, 0.25 - math.min(score, 30) * 0.004))
    else
      timerId = nil
    end
    draw()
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
    elseif not over then
      local dx, dy
      if k == keys.up or k == keys.w then dx, dy = 0, -1
      elseif k == keys.down or k == keys.s then dx, dy = 0, 1
      elseif k == keys.left or k == keys.a then dx, dy = -1, 0
      elseif k == keys.right or k == keys.d then dx, dy = 1, 0 end
      if dx and not (dx == -dir.x and dy == -dir.y) then
        nextDir = { x = dx, y = dy }
      end
    end
  elseif ev[1] == "term_resize" then
    W, H = term.getSize()
    draw()
  end
end
