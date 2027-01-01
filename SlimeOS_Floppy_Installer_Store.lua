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
{".slimeos/lib/apps/settings.lua", 8237, 1865802982, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20347, 56058741, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 1970, 120039330, [==[hVVNbxshEP0raM9WpDRqqx72kNppFVVJrTqJqhwqYRjL1BgQsN5so/z3zsIusM1W8cHiDe/x8WaGlZpRSWj9/Cx4XVFjJFQLSbcg64oQUi2e6neLtr5YCA9HhzTKPPK2uvHVwsMTgssekLu9cGSpj6bxYKuXxbMDU3vbAA6Dxu3BSs0Oo2wz4kTwgh0EuEQY8UhgpXw50eIlWJrBcSOp1zZNHxsn0vxND8ha0g4yg2nlrZZpjQjJmiqQicThJFg+4CrCs7OzfIfONYZTD+kSnUPjyH0IlkylPRjKR94tQtyN55WYpWardfYrBWbMteA8tSklPyKcnGzfeK5ble3HpK0wEEgvSOsLYCfK/H9BFErgPZbAh2kJaANpre9hrAC4GybGXYGLdKirMB5YrrBVQRv3HayANuycuDjfbz3ha8kxe6ViiPxH4+gp5ySMD9DV1a9NUvRHLUqGN0YKVmRylQNRukpS5CYdlYKmCrmhByCXMTLDFWqnR+pX8OQ64Lj69byh2F5bmrtgjUn8HPBA9pa6/VyFYPM4KJrHZX9boaoJjUo5YeIV5CzbWKFSftcRDLQ4NXMQ+A0s10QE8cpXORchnKoyVtFYlX0dhao8P39dlo3iydL7MI5rPxaVcZp/oFh+0pZNOtTPJGTadMV7gSA9Fv040pfzdENdrqR1BFHwkAVS5NLA/kALikRsQiBmIiov519Z3YaFUpvrliwxsNXU8mzpSUCbLX1AFC39+NrSSO3/sWLxnRyX3nbkOsDh/DuhePGiljJFj1DIbgN8W1Y+pChbBfi2zIk/pWwT4NuyA04Vsm8B/iMb7XMGmKAyO7iJgfjBvEATP01NZBKoakxuK4T4VcgP5dH4Ljbv2Bp9hNzFfsafBd9YRehf]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 2175, 1037301614, [==[lVZdb+o2GP4rEdIkZzMe0IOOpmKkFko7adtNz7SLqkNO7BALY0eOIeQg+tvnj4QEul3soiTv9/M+72unQqVERAQmGCEkvJDtZWq4klEKKGQwi3kW0RmLTM5kpJnZaxmxiEl67wzz7MqQeUMjUC+ErOtE4NM5UzpaczyC42lEVdSYDnjy95rfW5e39eEdp0ooXSKjHgU3YH2IuywXbBuQx00VF5a/Kz0YDTpHiU+UGGJ/1T4RbCF4un0tGKN4hKawVHtJf2MHJvAUpsQmsqXkFk9gRYQoSME0Hvv3hcPSIkprIs/nCwaJfOiSCVKDBg04jaGrMEKT6Tl+k8ihQF0JizOydk9ML5FQhII4QFc4QZoR+o1Y4IA4+lXg2LFXQBpxGRWE6xKo2JJo7QXGg9tGB87Z6rteW02HptVcuu4rfOt9xYoL1spsV5h6pQRl+ndCL+q9Fr/K0lhnpl8tCAvDIw88vBXv2O9E+3dvKcxZuv2rrQ9iiUpyYCC+IejWLVDFKW4YvnTgltLUBQOcxh94IPe7JLTF6Wwc+ef8l/D8YfyBR1EPH+pNv11wn6tn9qz0Mt+Gf1qYS6+9bkKLzf4mqNLcsGbcMOS67X/DzGtdGrbz+cs2+ERZuX3ctPUE3+R2snsGnX616eOAFZedZ5Xbkk7VOSWCpFuYEH2T71mT2qlvPQ03gv1bbW/oe1sdSVMmzZVKZVnntHFFUqHKXqBmFAq1UZ2m2OtCsHN3zCt82pEj/gozQcr8T2m4sJeLF77xnZ2j5AKWxbZ9Phg8HI+6I1wh4U5Gu08UGxXm2o68Oz2x3Zlpe7OlYEdMjjKhlAb0J3uiYziCFbJgridXoZIZHw9o/Ckn/j95Cka2bvXdfWBHahFvQTx0BtvWfBIWuRFx5xE6O8IaF/ZFALvdvMiZJgJlXFI4aBIPYh+LjxGxC1uHX1TYu+0PZVijtBxYJvt3vA+KbrAmjBXge1P6Ad+wXOOH+cgn7HUVMrsTJ5WxlZpuenPtWrI8Te4bWxiztdlbRxsvAXf5tqer25VHfPfjw8+e20ZzbCjp2oSDhJsBfITfXavjSdzgOQY8jfQ5Kie66IddzcJu3NWl1yOqIJKJsB4LuIRPcNVw9Axf8AJVwwlcoHw4aQD7G+l5dvfFlXmZ2Y9oC2vl+ARPH9iblvPxXXz1WSaiDN9sipdD+/lxYhvmegLLGZ564WmOJ+Flhl+G4/9M83UInoZf/Jb2ltz9z9AucDsCo/esvzIp3EB3HiWs/gE=]==]},
{".slimeos/lib/vfs.lua", 9256, 709054239, [==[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]==]},
{".slimeos/lib/wm.lua", 7575, 2180189481, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4890, 3511426605, [==[lVjrb9s2EP/uv4LQvtidovkRN+lWFdgDA/qhXYAE2IcgCGiJjrVIoiJSdbMg/dt3D1KiZW/ACgQVj3fHe/zuePTZmfhYW9VuZaaE0V2dG1HUwu5g1RRtYYXeik8yE39ci3exqGSuxLbVlai1VWJT6uyRPs0EPmUprmKxr2KRF7LUD7H4sjUiFUmSTCZnZ0LXiph/FC9FbWzbVaq2sWgKm+3EPEmW5yChSyDHwhbZoxFWi70EIzZqq1slCvvqzrkGtS8TkZXAJuAfrF6inbRRvLiMk+X69TWeCFDfidHueZycv8Yv0dfnUjc7sAhoS5SIFySz019U28uEXO96vUaVKrOeZ1Og3gvQu0bFtFwucRkviV03qg7NaJsofhsnK2Ln5WIF/GDBQLgkBWxTVmqjRgqI4VDBah1qwBNCeVmWofxyfii/HhswHytcDQoBAbU9GaR1H6S81c3g9UYalUPCo/jSB4rzMR+0mqzVYGSYLozjgvXZ50aNkgl4SRYcY4Ug7ndNLVt1AIWNZJwE0sOmLFU7uLNRZcmGXVI+abl2q2xXVIrT7dP71CljC12ztGMAsKzXoQCk4228Yk9aaXZjW2Gf4dMH6hwlFn2kHELI2aqxz2MFmFDS4J1fo4mLkDJ3mBpIQ9aHc5d8ro/afde4g7ZlZxUnECXckpHDoch08zxEuSmL+oEZVigQrJdOoJHGqiOB5Ujg3YCRVtWyUqeQd+ErKiAuFw7EKAoth9NMogVA+D5gBaPeovSYvqBwLE9uXfAWpeQv7ginlRPn/9S+HpS3ADCJpocII9EAYRcMsPiQwUHO7Dqb6319gHBvlFsuewU95C/icxT3TfdBNqiAWmSazJexK9k0WcRUn0C8iLkpw+fl68QJmjpHQa8HWzpkNhYlpJ82Ytx0u9uuzqie8KqY1rOJcEoaJR+hyFNxlZTqiyqnsw9zIUH1VeL2psBcbHtOuMXqiRANSJdTR0yaUj5/Bs2xqG8Xd7FYvenV/XCVVPLrm/p2dYe7y7sZNpZ8gn94f6Go4etOdLUtSrrRdrK/p2I6EsoANmtoC7AvJFxllWrHzrVdPTXqKRZFTKIqh8P2u6KEi1c93RZ3ItdgO0vxZZi6ndvzO9gBP5mMEQCbnBbvtA/yrTYJoecGrZiSyJt5Ml/P7jDybMIrCrTKdi2KoruCo88HzvA4byZIFd9DvreyNCqIT+8ZJJuCPMVKHbKnnkDy+haJd5QltBmpuh0SmqZzDiEbw6awglrvQQF4k+HQ4TKNAGKVLgz7s4D0XkwBsm4BxySL2QntA3+KCiZDahazPvU06UA4BUDfgJfgvyaAiUrjFOMnFKRkumo6vI7wEMDAdnscnM967+ODiu7jGseuopFFa6bXg8kvrzMGAgYMEs/2m1KpZoprTmWYstqB1jHNk5XzgsOYt/LhAR1JXQYPTIMs1HY6ZA1cxoQrqBSKN67TNCJERx5qrqiBz2NOQe04jO7Z4oMdDHRR/kSB3lMR7oEMxdN2yvmiwLThvEp3Rt1TX+lPPXJEkAdF/QmnvoEIycOkUKtZzCE5MF9SVohsYUjZyFZInzvMc4yFCCMpVnZhjdiDFYA+Ho/ZLQWxT9NFX21EWt29TyHvVfKg7HXxt5rOzhYOz31RRDiURj5j6Gawxx7+RwjQaY5A6D/G7TR/1/Txgq1exLeMIGAjK3F66608DvWps/guiMaaHHk2FspgqjxixkvkmPVRPYduIIbSFIgm4bFvpISIqMWrCQRwojENPnaguAJ6DiO9VWNNyH06HTS4HJnP1CP788I8HvHyOHKa+Z7GiSMRpp64lOCSIXACblWt8AGDFxNDHADmS9wI02WZUrkZ30Y7rR+neoP64ZGn7E7ncAOG/Vu3BUBA4huC+W6ZjfsC5m3qWWbf0shrjo4b7qE4YsrxTuGdOOv7CQw9XYnTgZWbUiWQs8f+BOKcMRqYD7rIt5TAOQoaOeFw7KxghV1NKlkcen3sNCV1EGCKCz5oo6xV0qo/qRNEsMZHHaSCGPxrN4KLf1u0Fe77V4HngZcwUCsYnT5aVd3o34oW2bjOxiw3+gbfCMhAj4VDDhr/ewZaHTLA7fMLIhc+3QR/uJ93MFln4A6aEpHdzUgFz9l+n1eHHEbZX8ui2WjZ5jfqqz2thyqi54s8BZgcBOltymHFC6RKAsLkcBlCBVpyD80MoI9A+Q7YuVWbSajXMQNWAo73LDWqMJJyFY9/gY0/0/vZWwSrSfAdmnZ01If5yWMkdkVGplcznQWnblpouTf6d3pr08khZTJaHwcHL1+YKbDXD7ZQnez5F57QInrRe3NCvazMNxu8InWZCwMMMKluYMIQhaHZDLf4Ic2tCATtDnbCaZyuWigLCNgWLmRoTjPvLGrCyR4/Jvxf6BL9RjTr50b+yYhn/399C4x9JOt8w6UTndqhn7oOATKTfwA=]==]},
{"SlimeOS.lua", 74474, 2789725008, [==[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]==]},
{".slimeos/lib/startmenu.lua", 802, 2004353906, [==[jZE9b4MwEIZ3fsUpEygGlaRTpcxdK3XtYuDAVoyNbFPCv+/ZoYQ0GSohBPf1vvecMjVX4PHiGbRSKThBURRJnsOnkj1Cj3oEqcELhA/FvdRjD87PChOLfrQa2lHXXhqdXhjMDCYGgoH02Dv6Mt9oGaDmlcImS4DmrlOUMec36CzOV5VJegEclOyEB28GwKZD4LqhYMPtGSrjveljOIlm7yRro4x1RaV4fV7/JkFOSDcsuFQ7b6XuCotDuvsqj+WOBmRrQ1R/t3x+GNEaC5KFxQIPOXBpXRr3zKAxCdA+AaU1EzGc95Iiso0gCodDAKgptDjZlyxU/nXz+hLc5If/+AFUDsPEq67RJLuAjrayW04YT0mqCDDjTU4neUtXHWVDTUivGEcE2ngreuton3TEktCSLkLbg2xGrRtFg79njDDoIS5tx8hStoF1WPIRZoi9ubFKy4DqmG0bUDfJ9bUefC/y8gHz8f7o0Tp7YjCM+gE=]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 14125, 3126882886, [==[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]==]},
{".slimeos/lib/finderutil.lua", 5593, 2082030138, [==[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]==]},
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
