local screen, wm = ...

local calculate_texel = assert(loadfile(".slimeos/lib/pixelbox.lua"))().calculate_texel
local digits = {
 ["0"]={"111","101","101","101","111"},
 ["1"]={"010","110","010","010","111"},
 ["2"]={"111","001","111","100","111"},
 ["3"]={"111","001","111","001","111"},
 ["4"]={"101","101","111","001","001"},
 ["5"]={"111","100","111","001","111"},
 ["6"]={"111","100","111","101","111"},
 ["7"]={"111","001","010","010","010"},
 ["8"]={"111","101","111","101","111"},
 ["9"]={"111","101","111","001","111"},
 [":"]={"0","1","0","1","0"}
}
local cachedKey, cachedCells
local function polarAngle(y,x)
 if math.atan2 then return math.atan2(y,x) end
 if x>0 then return math.atan(y/x) end
 if x<0 then return math.atan(y/x)+(y>=0 and math.pi or -math.pi) end
 return y>=0 and math.pi/2 or -math.pi/2
end
local function phase(t)
 if t>=5.5 and t<7 then return "SUNRISE",colors.orange end
 if t>=17 and t<19 then return "SUNSET",colors.orange end
 if t>=7 and t<17 then return "DAYLIGHT",colors.yellow end
 return "NIGHT",colors.purple
end
local function dial(c,ox,oy,cw,ch,t)
 local key=cw..":"..ch..":"..math.floor(t*12)
 if key~=cachedKey then
  cachedKey=key
  cachedCells={}
  local w,h=cw*2,ch*3
  local cx,cy=(w-1)/2,(h-1)/2
  local radius=math.min(w,h)*0.46
  local day=t>=6 and t<18
  local dawn=(t>=5 and t<7) or (t>=17 and t<19)
  local progress=day and (t-6)/12 or ((t>=18 and t-18 or t+6)/12)
  local angle=progress*math.pi
  local bx=cx-math.cos(angle)*radius*0.68
  local by=cy-math.sin(angle)*radius*0.67+radius*0.08
  local pixels={}
  for y=0,h-1 do
   pixels[y]={}
   for x=0,w-1 do
    local dx,dy=(x-cx)/radius,(y-cy)/radius
    local d=dx*dx+dy*dy
    local col=colors.lightGray
    if d<=1 then
     if d>0.87 then
      col=(dx+dy<0) and colors.white or colors.gray
     elseif d>0.75 then
      local a=polarAngle(dy,dx)
      local tick=math.abs(math.sin(a*6))
      col=tick<0.24 and colors.yellow or colors.blue
     else
      if dawn then col=dy>0.03 and colors.orange or colors.purple
      elseif day then col=dy< -0.22 and colors.blue or colors.lightBlue
      else col=dy< -0.25 and colors.black or colors.blue end
      if not day and not dawn and dy<0.12 and
       ((x*13+y*7)%29==0 or (x*5+y*11)%47==0) then col=colors.white end
      local dist=(x-bx)^2+(y-by)^2
      local r=math.max(1.7,radius*0.18)
      if dist<=r*r then
       col=day and colors.yellow or colors.white
       if not day and x>bx and y<by and dist<r*r*0.65 then col=colors.lightBlue end
      end
      if day and dist>r*r*1.8 and dist<r*r*4 and (math.abs(x-bx)<0.6 or math.abs(y-by)<0.6 or math.abs(math.abs(x-bx)-math.abs(y-by))<0.7) then col=colors.yellow end
      local ridge=0.24+0.12*math.sin(dx*9)+0.06*math.cos(dx*17)
      if dy>ridge then
       col=day and colors.green or colors.purple
       if dy>ridge+0.19 then col=day and colors.lime or colors.blue end
       if dy>ridge+0.34 then col=day and colors.green or colors.black end
      end
      local hx=math.abs(dx+0.3)
      if dy>0.02 and dy<=0.2 and hx<(dy-0.02)*1.3 then col=colors.red end
      if dy>0.2 and dy<0.48 and hx<0.18 then
       col=colors.brown
       if hx<0.07 and dy>0.25 and dy<0.39 then col=day and colors.lightBlue or colors.yellow end
      end
     end
    end
    pixels[y][x]=col
   end
  end
  for y=0,ch-1 do
   local row={}
   cachedCells[y+1]=row
   for x=0,cw-1 do
    local p={}
    for i=0,5 do p[i+1]=pixels[y*3+math.floor(i/2)][x*2+i%2] end
    local num,fg,bg=calculate_texel(p[1],p[2],p[3],p[4],p[5],p[6])
    row[x+1]={string.char(num),fg,bg}
   end
  end
 end
 for y=1,ch do
  for x=1,cw do
   local p=cachedCells[y][x]
   c:text(ox+x-1,oy+y-1,p[1],p[2],p[3])
  end
 end
end
local function bigTime(c,x,y,str,fg,bg)
 for i=1,#str do
  local glyph=digits[str:sub(i,i)]
  if glyph then
   for r=1,5 do
    for j=1,#glyph[r] do
     if glyph[r]:sub(j,j)=="1" then c:fill(x+j-1,y+r-1,1,1," ",fg,fg) end
    end
   end
   x=x+#glyph[1]+1
  end
 end
end
local function openClock()
 if wm.focus("clock") then return end
 local w=math.min(43,math.max(18,screen.w-2))
 local h=math.min(19,math.max(8,screen.h-2))
 wm.createWindow({
  kind="clock",title="Clock",
  x=math.max(1,screen.w-w-1),y=2,w=w,h=h,minW=18,minH=8,resizable=false,noClose=true,
  state={mode12=true},
  onDraw=function(win,c)
   local W,H=c:width(),c:height()
   local t=os.time()
   local hour=math.floor(t)%24
   local minute=math.floor((t-math.floor(t))*60)%60
   local shown=hour
   if win.state.mode12 then shown=hour%12;if shown==0 then shown=12 end end
   local time=string.format("%02d:%02d",shown,minute)
   local suffix=win.state.mode12 and (hour>=12 and "PM" or "AM") or "24H"
   local label,tint=phase(t)
   c:fill(1,1,W,H," ",colors.black,colors.lightGray)
   if H>=11 and W>=36 then
    c:fill(1,1,W,1," ",colors.white,colors.blue)
    c:text(2,1,"SLIME CHRONOMETER",colors.white,colors.blue)
    local dayLabel="DAY "..tostring(os.day() or 1)
    c:text(W-#dayLabel+1,1,dayLabel,colors.white,colors.blue)
    c:fill(1,2,W,1,"-",colors.gray,colors.lightGray)
    local dh=H-4
    local dw=math.floor(dh*1.5)
    dw=math.min(dw,math.floor((W-20)*0.95))
    dh=math.min(dh,math.max(4,math.floor(dw*2/3)))
    dial(c,2,3,dw,dh,t)
    local rx=dw+3
    local rw=W-rx+1
    c:fill(rx,3,rw,H-4," ",colors.white,colors.black)
    c:text(rx+1,3,label:sub(1,rw-2),tint,colors.black)
    if rw>=13 then c:text(W-#suffix,3,suffix,colors.lightGray,colors.black) end
    local tw=17
    bigTime(c,rx+math.max(1,math.floor((rw-tw)/2)),4,time,colors.cyan,colors.black)
   else
    c:fill(1,1,W,1," ",colors.white,colors.blue)
    c:text(2,1,("SLIME CLOCK"):sub(1,W-2),colors.white,colors.blue)
    local dw=math.min(9,math.max(4,math.floor(W*0.39)))
    local dh=math.min(H-3,math.max(3,math.floor(dw*2/3)))
    dial(c,1,2,dw,dh,t)
    local rx=dw+2
    c:text(rx,2,time:sub(1,W-rx+1),colors.blue,colors.lightGray)
    c:text(rx,3,suffix:sub(1,W-rx+1),colors.gray,colors.lightGray)
    if H>=7 then c:text(rx,4,label:sub(1,W-rx+1),colors.black,tint) end
   end
   local barY=H-1
   if barY>=4 then
    for x=1,W do
     local hourAt=(x-1)/W*24
     local col=hourAt>=6 and hourAt<18 and colors.yellow or colors.purple
     c:fill(x,barY,1,1," ",col,col)
    end
    local marker=math.max(1,math.min(W,math.floor(t/24*W)+1))
    c:text(marker,barY,"|",colors.white,colors.black)
   end
   c:fill(1,H,W,1," ",colors.black,colors.lightGray)
   c:text(1,H,("Day "..tostring(os.day() or 1)):sub(1,math.max(0,W)),colors.gray,colors.lightGray)
  end
 })
end
return openClock
