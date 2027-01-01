-- SlimeOS Floppy Edition Installer
-- Installs the compressed System/Finder image on a floppy and a tiny boot loader
-- on the computer. Existing startup files are preserved as backups.

local SYSTEM_LOADER = [====[
local a,b,c=string.byte,string.char,math.floor;local d=table.concat;local e={}do local f="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"for g=1,64 do e[a(f,g)]=g-1 end end;local function h(i)i=i:gsub("[^%w%+/]","")local j,k,l={},{},0;for g=1,#i,4 do local f,m,n,o=a(i,g,g+3)local p=e[f]*262144+e[m]*4096+(n and e[n]*64 or 0)+(o and e[o]or 0)l=l+1;if o then k[l]=b(c(p/65536),c(p/256)%256,p%256)elseif n then k[l]=b(c(p/65536),c(p/256)%256)else k[l]=b(c(p/65536))end;if l==1024 then j[#j+1]=d(k,"",1,l)l=0 end end;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local q={}for g=0,32 do q[g]=2^g end;local r={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}local s={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}local t={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}local u={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}local v={16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}local w={}for g=0,255 do w[g]=b(g)end;local function x(y,l,z)z=z or 0;local A,B,C={},{},{}for D=0,15 do A[D]=0 end;for E=0,l-1 do local F=y[z+E]A[F]=A[F]+1 end;C[1]=0;for D=1,14 do C[D+1]=C[D]+A[D]end;for E=0,l-1 do local F=y[z+E]if F~=0 then B[C[F]]=E;C[F]=C[F]+1 end end;return{count=A,symbol=B}end;local G,H;local function I()if not G then local F={}for g=0,143 do F[g]=8 end;for g=144,255 do F[g]=9 end;for g=256,279 do F[g]=7 end;for g=280,287 do F[g]=8 end;G=x(F,288)local o={}for g=0,29 do o[g]=5 end;H=x(o,30)end;return G,H end;local function J(K)local L,M,N=1,0,0;local k,l={},0;local j,O,P={},"",0;local Q=8192;local function R()local S=d(k,"",1,l)j[#j+1]=S;O=O..S;P=P+l;l=0 end;local function T(U)local V=M;while N<U do local m=a(K,L)if not m then error("unexpected end of compressed data",0)end;L=L+1;V=V+m*q[N]N=N+8 end;M=c(V/q[U])N=N-U;return V%q[U]end;local function W(X)local A,B=X.count,X.symbol;local Y,Z,_=0,0,0;for D=1,15 do Y=Y+T(1)local n=A[D]if Y-n<Z then return B[_+Y-Z]end;_=_+n;Z=(Z+n)*2;Y=Y*2 end;error("invalid Huffman code",0)end;local function a0(a1,a2)while true do local E=W(a1)if E<256 then l=l+1;k[l]=w[E]if l==Q then R()end elseif E==256 then return else E=E-256;if not r[E]then error("invalid length symbol",0)end;local D=r[E]+T(s[E])local a3=W(a2)+1;if not t[a3]then error("invalid distance symbol",0)end;local a4=t[a3]+T(u[a3])if a4>P+l then error("distance too far back",0)end;for a5=1,D do l=l+1;local a6=l-a4;if a6>0 then k[l]=k[a6]else k[l]=w[a(O,P+a6)]end;if l==Q then R()end end end end end;local function a7()local a8,a9,aa=T(5)+257,T(5)+1,T(4)+4;local y={}for g=0,18 do y[g]=0 end;for g=1,aa do y[v[g]]=T(3)end;local ab=x(y,19)local ac=0;while ac<a8+a9 do local E=W(ab)if E<16 then y[ac]=E;ac=ac+1 else local ad,ae=0,0;if E==16 then ad=y[ac-1]ae=3+T(2)elseif E==17 then ae=3+T(3)else ae=11+T(7)end;for a5=1,ae do y[ac]=ad;ac=ac+1 end end end;return x(y,a8,0),x(y,a9,a8)end;local af;repeat af=T(1)local ag=T(2)if ag==0 then M,N=0,0;local D=a(K,L)+a(K,L+1)*256;L=L+4;for g=0,D-1 do l=l+1;k[l]=w[a(K,L+g)]if l==Q then R()end end;L=L+D elseif ag==1 then a0(I())elseif ag==2 then a0(a7())else error("invalid block type",0)end until af==1;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local function ah(S)local f,m=1,0;for g=1,#S do f=(f+a(S,g))%65521;m=(m+f)%65521 end;return m*65536+f end;local ai=_ENV or getfenv()local function aj(ak,al,am)local an,ao;if type(loadstring)=="function"and type(setfenv)=="function"then an,ao=loadstring(ak,"@"..al)if an then setfenv(an,am or ai)end else an,ao=load(ak,"@"..al,"t",am or ai)end;return an,ao end
local bootUI = {}
do
local exts = {
{ "S", colors.blue },
{ "G", colors.lightBlue },
{ "W", colors.cyan },
{ "V", colors.green },
{ "F", colors.orange },
{ "D", colors.purple },
{ "A", colors.red },
{ "N", colors.yellow },
}
local function readSoundLevel()
local lv = 5
if fs.exists("/.slimeos/prefs.tbl") and not fs.isDir("/.slimeos/prefs.tbl") then
local f = fs.open("/.slimeos/prefs.tbl", "r")
if f then
local s = f.readAll() or ""
f.close()
local n = tonumber(s:match("soundLevel%s*=%s*(%d+)"))
if n then lv = n end
end
end
return lv
end
function bootUI.chime()
local lv = readSoundLevel()
if lv <= 0 then return end
-- soft F# major chord with a long fade, in the spirit of classic Mac start-up sounds
local buf
for _, name in ipairs(peripheral.getNames()) do
local ok, ptype = pcall(peripheral.getType, name)
if ok and ptype == "speaker" then
local okM, methods = pcall(peripheral.getMethods, name)
local pcm = false
for _, m in ipairs(okM and methods or {}) do if m == "playAudio" then pcm = true end end
if pcm then
if not buf then
buf = {}
local len = 76800
for i = 1, len do buf[i] = 0 end
for _, v in ipairs({ {92.5, 26}, {138.59, 20}, {185, 24}, {233.08, 17}, {277.18, 17}, {369.99, 15} }) do
local step, amp, sin = 2 * math.pi * v[1] / 48000, v[2], math.sin
for i = 1, len do
local a = step * i
buf[i] = buf[i] + amp * (sin(a) + 0.25 * sin(2.003 * a))
end
end
local env, fall = 1, math.exp(-2 / 48000)
for i = 1, len do
local edge = math.min(1, i / 1200, (len - i) / 9600)
buf[i] = math.floor(math.max(-128, math.min(127, buf[i] * env * edge)))
env = env * fall
end
end
pcall(peripheral.call, name, "playAudio", buf, math.min(2, lv / 5))
else
local vol = math.max(0.4, math.min(1.5, (lv / 7) * 1.4))
for _, note in ipairs({ {"bass", 0}, {"bass", 7}, {"harp", 0}, {"harp", 4}, {"harp", 7}, {"harp", 12} }) do
pcall(peripheral.call, name, "playNote", note[1], vol, note[2])
end
end
end
end
end
local pixelbox=(function()
local pixelbox = {initialized=false,shared_data={},internal={}}
pixelbox.url     = "https://pixels.devvie.cc"
pixelbox.license = [[MIT License
Copyright (c) 2024 9551Dev
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:
The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]
local box_object = {}
local t_cat  = table.concat
local sampling_lookup = {
{2,3,4,5,6},
{4,1,6,3,5},
{1,4,5,2,6},
{2,6,3,5,1},
{3,6,1,4,2},
{4,5,2,3,1}
}
local texel_character_lookup  = load("return {"..string.rep("false,",599).."[0]=false}","=pb_preload","t")()
local texel_foreground_lookup = load("return {"..string.rep("false,",599).."[0]=false}","=pb_preload","t")()
local texel_background_lookup = load("return {"..string.rep("false,",599).."[0]=false}","=pb_preload","t")()
local to_blit = {}
pixelbox.internal.texel_character_lookup  = texel_character_lookup
pixelbox.internal.texel_foreground_lookup = texel_foreground_lookup
pixelbox.internal.texel_background_lookup = texel_background_lookup
pixelbox.internal.to_blit_lookup  = to_blit
pixelbox.internal.sampling_lookup = sampling_lookup
local function generate_identifier(s1,s2,s3,s4,s5,s6)
return  s2 * 1 +
s3 * 3 +
s4 * 4 +
s5 * 20 +
s6 * 100
end
local function calculate_texel(v1,v2,v3,v4,v5,v6)
local texel_data = {v1,v2,v3,v4,v5,v6}
local state_lookup = {}
for i=1,6 do
local subpixel_state = texel_data[i]
local current_count = state_lookup[subpixel_state]
state_lookup[subpixel_state] = current_count and current_count + 1 or 1
end
local sortable_states = {}
for k,v in pairs(state_lookup) do
sortable_states[#sortable_states+1] = {
value = k,
count = v
}
end
table.sort(sortable_states,function(a,b)
return a.count > b.count
end)
local texel_stream = {}
for i=1,6 do
local subpixel_state = texel_data[i]
if subpixel_state == sortable_states[1].value then
texel_stream[i] = 1
elseif subpixel_state == sortable_states[2].value then
texel_stream[i] = 0
else
local sample_points = sampling_lookup[i]
for sample_index=1,5 do
local sample_subpixel_index = sample_points[sample_index]
local sample_state          = texel_data   [sample_subpixel_index]
local common_state_1 = sample_state == sortable_states[1].value
local common_state_2 = sample_state == sortable_states[2].value
if common_state_1 or common_state_2 then
texel_stream[i] = common_state_1 and 1 or 0
break
end
end
end
end
local char_num = 128
local stream_6 = texel_stream[6]
if texel_stream[1] ~= stream_6 then char_num = char_num + 1  end
if texel_stream[2] ~= stream_6 then char_num = char_num + 2  end
if texel_stream[3] ~= stream_6 then char_num = char_num + 4  end
if texel_stream[4] ~= stream_6 then char_num = char_num + 8  end
if texel_stream[5] ~= stream_6 then char_num = char_num + 16 end
local state_1,state_2
if #sortable_states > 1 then
state_1 = sortable_states[  stream_6+1].value
state_2 = sortable_states[2-stream_6  ].value
else
state_1 = sortable_states[1].value
state_2 = sortable_states[1].value
end
return char_num,state_1,state_2
end
local function base_n_rshift(n,base,shift)
return math.floor(n/(base^shift))
end
local real_entries = 0
local function generate_lookups()
for i = 0, 15 do
to_blit[2^i] = ("%x"):format(i)
end
for encoded_pattern=0,6^6 do
local subtexel_1 = base_n_rshift(encoded_pattern,6,0) % 6
local subtexel_2 = base_n_rshift(encoded_pattern,6,1) % 6
local subtexel_3 = base_n_rshift(encoded_pattern,6,2) % 6
local subtexel_4 = base_n_rshift(encoded_pattern,6,3) % 6
local subtexel_5 = base_n_rshift(encoded_pattern,6,4) % 6
local subtexel_6 = base_n_rshift(encoded_pattern,6,5) % 6
local pattern_lookup = {}
pattern_lookup[subtexel_6] = 5
pattern_lookup[subtexel_5] = 4
pattern_lookup[subtexel_4] = 3
pattern_lookup[subtexel_3] = 2
pattern_lookup[subtexel_2] = 1
pattern_lookup[subtexel_1] = 0
local pattern_identifier = generate_identifier(
pattern_lookup[subtexel_1],pattern_lookup[subtexel_2],
pattern_lookup[subtexel_3],pattern_lookup[subtexel_4],
pattern_lookup[subtexel_5],pattern_lookup[subtexel_6]
)
if not texel_character_lookup[pattern_identifier] then
real_entries = real_entries + 1
local character,sub_state_1,sub_state_2 = calculate_texel(
subtexel_1,subtexel_2,
subtexel_3,subtexel_4,
subtexel_5,subtexel_6
)
local color_1_location = pattern_lookup[sub_state_1] + 1
local color_2_location = pattern_lookup[sub_state_2] + 1
texel_foreground_lookup[pattern_identifier] = color_1_location
texel_background_lookup[pattern_identifier] = color_2_location
texel_character_lookup[pattern_identifier] = string.char(character)
end
end
end
pixelbox.internal.generate_lookups = generate_lookups
pixelbox.internal.calculate_texel  = calculate_texel
pixelbox.internal.make_pattern_id  = generate_identifier
pixelbox.internal.base_n_rshift    = base_n_rshift
function pixelbox.make_canvas_scanline(y_coord)
return setmetatable({},{__newindex=function(self,key,value)
if type(key) == "number" and key%1 ~= 0 then
error(("Tried to write a float pixel. x:%s y:%s"):format(key,y_coord),2)
else rawset(self,key,value) end
end})
end
function pixelbox.make_canvas(source_table)
local dummy_OOB = pixelbox.make_canvas_scanline("NONE")
local dummy_mt  = getmetatable(dummy_OOB)
function dummy_mt.tostring() return "pixelbox_dummy_oob" end
return setmetatable(source_table or {},{__index=function(_,key)
if type(key) == "number" and key%1 ~= 0 then
error(("Tried to write float scanline. y:%s"):format(key),2)
end
return dummy_OOB
end})
end
function pixelbox.setup_canvas(box,canvas_blank,color,keep_content)
for y=1,box.height do
local scanline
if not rawget(canvas_blank,y) then
scanline = pixelbox.make_canvas_scanline(y)
rawset(canvas_blank,y,scanline)
else
scanline = canvas_blank[y]
end
for x=1,box.width do
if not (scanline[x] and keep_content) then
scanline[x] = color
end
end
end
return canvas_blank
end
function pixelbox.restore(box,color,keep_existing,keep_content)
if not keep_existing then
local new_canvas = pixelbox.setup_canvas(box,pixelbox.make_canvas(),color)
box.canvas = new_canvas
box.CANVAS = new_canvas
else
pixelbox.setup_canvas(box,box.canvas,color,keep_content)
end
end
local color_lookup  = {}
local texel_body    = {0,0,0,0,0,0}
function box_object:render()
local term = self.term
local blit_line,set_cursor = term.blit,term.setCursorPos
local canv = self.canvas
local char_line,fg_line,bg_line = {},{},{}
local x_offset,y_offset = self.x_offset,self.y_offset
local width,height      = self.width,   self.height
local sy = 0
for y=1,height,3 do
sy = sy + 1
local layer_1 = canv[y]
local layer_2 = canv[y+1]
local layer_3 = canv[y+2]
local n = 0
for x=1,width,2 do
local xp1 = x+1
local b1,b2,b3,b4,b5,b6 =
layer_1[x],layer_1[xp1],
layer_2[x],layer_2[xp1],
layer_3[x],layer_3[xp1]
local char,fg,bg = " ",1,b1
local single_color = b2 == b1
and  b3 == b1
and  b4 == b1
and  b5 == b1
and  b6 == b1
if not single_color then
color_lookup[b6] = 5
color_lookup[b5] = 4
color_lookup[b4] = 3
color_lookup[b3] = 2
color_lookup[b2] = 1
color_lookup[b1] = 0
local pattern_identifier =
color_lookup[b2]       +
color_lookup[b3] * 3   +
color_lookup[b4] * 4   +
color_lookup[b5] * 20  +
color_lookup[b6] * 100
local fg_location = texel_foreground_lookup[pattern_identifier]
local bg_location = texel_background_lookup[pattern_identifier]
texel_body[1] = b1
texel_body[2] = b2
texel_body[3] = b3
texel_body[4] = b4
texel_body[5] = b5
texel_body[6] = b6
fg = texel_body[fg_location]
bg = texel_body[bg_location]
char = texel_character_lookup[pattern_identifier]
end
n = n + 1
char_line[n] = char
fg_line  [n] = to_blit[fg]
bg_line  [n] = to_blit[bg]
end
set_cursor(1+x_offset,sy+y_offset)
blit_line(
t_cat(char_line,""),
t_cat(fg_line,  ""),
t_cat(bg_line,  "")
)
end
end
function box_object:clear(color)
pixelbox.restore(self,to_blit[color or ""] and color or self.background,true,false)
end
function box_object:set_pixel(x,y,color)
self.canvas[y][x] = color
end
function box_object:set_canvas(canvas)
self.canvas = canvas
self.CANVAS = canvas
end
function box_object:resize(w,h,color)
self.term_width  = math.floor(w+0.5)
self.term_height = math.floor(h+0.5)
self.width       = math.floor(w+0.5)*2
self.height      = math.floor(h+0.5)*3
pixelbox.restore(self,color or self.background,true,true)
end
function pixelbox.new(terminal,bg,modules)
local box = {
modules = {module_functions={}}
}
box.background = bg or terminal.getBackgroundColor()
local w,h = terminal.getSize()
box.term  = terminal
setmetatable(box,{__index = function(_,key)
local module_fn = rawget(box.modules.module_functions,key)
if module_fn then
return box.modules[module_fn.id].__fn[module_fn.name]
end
return rawget(box_object,key)
end})
box.__pixelbox_lite = true
box.term_width  = w
box.term_height = h
box.width       = w*2
box.height      = h*3
box.x_offset = 0
box.y_offset = 0
pixelbox.restore(box,box.background)
if not pixelbox.initialized then
generate_lookups()
pixelbox.initialized = true
end
return box
end
return pixelbox
end)()
local function drawBack()
local box=pixelbox.new(term.current(),colors.lightGray)
for y=1,box.height do for x=1,box.width do
local col=colors.lightBlue
if y>box.height*0.35 and (x+y)%2==0 or y>box.height*0.65 then col=colors.blue end
local hill=box.height-8-math.floor(math.sin(x/11)*5)
if y>hill then col=(y<hill+3) and colors.lime or colors.green end
box:set_pixel(x,y,col)
end end
box:render()
end
local function drawLogo(ox,oy)
local box=pixelbox.new(term.current(),colors.white)
box:resize(16,6)
box.x_offset,box.y_offset=ox-1,oy-1
for y=1,18 do for x=1,32 do
local dx,dy=math.abs(x-16.5),math.abs(y-9.5)
local col=colors.white
local d=(dx/13)^4+(dy/8.6)^4
if d<=1 then
col=colors.lime
if d<0.5 then col=colors.green end
if x>=8 and x<=12 and y>=6 and y<=9 or x>=21 and x<=25 and y>=6 and y<=9 then col=colors.black end
if (x==9 or x==22) and y==6 then col=colors.white end
if x>=16 and x<=20 and y>=12 and y<=13 then col=colors.black end
if x>=6 and x<=10 and y==3 or x==6 and y<=5 and y>=3 then col=colors.white end
elseif y>=17 and dx<13 then col=colors.lightGray end
box:set_pixel(x,y,col)
end end
box:render()
end
local function fillRect(x, y, w, h, bg, fg, ch)
term.setBackgroundColor(bg)
if fg then term.setTextColor(fg) end
local line = string.rep(ch or " ", w)
for row = 0, h - 1 do
term.setCursorPos(x, y + row)
term.write(line)
end
end
local drawnBg = false
local termW, termH = 51, 19
local cardX, cardY, cardW, cardH = 1, 1, 36, 12
function bootUI.draw(progress, status, extCount)
if not drawnBg then
termW, termH = term.getSize()
if term.setCursorBlink then term.setCursorBlink(false) end
cardW = math.min(termW - 2, 46)
cardH = math.min(termH - 2, 16)
cardX = math.max(1, c((termW - cardW) / 2) + 1)
cardY = math.max(1, c((termH - cardH) / 2) + 1)
drawnBg = true
drawBack()
fillRect(cardX + 1, cardY + 1, cardW, cardH, colors.gray)
fillRect(cardX, cardY, cardW, cardH, colors.white)
fillRect(cardX, cardY, cardW, 1, colors.blue, colors.white, " ")
local hdr = "SlimeOS 2.0"
if cardW >= #hdr + 4 then
term.setCursorPos(cardX + c((cardW - #hdr) / 2), cardY)
term.setTextColor(colors.white)
term.setBackgroundColor(colors.blue)
term.write(hdr)
end
if cardH >= 13 then
drawLogo(cardX + c((cardW - 16) / 2), cardY + 1)
end
local title = "Welcome to SlimeOS"
local ty = cardY + (cardH >= 13 and 8 or 3)
term.setCursorPos(cardX + math.max(1, c((cardW - #title) / 2)), ty)
term.setTextColor(colors.black)
term.setBackgroundColor(colors.white)
term.write(title)
if cardH >= 15 then
local sub = "Release 2.0"
term.setCursorPos(cardX + math.max(1, c((cardW - #sub) / 2)), ty + 1)
term.setTextColor(colors.gray)
term.write(sub)
end
end
local barW = math.max(10, cardW - 6)
local barX = cardX + c((cardW - barW) / 2)
local barY = cardY + cardH - 4
local pct = math.max(0, math.min(1, progress or 0))
local filled = c(barW * pct + 0.5)
term.setCursorPos(barX, barY)
if filled > 0 then
term.setBackgroundColor(colors.blue)
term.setTextColor(colors.lightBlue)
term.write(string.rep(" ", filled))
end
if filled < barW then
term.setBackgroundColor(colors.lightGray)
term.setTextColor(colors.gray)
term.write(string.rep(" ", barW - filled))
end
local st = tostring(status or "Starting Up..."):sub(1, cardW - 4)
term.setCursorPos(cardX + 1, barY + 1)
term.setBackgroundColor(colors.white)
term.setTextColor(colors.gray)
local leftPad = c(((cardW - 2) - #st) / 2)
term.write(string.rep(" ", leftPad) .. st .. string.rep(" ", math.max(0, (cardW - 2) - leftPad - #st)))
if extCount and extCount > 0 then
local shown = math.min(#exts, extCount)
local ey = (termH >= cardY + cardH + 2) and (termH - 1) or (cardY + cardH - 1)
for i = 1, shown do
local ex = cardX + 2 + (i - 1) * 3
if ex + 1 < cardX + cardW - 1 then
term.setCursorPos(ex, ey)
term.setBackgroundColor(exts[i][2])
term.setTextColor(colors.white)
term.write(" " .. exts[i][1])
end
end
end
end
end
local function ap()os.queueEvent("slimeos_boot")os.pullEvent("slimeos_boot")end
do
if fs.exists("/.slimeos/update/previous") and not fs.exists("/.slimeos/update/journal") then
pcall(fs.delete, "/.slimeos/update/previous")
end
local bp = "/SlimeOS_Boot.lua"
if fs.exists(bp) and not fs.isDir(bp) then
local f = fs.open(bp, "r")
if f then
local cur = f.readAll() or ""
f.close()
if cur:find("Welcome to SlimeOS", 1, true) or cur:find("{6,10,13}", 1, true) or cur:find(" [==] ", 1, true) then
local w = fs.open(bp, "w")
if w then
w.write([===[local function a(b,c,d)term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])
w.close()
end
end
end
end
end
bootUI.chime()
bootUI.draw(0.05, "Starting Up...", 0)
local aq=shell.getRunningProgram()or"SlimeOS.lua"local ar=fs.getDir(aq)local as=loadfile
bootUI.draw(0.15, "Loading System...", 1)
local at=fs.combine(ar,"System Folder/System")local au,av=as(at,"t",_ENV or getfenv())if not au then error("Cannot load SlimeOS System pack: "..tostring(av),0)end;local aw,ax=pcall(au)au=nil;if type(collectgarbage)=="function"then collectgarbage("collect")end;if not aw or type(ax)~="table"then error("SlimeOS System pack is damaged: "..tostring(ax),0)end
bootUI.draw(0.25, "Loading Finder...", 2)
local ay=fs.combine(ar,"System Folder/Finder")local az,aA=as(ay,"t",_ENV or getfenv())if not az then error("Cannot load SlimeOS Finder: "..tostring(aA),0)end;local aB,aC=pcall(az)az=nil;if not aB or type(aC)~="table"then error("SlimeOS Finder is damaged: "..tostring(aC),0)end;for a5,aD in ipairs(aC)do ax[#ax+1]=aD end;aC=nil;local aE,aF={},0;for a5,aD in ipairs(ax)do if type(aD)~="table"or type(aD[1])~="string"or type(aD[2])~="number"or type(aD[3])~="number"or type(aD[4])~="string"or aE[aD[1]]then error("Invalid entry in SlimeOS System pack",0)end;aE[aD[1]]=aD;if aD[1]:match("^%.slimeos/lib/")then aF=aF+1 end end;if aF==0 then error("SlimeOS System pack has no libraries",0)end
local LAZY={}for _,n in ipairs({"clipboard","clock","about","devices","calculator","slimecloud","music"})do local k=".slimeos/lib/apps/"..n..".lua"if aE[k]then LAZY[k]=true;aF=aF-1 end end
if aE[".slimeos/lib/pixelbox.lua"]then aF=aF-1 end;local PBX
local totalLibs=aF
local function aG(aD)if not aD or type(aD[4])~="string"then return nil,"Missing packed system component"end;local aH=aD[4]aD[4]=nil;local ak=J(h(aH))aH=nil;if#ak~=aD[2]or ah(ak)~=aD[3]then return nil,"Checksum mismatch: "..aD[1]end;return ak end
local aI=ai.loadfile or as;local aJ
aJ=function(aK,aL,am)
local aM=tostring(aK):gsub("^/+","")
local aN=aM:find("%.slimeos/lib/")
local aO=aN and aM:sub(aN)or nil
local aD=aO and aE[aO]
if aD and aD[4]then
if aO==".slimeos/lib/pixelbox.lua"then if not PBX then local keep=aD[4]local src,e1=aG(aD)aD[4]=keep;if not src then return nil,e1 end;PBX=aj(src,aK,am or ai)()end;return function()return PBX end end
if LAZY[aO]then local keep=aD[4]local src,e1=aG(aD)aD[4]=keep;if not src then return nil,e1 end;return aj(src,aK,am or ai)end
local ak,aP=aG(aD)
if not ak then return nil,aP end
local an,ao=aj(ak,aK,am or ai)
ak=nil
if not an then return nil,ao end
aE[aO]=nil
aF=aF-1
local doneLibs=totalLibs-aF
local libLabel=aO:match("([^/]+)%.lua$")or"module"
bootUI.draw(0.25+0.70*(doneLibs/totalLibs),"Loading "..libLabel.."...",2+c(doneLibs/3))
if doneLibs%4==0 or aF<=0 then ap()end
if aF<=0 then
bootUI.draw(1,"Welcome to SlimeOS",8)
if type(sleep)=="function"then sleep(0.15)end
ax=nil
if type(collectgarbage)=="function"then collectgarbage("collect")end
end
return an
end
return as(aK,aL,am)
end
local aQ=aE["SlimeOS.lua"]local aR,aS=aG(aQ)if not aR then error(aS,0)end;local aT,aU=aj(aR,aq,ai)aR=nil;aE["SlimeOS.lua"]=nil;if not aT then error(aU,0)end;ai.loadfile=aJ;local aV,aW=xpcall(aT,debug.traceback)ai.loadfile=aI;if not aV then error(aW,0)end
]====]

local SYSTEM_PACK = [====[
-- SlimeOS System Release 2.0 build 123
return {
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8930, 389724709, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20828, 77450897, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 1970, 120039330, [==[hVVNbxshEP0raM9WpDRqqx72kNppFVVJrTqJqhwqYRjL1BgQsN5so/z3zsIusM1W8cHiDe/x8WaGlZpRSWj9/Cx4XVFjJFQLSbcg64oQUi2e6neLtr5YCA9HhzTKPPK2uvHVwsMTgssekLu9cGSpj6bxYKuXxbMDU3vbAA6Dxu3BSs0Oo2wz4kTwgh0EuEQY8UhgpXw50eIlWJrBcSOp1zZNHxsn0vxND8ha0g4yg2nlrZZpjQjJmiqQicThJFg+4CrCs7OzfIfONYZTD+kSnUPjyH0IlkylPRjKR94tQtyN55WYpWardfYrBWbMteA8tSklPyKcnGzfeK5ble3HpK0wEEgvSOsLYCfK/H9BFErgPZbAh2kJaANpre9hrAC4GybGXYGLdKirMB5YrrBVQRv3HayANuycuDjfbz3ha8kxe6ViiPxH4+gp5ySMD9DV1a9NUvRHLUqGN0YKVmRylQNRukpS5CYdlYKmCrmhByCXMTLDFWqnR+pX8OQ64Lj69byh2F5bmrtgjUn8HPBA9pa6/VyFYPM4KJrHZX9boaoJjUo5YeIV5CzbWKFSftcRDLQ4NXMQ+A0s10QE8cpXORchnKoyVtFYlX0dhao8P39dlo3iydL7MI5rPxaVcZp/oFh+0pZNOtTPJGTadMV7gSA9Fv040pfzdENdrqR1BFHwkAVS5NLA/kALikRsQiBmIiov519Z3YaFUpvrliwxsNXU8mzpSUCbLX1AFC39+NrSSO3/sWLxnRyX3nbkOsDh/DuhePGiljJFj1DIbgN8W1Y+pChbBfi2zIk/pWwT4NuyA04Vsm8B/iMb7XMGmKAyO7iJgfjBvEATP01NZBKoakxuK4T4VcgP5dH4Ljbv2Bp9hNzFfsafBd9YRehf]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 30180, 2935215295, [==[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]==]},
{".slimeos/lib/vfs.lua", 9272, 2363905064, [==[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]==]},
{".slimeos/lib/wm.lua", 7711, 2137144625, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4890, 3511426605, [==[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]==]},
{"SlimeOS.lua", 74745, 2888314390, [==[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]==]},
{".slimeos/lib/startmenu.lua", 802, 2004353906, [==[jZE9b4MwEIZ3fsUpEygGlaRTpcxdK3XtYuDAVoyNbFPCv+/ZoYQ0GSohBPf1vvecMjVX4PHiGbRSKThBURRJnsOnkj1Cj3oEqcELhA/FvdRjD87PChOLfrQa2lHXXhqdXhjMDCYGgoH02Dv6Mt9oGaDmlcImS4DmrlOUMec36CzOV5VJegEclOyEB28GwKZD4LqhYMPtGSrjveljOIlm7yRro4x1RaV4fV7/JkFOSDcsuFQ7b6XuCotDuvsqj+WOBmRrQ1R/t3x+GNEaC5KFxQIPOXBpXRr3zKAxCdA+AaU1EzGc95Iiso0gCodDAKgptDjZlyxU/nXz+hLc5If/+AFUDsPEq67RJLuAjrayW04YT0mqCDDjTU4neUtXHWVDTUivGEcE2ngreuton3TEktCSLkLbg2xGrRtFg79njDDoIS5tx8hStoF1WPIRZoi9ubFKy4DqmG0bUDfJ9bUefC/y8gHz8f7o0Tp7YjCM+gE=]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 14125, 3126882886, [==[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]==]},
{".slimeos/lib/finderutil.lua", 5631, 2650951657, [==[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]==]},
}
]====]

local IMAGEWRITER = [====[
--builtin:imagewriter
local a={}function a.text(b,c,d)if not b.newPage()then return false,"The printer is out of paper or ink."end;b.setPageTitle(c)local e,f=b.getPageSize()local g,h=1,1;for i in(d.."\n"):gmatch("([^\r\n]*)\r?\n")do local j={}if i==""then j[1]=""end;for k=1,#i,e do j[#j+1]=i:sub(k,k+e-1)end;for l,m in ipairs(j)do if g>f then b.endPage()if not b.newPage()then return false,"Out of paper or ink after "..h.." page(s)."end;h=h+1;b.setPageTitle(c.." ("..h..")")g=1 end;b.setCursorPos(1,g)b.write(m)g=g+1 end end;b.endPage()return true end;function a.image(b,c,n,o,p)if not b.newPage()then return false,"Printer needs paper and ink"end;local e,f=b.getPageSize()local u=string.char(127)b.setPageTitle(c)local sc=math.max(1,o/e,p/f)local dw=math.max(1,math.min(e,math.floor(o/sc)))local dh=math.max(1,math.min(f,math.floor(p/sc)))local ox=math.floor((e-dw)/2)local oy=math.floor((f-dh)/2)for gy=1,dh do local y0=math.floor((gy-1)*sc)+1;local y1=math.min(p,math.max(y0,math.floor(gy*sc)))local z={}for gx=1,dw do local x0=math.floor((gx-1)*sc)+1;local x1=math.min(o,math.max(x0,math.floor(gx*sc)))local hit=false;for py=y0,y1 do local row=n[py]if row then for px=x0,x1 do local v=row[px]if v and v~=colors.white then hit=true;break end end end;if hit then break end end;z[gx]=hit and u or" "end;b.setCursorPos(ox+1,oy+gy)b.write(table.concat(z))end;if not b.endPage()then return false,"Could not finish print page 1"end;return true,"Printed 1 page(s)"end;return a
]====]

local UPDATER = [====[
local a="https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/"local b=".slimeos/update"local c,d,e=b.."/new",b.."/previous",b.."/journal"local f={{"Finder","System Folder/Finder"},{"Imagewriter","System Folder/Imagewriter"},{"Updater","System Folder/System Update"},{"System","System Folder/System"},{"Loader","SlimeOS.lua"}}local g=...local h=fs.combine("",type(g)=="string"and g or fs.getDir(fs.getDir(shell.getRunningProgram())))if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))then for _,sn in ipairs(peripheral.getNames())do local okT,tp=pcall(peripheral.getType,sn)if okT and tp=="drive"then local okD,hd=pcall(disk.hasData,sn)if okD and hd then local okM,mp=pcall(disk.getMountPath,sn)if okM and type(mp)=="string"and mp~=""then if fs.exists(fs.combine(mp,"SlimeOS.lua"))or fs.exists(fs.combine(mp,"System Folder/System"))or fs.exists(fs.combine(mp,".slimeos/System.pack.lua"))then h=fs.combine("",mp)break end end end end end end;if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))and(fs.exists("SlimeOS.lua")or fs.exists("System Folder/System"))then h=""end;local function i(j)local k,l=1,0;for m=1,#j do k=(k+j:byte(m))%65521;l=(l+k)%65521 end;return l*65536+k end;local function n(o)if not fs.exists(o)or fs.isDir(o)then return nil end;local p=fs.open(o,"rb")if not p then return nil end;local q=p.readAll()p.close()return q end;local function r(o,q)local s=fs.getDir(o)if s~=""and not fs.exists(s)then fs.makeDir(s)end;local p,t=fs.open(o,"wb")if not p then error("Cannot write "..o..": "..tostring(t),0)end;p.write(q)p.close()end;local function u(o,v,w)local x=n(o)return x~=nil and#x==v and i(x)==w end;local function y(z)print(z)end;local function A(o)local B=fs.getFreeSpace(o)return type(B)=="number"and B or math.huge end;local function C(D)write(D.." (y/n) ")while true do local E,F=os.pullEvent("char")F=F:lower()if F=="y"or F=="n"then print(F)return F=="y"end end end;local function G()print("")print("Press any key...")os.pullEvent("key")end;local function H()local p=fs.open(fs.combine(h,"System Folder/System"),"r")if not p then return 0,"unknown"end;local I=p.readLine()or""p.close()local J,K=I:match("^%-%- SlimeOS System (.-) build (%d+)$")if K then return tonumber(K),J end;return 0,"earlier version"end;local function L()local z=n(e)if not z then return true end;local M={}for E,B in ipairs(f)do local N=z:match("\n"..B[1].." (%d)")or z:match("^"..B[1].." (%d)")local O=fs.combine(h,B[2])local P,t=pcall(function()if N=="1"then local Q=d.."/"..B[1]if fs.exists(Q)then if fs.exists(O)then fs.delete(O)end;fs.copy(Q,O)if fs.getSize(O)~=fs.getSize(Q)then error("copy is incomplete",0)end elseif not fs.exists(O)then error("file and its backup copy are missing",0)end elseif N=="0"and fs.exists(O)then fs.delete(O)end end)if not P then M[#M+1]=B[2].." ("..tostring(t)..")"end end;if#M==0 then fs.delete(e)end;return#M==0,M end;local function R(S,T)local p,t=http.get(S..T.."?t="..os.epoch("utc"),nil,true)if not p then error("Cannot download "..T..": "..tostring(t),0)end;local U=p.getResponseCode and p.getResponseCode()or 200;local q=p.readAll()p.close()if U~=200 or not q then error("Cannot download "..T.." (HTTP "..tostring(U)..")",0)end;return q end;local function V(z)local W={files={}}for I in z:gmatch("[^\r\n]+")do local X,Y=I:match("^(%S+)%s*(.*)$")if X=="slimeos-update"then W.format=tonumber(Y)elseif X=="build"then W.build=tonumber(Y)elseif X=="version"then W.version=Y elseif X=="file"then local T,v,w=Y:match("^(%S+) (%d+) (%d+)$")if T then W.files[T]={size=tonumber(v),sum=tonumber(w)}end end end;if W.format~=1 or not W.build or not W.version or W.version==""then error("The update server sent an unreadable manifest.",0)end;for E,B in ipairs(f)do local Z=W.files[B[1]]if not Z or Z.size<1 or Z.size>200000 then error("The update manifest is incomplete ("..B[1]..").",0)end end;return W end;local function _()y("SlimeOS System Update")y("---------------------")if fs.exists(e)then y("A previous update did not finish.")if C("Put the previous System files back?")then local P,M=L()if P then y("Previous files restored.")else y("Could not restore:")for E,B in ipairs(M)do y(" "..B)end;y("Copies are in /"..d)end;G()return else fs.delete(e)end end;local K,a0=H()y("Installed: "..a0 ..(K>0 and" (build "..K..")"or""))local S=a;local a1=n(fs.combine(h,"System Folder/Update Server"))if a1 and a1:match("^https?://")and not a1:find("YOUR_USER",1,true)then S=a1:match("^(%S+)")end;if not S:match("/$")then S=S.."/"end;if not http then y("HTTP is turned off on this server or computer.")return G()end;y("Server: "..S)local a2,a3=http.checkURL(S.."manifest")if not a2 then y("This address is not allowed: "..tostring(a3))return G()end;y("Checking for updates...")local W=V(R(S,"manifest"))if W.build<=K then y("Your System software is up to date.")return G()end;local a4,a5,a6,a7=0,{},0,0;for E,B in ipairs(f)do local Z=W.files[B[1]]local O=fs.combine(h,B[2])local a8=fs.exists(O)and not fs.isDir(O)and fs.getSize(O)or 0;a4=a4+Z.size;a7=a7+Z.size-a8;if a7>a6 then a6=a7 end;a5[#a5+1]={name=B[1],target=O,info=Z,had=fs.exists(O)}end;y("")y("New: "..W.version.." (build "..W.build.."), "..math.ceil(a4/1024).." KB")if not C("Download and install it?")then return end;if A("")<a4*2+8192 then error("Not enough free space on the computer's drive.",0)end;if A(h)<a6+256 then error("Not enough free space on the System Disk.",0)end;fs.delete(c)fs.makeDir(c)for m,a9 in ipairs(a5)do write("Downloading "..a9.name.." ("..m.."/"..#a5 ..")... ")local q=R(S,a9.name)if#q~=a9.info.size or i(q)~=a9.info.sum then error(a9.name.." arrived damaged or the server is still updating. Try again later.",0)end;r(c.."/"..a9.name,q)if not u(c.."/"..a9.name,a9.info.size,a9.info.sum)then error("Cannot save "..a9.name.." on the computer's drive.",0)end;print("ok")end;y("Installing...")fs.delete(d)fs.makeDir(d)local aa={}for E,a9 in ipairs(a5)do aa[#aa+1]=a9.name.." "..(a9.had and"1"or"0")end;r(e,table.concat(aa,"\n").."\n")local P,t=pcall(function()for E,a9 in ipairs(a5)do if a9.had then local ab=d.."/"..a9.name..".tmp"fs.copy(a9.target,ab)if fs.getSize(ab)~=fs.getSize(a9.target)then error("Cannot back up "..a9.name,0)end;fs.move(ab,d.."/"..a9.name)end end;for E,a9 in ipairs(a5)do local td=fs.getDir(a9.target)if td~=""and not fs.exists(td)then fs.makeDir(td)end;if fs.exists(a9.target)then fs.delete(a9.target)end;fs.copy(c.."/"..a9.name,a9.target)if not u(a9.target,a9.info.size,a9.info.sum)then error("Verification failed: "..a9.name,0)end end end)if not P then y("Update failed: "..tostring(t))local ac,M=L()if ac then y("The previous System software was put back.")else y("Could not put back everything:")for E,B in ipairs(M)do y(" "..B)end;y("Copies of the old files are in /"..d)end;return G()end;if fs.exists("/SlimeOS_Boot.lua")and not fs.isDir("/SlimeOS_Boot.lua")and not(n("/SlimeOS_Boot.lua")or""):find("/SlimeOS/SlimeOS.lua",1,true)then pcall(r,"/SlimeOS_Boot.lua",[===[local function a(b,c,d)term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])end;fs.delete(d)for _,ob in ipairs({".slimeos/System.pack.lua",".slimeos/Finder.pack.lua",".slimeos/lib"})do local op=fs.combine(h,ob)if fs.exists(op)then pcall(fs.delete,op)end end;local usp=fs.combine(h,"System Folder/Update Server")if not fs.exists(usp)or(n(usp)or""):find("YOUR_USER",1,true)then pcall(r,usp,S.."\n")end;fs.delete(e)fs.delete(c)y("")y("System updated to "..W.version.." (build "..W.build..").")y("The computer will restart now.")G()os.reboot()end;local P,t=pcall(_)if not P then print("")print(tostring(t))G()end
]====]

local BOOTLOADER = [====[
local function a(b,c,d)term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end
]====]

local STARTUP_STUB = [====[
-- SlimeOS floppy startup
shell.run("/SlimeOS_Boot.lua")

]====]

local function readFile(path)
  if not fs.exists(path) or fs.isDir(path) then return nil end
  local h = fs.open(path, "r")
  if not h then return nil end
  local data = h.readAll()
  h.close()
  return data
end

local function writeFile(path, data)
  local parent = fs.getDir(path)
  if parent ~= "" and not fs.exists(parent) then fs.makeDir(parent) end
  local h, err = fs.open(path, "w")
  if not h then error("Cannot write " .. path .. ": " .. tostring(err), 0) end
  local ok, writeErr = pcall(h.write, data)
  local closeOK, closeErr = pcall(h.close)
  if not ok then error("Write failed: " .. tostring(writeErr), 0) end
  if not closeOK then error("Close failed: " .. tostring(closeErr), 0) end
  if not fs.exists(path) or fs.getSize(path) ~= #data then
    error("File verification failed: " .. path, 0)
  end
end

local function backupName(path)
  local candidate = path .. ".slimeos-backup"
  local n = 1
  while fs.exists(candidate) do
    candidate = path .. ".slimeos-backup-" .. n
    n = n + 1
  end
  return candidate
end

local function uniqueTemp(path)
  local candidate = path
  local n = 1
  while fs.exists(candidate) do
    candidate = path .. "-" .. n
    n = n + 1
  end
  return candidate
end

-- Rollback journal ----------------------------------------------------------
-- Everything the installer is about to replace, create or move is recorded in
-- `txn` BEFORE it is touched. If any step fails, rollbackInstall() undoes the
-- journal in reverse order. Backups are never deleted by the installer.
local rollbackFailed = false

local function newTransaction()
  return { entries = {}, temps = {}, dirs = {}, verify = {} }
end

-- Write a staging file; it is registered first so a half-written file is cleaned up too.
local function stageTemp(txn, temp, data)
  txn.temps[#txn.temps + 1] = temp
  writeFile(temp, data)
end

local function makeDirTracked(txn, path)
  if fs.exists(path) then return end
  fs.makeDir(path)
  txn.dirs[#txn.dirs + 1] = path
end

-- Same behaviour as before (identical file: no backup; different file: moved
-- aside to *.slimeos-backup), plus a journal entry describing how to undo it.
-- `stub` is an obsolete placeholder that is simply replaced (no backup needed).
local function backupTracked(txn, path, expected, stub)
  local entry = { path = path, existed = fs.exists(path) }
  txn.entries[#txn.entries + 1] = entry
  if not entry.existed then return nil end
  local current = readFile(path)
  if current ~= nil and (current == expected or current == stub) then
    entry.data = current -- nothing worth a backup, but keep the content for rollback
    if current ~= expected then fs.delete(path) end
    return nil
  end
  local backup = backupName(path)
  fs.move(path, backup)
  entry.backup = backup -- set only after the move succeeded
  return backup
end

-- Back up, remove and replace `path` with the staged `temp` file.
local function replaceTracked(txn, path, temp, data)
  local backup = backupTracked(txn, path, data)
  if fs.exists(path) then fs.delete(path) end
  fs.move(temp, path)
  txn.verify[#txn.verify + 1] = { path, data }
  return backup
end

local function restoreEntry(entry)
  local path = entry.path
  if entry.backup then
    if not fs.exists(entry.backup) then error("backup copy is missing", 0) end
    if fs.exists(path) then fs.delete(path) end -- the new or half-written file
    fs.move(entry.backup, path)
    if not fs.exists(path) then error("file was not restored", 0) end
  elseif entry.data then
    if readFile(path) ~= entry.data then writeFile(path, entry.data) end
  elseif not entry.existed then
    -- Did not exist before, so whatever is here was created by this installer.
    if fs.exists(path) then fs.delete(path) end
  elseif not fs.exists(path) then
    error("file is missing", 0)
  end
end

local function manualHint(entry)
  local p = "/" .. entry.path
  if entry.backup then
    return "delete " .. p .. " if it exists, then: move \"/" .. entry.backup .. "\" \"" .. p .. "\""
  elseif entry.data then
    return p .. " must be restored (run the installer again to rewrite it)"
  elseif not entry.existed then
    return "delete " .. p .. " (created by the installer)"
  end
  return p .. " is missing and must be restored from your own copy"
end

-- Delete staging files that still exist. Returns the ones that could not be removed.
local function removeTemps(txn)
  local left = {}
  for _, temp in ipairs(txn.temps) do
    if fs.exists(temp) then
      pcall(fs.delete, temp)
      if fs.exists(temp) then left[#left + 1] = temp end
    end
  end
  txn.temps = {}
  return left
end

local function rollbackInstall(txn)
  local manual = {}
  for i = #txn.entries, 1, -1 do
    local entry = txn.entries[i]
    local ok, err = pcall(restoreEntry, entry)
    if not ok then manual[#manual + 1] = { entry = entry, err = tostring(err) } end
  end
  local leftovers = removeTemps(txn)
  -- Folders created by this run are removed only if they are empty (never recursive).
  for i = #txn.dirs, 1, -1 do
    local dir = txn.dirs[i]
    local okList, contents = pcall(fs.list, dir)
    if okList and type(contents) == "table" and #contents == 0 then pcall(fs.delete, dir) end
  end
  return manual, leftovers
end

local function isRunningFrom(mount)
  local running = shell.getRunningProgram() or ""
  running = fs.combine("", running)
  mount = fs.combine("", mount)
  return running == mount or running:sub(1, #mount + 1) == mount .. "/"
end

local function listTargetDrives()
  local result = {}
  for _, side in ipairs(peripheral.getNames()) do
    local okType, kind = pcall(peripheral.getType, side)
    if okType and kind == "drive" then
      local okData, hasData = pcall(disk.hasData, side)
      if okData and hasData then
        local okMount, mount = pcall(disk.getMountPath, side)
        if okMount and type(mount) == "string" and mount ~= "" and fs.exists(mount) and fs.isDir(mount) and not isRunningFrom(mount) then
          result[#result + 1] = { side = side, mount = fs.combine("", mount) }
        end
      end
    end
  end
  table.sort(result, function(a, b) return a.side < b.side end)
  return result
end

local function chooseDrive(drives)
  if #drives == 0 then error("Insert a formatted floppy in a disk drive, then run this installer again.", 0) end
  if #drives == 1 then return drives[1] end
  print("Several floppy drives found:")
  for i, d in ipairs(drives) do print(i .. ") " .. d.side .. "  (" .. d.mount .. ")") end
  write("Choose target drive number: ")
  local n = tonumber(read())
  if not n or not drives[n] then error("Invalid drive selection.", 0) end
  return drives[n]
end

local function removeInstallerAfterSuccess()
  local okPath, running = pcall(function() return shell.getRunningProgram() end)
  if not okPath or type(running) ~= "string" or running == "" then
    print("Installer could not determine its own path; it was left in place.")
    return false
  end
  local path = fs.combine("", running)
  local name = fs.getName(path):lower()
  if path == "" or name == "startup.lua" or name == "slimeos.lua" or name == "slimeos_boot.lua" then
    print("Installer safety check prevented self-removal.")
    return false
  end
  if not fs.exists(path) or fs.isDir(path) then
    print("Installer file was not found for cleanup.")
    return false
  end
  local okDelete, deleteErr = pcall(fs.delete, path)
  if okDelete and not fs.exists(path) then
    print("Installer removed: " .. path)
    return true
  end
  print("Could not remove installer: " .. tostring(deleteErr or "file still exists"))
  print("You may delete it manually; SlimeOS is installed.")
  return false
end

local function installInner(txn)
  if not fs or not peripheral or not disk or not shell then
    error("This installer must be run inside CC:Tweaked.", 0)
  end

  local target = chooseDrive(listTargetDrives())
  local mount = target.mount
  local systemPath = fs.combine(mount, "SlimeOS.lua")
  local systemFolder = fs.combine(mount, "System Folder")
  local packPath = fs.combine(systemFolder, "System")
  local tempSystem = uniqueTemp(fs.combine(mount, ".SlimeOS.new"))
  local tempPack = uniqueTemp(fs.combine(systemFolder, ".System.new"))

  if fs.exists(systemFolder) and not fs.isDir(systemFolder) then
    error("Cannot create System Folder: a file with that name already exists.", 0)
  end

  local needed = #SYSTEM_LOADER + #SYSTEM_PACK + #FINDER_PACK + #IMAGEWRITER + #UPDATER + 2048
  local free = fs.getFreeSpace(mount)
  if type(free) == "number" and free < needed then
    error("Not enough floppy space. Need about " .. needed .. " bytes; free: " .. free .. ". Use an empty floppy.", 0)
  end

  print("Installing SlimeOS System Disk to " .. mount .. "...")
  makeDirTracked(txn, systemFolder)

  -- Stage both boot files before replacing the old ones.
  stageTemp(txn, tempSystem, SYSTEM_LOADER)
  stageTemp(txn, tempPack, SYSTEM_PACK)

  local oldSystem = replaceTracked(txn, systemPath, tempSystem, SYSTEM_LOADER)
  local oldPack = replaceTracked(txn, packPath, tempPack, SYSTEM_PACK)

  -- Verify exact content, not only file sizes.
  if readFile(systemPath) ~= SYSTEM_LOADER then
    error("System loader verification failed.", 0)
  end
  if readFile(packPath) ~= SYSTEM_PACK then
    error("System package verification failed.", 0)
  end

  local finderPath = fs.combine(systemFolder, "Finder")
  local tempFinder = uniqueTemp(fs.combine(systemFolder, ".Finder.new"))
  stageTemp(txn, tempFinder, FINDER_PACK)
  local oldFinder = replaceTracked(txn, finderPath, tempFinder, FINDER_PACK)
  if readFile(finderPath) ~= FINDER_PACK then
    error("Finder verification failed.", 0)
  end

  -- System Update: the program behind the "System Update..." menu item.
  local updaterPath = fs.combine(systemFolder, "System Update")
  local tempUpdater = uniqueTemp(fs.combine(systemFolder, ".System Update.new"))
  stageTemp(txn, tempUpdater, UPDATER)
  local oldUpdater = replaceTracked(txn, updaterPath, tempUpdater, UPDATER)
  if readFile(updaterPath) ~= UPDATER then
    error("System Update verification failed.", 0)
  end

  for name, id in pairs({
    ["Note Pad File"] = "notepad",
    ["Clipboard File"] = "clipboard", ["Scrapbook File"] = "scrapbook",
  }) do
    local path = fs.combine(systemFolder, name)
    -- These files may hold user data: never touch one that already exists.
    if not fs.exists(path) then
      -- Write to a temporary file first so a failed write leaves no partial file.
      local temp = uniqueTemp(fs.combine(systemFolder, "." .. name .. ".new"))
      local content = "--builtin:" .. id .. "\n"
      -- Journal first: it did not exist, so rollback removes only what we created here.
      txn.entries[#txn.entries + 1] = { path = path, existed = false }
      local written, writeErr = pcall(function()
        stageTemp(txn, temp, content)
        fs.move(temp, path)
      end)
      if not written then
        pcall(fs.delete, temp)
        error("Cannot install " .. name .. ": " .. tostring(writeErr), 0)
      end
      txn.verify[#txn.verify + 1] = { path, content }
    elseif fs.isDir(path) then
      print("Warning: " .. name .. " is a folder; it was left unchanged.")
    end
  end

  local driverPath = fs.combine(systemFolder, "Imagewriter")
  -- A stub from an earlier install is replaced; an edited driver is backed up.
  -- The old file is moved to a backup first, so a failed write is rolled back.
  local oldDriver = backupTracked(txn, driverPath, IMAGEWRITER, "--builtin:imagewriter\n")
  writeFile(driverPath, IMAGEWRITER)
  txn.verify[#txn.verify + 1] = { driverPath, IMAGEWRITER }

  local bootPath, startupPath = "SlimeOS_Boot.lua", "startup.lua"
  local tempBoot = uniqueTemp(".SlimeOS_Boot.new")
  local tempStartup = uniqueTemp(".startup.lua.slimeos-new")
  stageTemp(txn, tempBoot, BOOTLOADER)
  stageTemp(txn, tempStartup, STARTUP_STUB)
  local oldBoot = replaceTracked(txn, bootPath, tempBoot, BOOTLOADER)
  local oldStartup = replaceTracked(txn, startupPath, tempStartup, STARTUP_STUB)

  if readFile(bootPath) ~= BOOTLOADER then error("Internal bootloader verification failed.", 0) end
  if readFile(startupPath) ~= STARTUP_STUB then error("Startup verification failed.", 0) end

  -- Final check of EVERY installed component. Any mismatch aborts and rolls back;
  -- nothing below this point is allowed to fail the installation.
  for _, check in ipairs(txn.verify) do
    if readFile(check[1]) ~= check[2] then
      error("Final verification failed: " .. check[1], 0)
    end
  end

  -- Cleanup of the old layout runs only now that everything is verified.
  -- Failures here are harmless, so they are reported but never fatal.
  local okCleanup, cleanupErr = pcall(function()
    -- Remove the empty Applications folder left by earlier installs.
    local oldApps = fs.combine(mount, "Applications")
    if fs.isDir(oldApps) then
      if #fs.list(oldApps) == 0 then
        fs.delete(oldApps)
      else
        print("Applications/ contains your files, so it was kept.")
      end
    end

    -- Retire the old hidden package location only after the new System file verifies.
    local legacyDir = fs.combine(mount, ".slimeos")
    local legacyPack = fs.combine(legacyDir, "System.pack.lua")
    if fs.exists(legacyPack) and not fs.isDir(legacyPack) then
      local legacyData = readFile(legacyPack)
      if legacyData == SYSTEM_PACK then
        fs.delete(legacyPack)
      else
        local legacyBackup = backupName(legacyPack)
        fs.move(legacyPack, legacyBackup)
        print("Previous hidden System package kept as " .. legacyBackup)
      end
    end
    if fs.exists(legacyDir) and fs.isDir(legacyDir) then
      local okList, contents = pcall(fs.list, legacyDir)
      if okList and type(contents) == "table" and #contents == 0 then
        pcall(fs.delete, legacyDir)
      end
    end
  end)
  if not okCleanup then
    print("Note: old-layout cleanup was skipped: " .. tostring(cleanupErr))
  end

  -- Give the disk a recognizable Macintosh-style volume name when supported.
  if type(disk.setLabel) == "function" then
    pcall(disk.setLabel, target.side, "SlimeOS System Disk")
  end

  print("")
  print("SlimeOS System Disk installed successfully.")
  print("System Folder/")
  print("  System, Finder, System Update, Imagewriter")
  print("  Note Pad File, Clipboard File, Scrapbook File")
  print("SlimeOS.lua   (startup loader; hidden by Finder)")
  print("")
  print("The computer keeps user data on its internal drive.")
  print("Keep this disk inserted when starting the computer.")
  if oldSystem then print("Previous disk loader saved as " .. oldSystem) end
  if oldFinder then print("Previous Finder saved as " .. oldFinder) end
  if oldUpdater then print("Previous System Update saved as " .. oldUpdater) end
  if oldPack then print("Previous System package saved as " .. oldPack) end
  if oldDriver then print("Previous Imagewriter saved as " .. oldDriver) end
  if oldBoot then print("Old boot loader backup: " .. oldBoot) end
  if oldStartup then print("Old startup backup: " .. oldStartup) end
  print("Existing user files on the floppy were left untouched.")

  -- Self-delete is deliberately last: on any earlier failure, the installer remains.
  removeInstallerAfterSuccess()
end

local function install()
  local txn = newTransaction()
  local ok, err = pcall(installInner, txn)
  if ok then
    -- Success: staging files are normally gone already; sweep any that remain.
    -- Backups of replaced files are intentionally kept (see the messages above).
    for _, temp in ipairs(removeTemps(txn)) do
      print("Note: temporary file could not be removed: /" .. temp)
    end
    return
  end

  if #txn.entries > 0 or #txn.temps > 0 or #txn.dirs > 0 then
    printError("Installation failed. Restoring previous files...")
    local manual, leftovers = rollbackInstall(txn)
    if #manual == 0 then
      print("Rollback complete: previous files were restored.")
    else
      rollbackFailed = true
      printError("ROLLBACK FAILED. Restore these files manually:")
      for _, item in ipairs(manual) do
        printError(" - " .. manualHint(item.entry) .. "  (" .. item.err .. ")")
      end
      print("Files named *.slimeos-backup* hold your previous versions. Do not delete them.")
      print("If the floppy was removed, insert it again before restoring.")
    end
    for _, temp in ipairs(leftovers) do
      print("Note: temporary file could not be removed: /" .. temp)
    end
  end
  error(err, 0)
end

local ok, err = pcall(install)
if not ok then
  printError(tostring(err))
  if not rollbackFailed then
    print("No existing computer files were intentionally deleted.")
  end
end

-- Restart into SlimeOS after a successful install.
if ok then
  print("")
  for seconds = 5, 1, -1 do
    print("Restarting in " .. seconds .. "...")
    sleep(1)
  end
  os.reboot()
end
