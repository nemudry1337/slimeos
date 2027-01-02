local screen, wm = ...
local calculate_texel = assert(loadfile(".slimeos/lib/pixelbox.lua"))().calculate_texel
local function compute(s)
local t = tonumber(s.display) or 0
if s.acc == nil then
s.acc = t
elseif s.op == "+" then
s.acc = s.acc + t
elseif s.op == "-" then
s.acc = s.acc - t
elseif s.op == "*" then
s.acc = s.acc * t
elseif s.op == "/" then
if t == 0 then
s.display = "Error"
s.acc, s.op, s.resetNext = nil, nil, true
return
end
s.acc = s.acc / t
end
s.display = tostring(s.acc)
end
local function press(s, key)
if key == "C" then
s.display, s.acc, s.op, s.resetNext = "0", nil, nil, false
elseif key == "E" then
s.display, s.resetNext = "0", true
elseif key:match("^%d$") then
if s.display == "Error" or s.display == "0" or s.resetNext then
s.display, s.resetNext = key, false
else
s.display = s.display .. key
end
elseif key == "." then
if s.resetNext or s.display == "Error" then
s.display, s.resetNext = "0.", false
elseif not s.display:find(".", 1, true) then
s.display = s.display .. "."
end
elseif key == "=" then
if s.op then
compute(s)
s.op = nil
s.resetNext = true
end
else
if s.display == "Error" then s.display = "0" end
if s.op then
if not s.resetNext then compute(s) end
else
s.acc = tonumber(s.display) or 0
end
s.op = key
s.resetNext = true
end
end
local function layout(W,H)
 local kw=4
 local x0=math.max(1,math.floor((W-16)/2)+1)
 local y0=math.max(4,H-10)
 local buttons={}
 local function add(label,col,row,cw,rh) buttons[#buttons+1]={label=label,x=x0+col*kw,y=y0+row*2,w=cw*kw,h=rh*2} end
 local rows={{"C","E","=","*"},{"7","8","9","/"},{"4","5","6","-"},{"1","2","3"}}
 for r,row in ipairs(rows) do for i,l in ipairs(row) do add(l,i-1,r-1,1,1) end end
 add("+",3,3,1,2)
 add("0",0,4,2,1)
 add(".",2,4,1,1)
 return buttons
end
local function activate(s,k)
 if k=="+/-" then
  if s.display~="Error" and tonumber(s.display) and tonumber(s.display)~=0 then
   s.display=s.display:sub(1,1)=="-" and s.display:sub(2) or "-"..s.display
   s.resetNext=false
  end
 else press(s,k) end
end
return function()
 if wm.focus("calculator") then return end
 local w=20
 local h=math.min(18,math.max(16,screen.h-1))
 wm.createWindow({
  kind="calculator",title="Calculator",
  x=math.max(1,math.floor((screen.w-w)/2)+1),y=2,w=w,h=h,
  minW=14,minH=12,resizable=false,
  state={display="0",acc=nil,op=nil,resetNext=false},
  onDraw=function(win,c)
   local W,H=c:width(),c:height()
   local function cell(x,y,color)
    local p={}
    for i=0,5 do p[i+1]=color(i%2,math.floor(i/2),(x+y)) end
    local n,fg,bg=calculate_texel(p[1],p[2],p[3],p[4],p[5],p[6])
    c:text(x,y,string.char(n),fg,bg)
   end
   local function dots(px,py) return (px+py)%2==0 and colors.lightGray or colors.white end
   for y=1,H do for x=1,W do
    cell(x,y,function(px,py) return (px+py+y)%2==0 and colors.lightGray or colors.white end)
   end end
   -- display
   local l,r=2,W-1
   for x=l,r do
    cell(x,1,function(px,py) return py==2 and colors.black or colors.lightGray end)
    cell(x,3,function(px,py) return py==0 and colors.black or colors.lightGray end)
    c:text(x,2," ",colors.black,colors.white)
   end
   cell(l,2,function(px) return px==0 and colors.black or colors.white end)
   cell(r,2,function(px) return px==1 and colors.black or colors.white end)
   local value=tostring(win.state.display or "0"):sub(1,r-l-2)
   c:text(r-1-#value,2,value,colors.black,colors.white)
   -- keys
   for _,b in ipairs(layout(W,H)) do
    local last=b.x+b.w-1
    for y=b.y,b.y+b.h-1 do for x=b.x,last do
     local bottom=y==b.y+b.h-1
     cell(x,y,function(px,py)
      if x==last then
       if px==0 and not (y==b.y and py==0) then return colors.black end
       return colors.lightGray
      end
      if bottom and py>0 then return colors.black end
      if x==b.x and px==0 then return colors.black end
      return colors.white
     end)
    end end
    local ly=b.y+b.h-2
    c:text(b.x+1,ly,b.label,colors.black,colors.white)
   end
  end,
  onClick=function(win,x,y,button)
   if button~=1 then return end
   for _,b in ipairs(layout(win.w-2,win.h-3)) do
    if x>=b.x and x<b.x+b.w and y>=b.y and y<b.y+b.h then activate(win.state,b.label);return end
   end
  end,
  onCopy=function(win,cut)
   local v=tostring(win.state.display or "0")
   if cut then press(win.state,"C") end
   return v
  end,
  onPaste=function(win,text)
   local t=text:gsub("%s",""):gsub(",",".")
   if t:match("^%-?%d+%.?%d*$") or t:match("^%-?%.%d+$") then
    win.state.display,win.state.resetNext=t,false
   elseif t:match("^[%d%.%+%-%*/=]+$") then
    for ch in t:gmatch(".") do press(win.state,ch) end
   end
  end,
  onChar=function(win,ch)
   local u=ch:upper()
   if u:match("^[0-9%.%+%-%*/=C]$") then press(win.state,u);return true end
   return false
  end,
  onKey=function(win,key)
   if key==keys.enter or key==keys.numPadEnter then press(win.state,"=");return true
   elseif key==keys.backspace then press(win.state,"E");return true
   elseif key==keys.delete then press(win.state,"C");return true end
   return false
  end
 })
end
