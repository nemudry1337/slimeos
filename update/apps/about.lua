local screen, wm, version, sysDir = ...

-- code size of each app, in KB (no entry: the window is part of SlimeOS itself)
local sizes = {finder=13.8, document_editor=11.3, slimepaint=42.2, welcome=42.2, clock=6.4,
 calculator=4.5, notepad=6.5, scrapbook=3.8, clipboard=0.9, music=30.2, slimecloud=9.9,
 devices=6.6, control_panel=8.0, wallpaper_picker=8.0, url_installer=19.2}
local names = {finder="Finder", document_editor="Text Editor", slimepaint="Slime Paint",
 welcome="Welcome", music="Slime Player", picture="Picture Viewer", sticky="Stickies"}

local calculate_texel = assert(loadfile(".slimeos/lib/pixelbox.lua"))().calculate_texel
-- renders a pixel image (2x3 pixels per cell) with Pixelbox
local function picture(cw, ch, pixel)
 local cells = {}
 for y=0,ch-1 do
  for x=0,cw-1 do
   local p = {}
   for i=0,5 do p[i+1] = pixel(x*2+i%2, y*3+math.floor(i/2)) end
   local num, fg, bg = calculate_texel(p[1],p[2],p[3],p[4],p[5],p[6])
   cells[#cells+1] = {x, y, string.char(num), fg, bg}
  end
 end
 return cells
end
local function paint(c, ox, oy, cells)
 for _,p in ipairs(cells) do c:text(ox+p[1], oy+p[2], p[3], p[4], p[5]) end
end

-- slime planet with a ring and a moon
local banner = picture(24, 6, function(x,y)
 local dx, dy = x-23, y-9
 local d = math.sqrt(dx*dx+dy*dy)
 local r = ((dx*0.97+dy*0.24)/19)^2 + ((dy*0.97-dx*0.24)/4.2)^2
 if r>0.72 and r<1.12 and (dy*0.97-dx*0.24>0 or d>8.6) then
  return r<0.9 and colors.yellow or colors.orange
 end
 if d<=8.6 then
  if (x-19)^2+(y-5)^2<=2 then return colors.white end
  if dx+dy>6 then return colors.green end
  if math.sin(x*0.8)+math.cos(y*1.1+x*0.3)>1.1 then return colors.green end
  return colors.lime
 end
 local m = (x-41)^2+(y-4)^2
 if m<=9 then return (m<=1 or x+y>47) and colors.gray or colors.lightGray end
 if (x*7+y*13)%37==0 then return colors.white end
 if (x*11+y*5)%53==0 then return colors.lightBlue end
 return colors.black
end)

local pc = {
 ".KKKKKKKKKKKKKKKK.",
 ".KWWWWWWWWWWWWWWK.",
 ".KWKKKKKKKKKKKKDK.",
 ".KWKBBBBBBBBBBKDK.",
 ".KWKBBLLLLLLBBKDK.",
 ".KWKBBLKLLKLBBKDK.",
 ".KWKBBLLKKLLBBKDK.",
 ".KWKBBBBBBBBBBKDK.",
 ".KWKKKKKKKKKKKKDK.",
 ".KSSSSSSSSSSSSSSK.",
 ".KSGGSSSSKKKKKKSK.",
 ".KKKKKKKKKKKKKKKK.",
 "..KSSSSSSSSSSSSK..",
 "KSWSWSWSWSWSWSWSSK",
 "KKKKKKKKKKKKKKKKKK",
}
local ink = {["."]=colors.white, W=colors.white, K=colors.gray, D=colors.gray,
 S=colors.lightGray, B=colors.blue, L=colors.lime, G=colors.green}
local icon = picture(9, 5, function(x,y) return ink[pc[y+1]:sub(x+1,x+1)] end)

-- progress bar with half-cell precision
local function bar(c, x, y, w, part, dark, light)
 local n = math.floor(w*2*math.max(0, math.min(1, part))+0.5)
 paint(c, x, y, picture(w, 1, function(px,py)
  if py==2 then return colors.white end
  if px<n then return py==0 and light or dark end
  return colors.lightGray
 end))
end

local function bytes(method)
 if not fs[method] then return nil end
 local ok, n = pcall(fs[method], "/")
 if ok and type(n)=="number" then return n end
end

local function speakers()
 local n = 0
 for _,name in ipairs(peripheral.getNames()) do
  if peripheral.getType(name)=="speaker" then n = n+1 end
 end
 return n
end

local function folderKB(path)
 local total = 0
 if fs.isDir(path) then
  for _,name in ipairs(fs.list(path)) do
   local item = fs.combine(path, name)
   if not fs.isDir(item) then total = total + fs.getSize(item) end
  end
 end
 return total/1024
end

-- size of an app's code in KB: the downloaded copy when there is one
local cacheId = {url_installer="installer", welcome="slimepaint"}
local function codeKB(kind)
 local text = (_G.SLIMEOS_CACHE or {})[cacheId[kind] or kind]
 if text then return #text/1024 end
 return sizes[kind]
end

-- real Lua memory where the emulator reports it, else the size of loaded code
local function memory(systemKB)
 local ok, kb = pcall(function() return collectgarbage("count") end)
 if ok and type(kb)=="number" then return ("%d KB"):format(math.floor(kb)) end
 local total = systemKB
 for _,text in pairs(_G.SLIMEOS_CACHE or {}) do total = total + #text/1024 end
 return ("~%d KB"):format(math.floor(total))
end

local function openAbout()
 if wm.focus("about") then return end
 local w, h = math.min(46, screen.w), math.min(17, screen.h-1)
 local systemKB = folderKB(sysDir)
 wm.createWindow({
  kind="about", title="About This Computer",
  x=math.floor((screen.w-w)/2)+1, y=2, w=w, h=h, minW=w, minH=h, resizable=false,
  state={scroll=0},
  onScroll=function(win,dir) win.state.scroll = win.state.scroll+dir end,
  onKey=function(win,key)
   if key==keys.up then win.state.scroll=win.state.scroll-1; return true end
   if key==keys.down then win.state.scroll=win.state.scroll+1; return true end
   return false
  end,
  onClick=function(win,x,y,button)
   if button~=1 or x<win.w-3 then return end
   if y==11 then win.state.scroll=win.state.scroll-1
   elseif y==win.h-2 then win.state.scroll=win.state.scroll+1 end
  end,
  onDraw=function(win,c)
   local W, H = c:width(), c:height()
   local function say(x,y,s,fg,bg) c:text(x,y,s,fg or colors.black,bg or colors.white) end
   c:fill(1,1,W,H," ",colors.black,colors.white)

   paint(c, 2, 1, banner)
   paint(c, 27, 1, icon)
   say(37, 1, "SlimeOS")
   say(37, 2, version:match("[%d%.]+") or "", colors.blue)
   say(37, 4, "(c)2026", colors.gray)
   say(37, 5, "Nemudry", colors.gray)
   for i=0,15 do c:fill(27+i,6,1,1,"\143",2^i,colors.white) end
   say(2, 6, " SlimeOS computer ", colors.white, colors.gray)

   local total, free = bytes("getCapacity"), bytes("getFreeSpace")
   local used = total and free and math.floor((total-free)/1024)
   say(2, 7, "Disk: "..(used and used.."/"..math.floor(total/1024).." KB" or "?"))
   if used and total>0 then bar(c, 2, 8, 22, (total-free)/total, colors.blue, colors.lightBlue) end
   say(2, 9, "Memory: "..memory(systemKB))
   local up = math.floor(os.clock())
   say(27, 7, "Computer ID: "..os.getComputerID())
   say(27, 8, ("Uptime: %dm %02ds"):format(math.floor(up/60), up%60))
   say(27, 9, "Screen "..screen.w.."x"..screen.h.." Spk "..speakers())
   c:fill(1,10,W,1,"\140",colors.gray,colors.white)

   -- every open window counts, one line per app
   local list, seen = {{"SlimeOS", systemKB}}, {about=true, loading=true}
   for _,other in ipairs(wm.windows) do
    if not seen[other.kind] then
     seen[other.kind] = true
     list[#list+1] = {names[other.kind] or tostring(other.title), codeKB(other.kind)}
    end
   end
   local rows = H-10
   win.state.scroll = math.max(0, math.min(win.state.scroll, #list-rows))
   local most = 1
   for _,item in ipairs(list) do most = math.max(most, item[2] or 0) end
   for row=1,rows do
    local item = list[row+win.state.scroll]
    if item then
     local y = 10+row
     say(2, y, "\7", colors.lime)
     say(4, y, item[1]:sub(1,14))
     if item[2] then
      local size = string.format("%.1f KB", item[2])
      say(27-#size, y, size)
      bar(c, 29, y, 14, item[2]/most, colors.green, colors.lime)
     end
    end
   end
   c:fill(W,11,1,rows," ",colors.gray,colors.lightGray)
   say(W, 11, "\30", colors.black, colors.lightGray)
   say(W, H, "\31", colors.black, colors.lightGray)
  end
 })
end
return openAbout
