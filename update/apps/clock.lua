local screen, wm = ...

local calculate_texel = assert(loadfile(".slimeos/lib/pixelbox.lua"))().calculate_texel

local cachedKey, cachedCells

-- one pixel of the dial; x, y are relative to the centre, 1 = radius
local function pixel(x, y, t, px, py, unit)
 local d = math.sqrt(x*x + y*y)
 local metal = colors.lightGray
 if d > 1 then
  return metal
 end
 if d > 0.86 then
  -- bezel: lit from the top left, with four hour marks
  if math.abs(x) < unit*1.1 or math.abs(y) < unit*1.1 then return colors.black end
  return (x + y < 0.25) and colors.white or colors.gray
 end
 if d > 0.78 then return colors.black end

 local day = t >= 6 and t < 18
 local dusk = (t >= 5 and t < 7) or (t >= 17 and t < 19)
 local ridge = 0.3 + 0.09*math.sin(x*5 + 1)
 if y > ridge then
  if y > ridge + 0.2 then return day and colors.green or colors.black end
  return day and colors.lime or colors.green
 end

 -- sun by day, moon by night, moving along an arc from left to right
 local angle = (day and (t - 6) or (t - 18) % 24) / 12 * math.pi
 local bx, by = -math.cos(angle)*0.5, 0.2 - math.sin(angle)*0.6
 local r = math.sqrt((x - bx)^2 + (y - by)^2)
 if r <= 0.19 then
  if day then return colors.yellow end
  local cut = math.sqrt((x - bx - 0.11)^2 + (y - by + 0.07)^2)
  if cut > 0.16 then return colors.white end
 end

 if dusk then
  if y > 0.04 then return colors.orange end
  return y > -0.3 and colors.pink or colors.purple
 elseif day then
  return y > -0.1 and colors.lightBlue or colors.blue
 end
 if (px*13 + py*7) % 41 == 0 then return colors.white end
 return y > 0.02 and colors.blue or colors.black
end

local function dial(c, ox, oy, cw, ch, t)
 local key = cw .. ":" .. ch .. ":" .. math.floor(t*12)
 if key ~= cachedKey then
  cachedKey, cachedCells = key, {}
  local w, h = cw*2, ch*3
  local radius = math.min(w, h)*0.46
  local cx, cy = (w - 1)/2, (h - 1)/2
  for y = 0, ch - 1 do
   for x = 0, cw - 1 do
    local p = {}
    for i = 0, 5 do
     local px, py = x*2 + i%2, y*3 + math.floor(i/2)
     p[i+1] = pixel((px - cx)/radius, (py - cy)/radius, t, px, py, 1/radius)
    end
    local num, fg, bg = calculate_texel(p[1], p[2], p[3], p[4], p[5], p[6])
    cachedCells[#cachedCells+1] = {x, y, string.char(num), fg, bg}
   end
  end
 end
 for _, p in ipairs(cachedCells) do
  c:text(ox + p[1], oy + p[2], p[3], p[4], p[5])
 end
end

local function openClock()
 if wm.focus("clock") then return end
 local w = math.min(22, math.max(18, screen.w - 2))
 local h = math.min(16, math.max(8, screen.h - 2))
 wm.createWindow({
  kind="clock", title="Clock",
  x=math.max(1, screen.w - w - 1), y=2, w=w, h=h, minW=18, minH=8, resizable=false, noClose=true,
  state={mode12=true},
  onDraw=function(win, c)
   local W, H = c:width(), c:height()
   local t = os.time()
   local hour = math.floor(t) % 24
   local minute = math.floor((t - math.floor(t))*60) % 60
   local text
   if win.state.mode12 then
    local shown = hour % 12
    if shown == 0 then shown = 12 end
    text = string.format(" %d:%02d %s ", shown, minute, hour >= 12 and "PM" or "AM")
   else
    text = string.format(" %02d:%02d ", hour, minute)
   end
   c:fill(1, 1, W, H, " ", colors.black, colors.lightGray)
   -- 2x3 pixels per cell: width = 1.5 * height keeps the dial round
   local ch = math.min(H - 1, math.floor(W/1.5))
   local cw = math.floor(ch*1.5)
   dial(c, math.floor((W - cw)/2) + 1, 1, cw, ch, t)
   c:text(math.floor((W - #text)/2) + 1, H, text, colors.lime, colors.black)
  end,
  -- click switches between 12 and 24 hours
  onClick=function(win, x, y, button)
   if button == 1 then win.state.mode12 = not win.state.mode12 end
  end,
 })
end
return openClock
