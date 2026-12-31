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
local totalLibs=aF
local function aG(aD)if not aD or type(aD[4])~="string"then return nil,"Missing packed system component"end;local aH=aD[4]aD[4]=nil;local ak=J(h(aH))aH=nil;if#ak~=aD[2]or ah(ak)~=aD[3]then return nil,"Checksum mismatch: "..aD[1]end;return ak end
local aI=ai.loadfile or as;local aJ
aJ=function(aK,aL,am)
local aM=tostring(aK):gsub("^/+","")
local aN=aM:find("%.slimeos/lib/")
local aO=aN and aM:sub(aN)or nil
local aD=aO and aE[aO]
if aD and aD[4]then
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
ai.loadfile=aI;ax=nil;aE=nil;aJ=nil
if type(collectgarbage)=="function"then collectgarbage("collect")end
end
return an
end
return as(aK,aL,am)
end
local aQ=aE["SlimeOS.lua"]local aR,aS=aG(aQ)if not aR then error(aS,0)end;local aT,aU=aj(aR,aq,ai)aR=nil;aE["SlimeOS.lua"]=nil;if not aT then error(aU,0)end;ai.loadfile=aJ;local aV,aW=xpcall(aT,debug.traceback)ai.loadfile=aI;if not aV then error(aW,0)end
]====]

local SYSTEM_PACK = [====[
-- SlimeOS System Release 2.0 build 107
return {
{".slimeos/lib/apps/calculator.lua", 7497, 3070726653, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/clock.lua", 9459, 836146280, [==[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]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/scrapbook.lua", 3911, 3184642114, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 10192, 230393456, [==[xRprc9pI8rt+xRRXWyUlMjECbMcXbxW2sU3FBgqTsCnH5RIgjNZCUukB5pLcb7/unhlpJMD25T7cbuJImn5Nv6fHXjCxPTY22cRkU5M5JpuxE1atVjWPVmapP0ncwGdB6Pgj2/NCO3Qi3dDcGZtVZ8EkjfXKSn5/CN3JkxNVDJbMHZ9FTpJGPnP8qaA2MtkVkF/Yyby6cH29fgRcqyvDzD/V6NOc7bGaIbBC23OSxAHEH9ok8IIorq7mbgKyijfPfZwnl5G9zr48qi9jz548mRI1cqbZShDZ/mNOZ+14XrBSyC6cDO0xchw/W5qsbb/I/tRLHYVjmmOGaRR6+drCfnT8xM7eQ9d/yhGjYOWb2q+y9sfuo56YLDWkThP25wmrHzDbn7IUn2tNRc8ZnmePHU+/MNmzyUAhLmx9/Cj1CusnbFyd2oldzUzITk4ATLs4TpznROdoAIh8Kvo7o8KCCB6YUck+K3vGxYIFkJkkxd6zOpGrwP/VKhpeMu3aCye+c6f3rxDlliSqWzYbr+xkMndi3C+wAbqDYGVoM8B3hYaZ6zM3tN0o1oVXGWwaCELPoA4LpNR1l9yP/SFpsHfMEkBgIABbAxi57MwLgihD+JAxhfDgDE8KKj6jbxgcioYj9LnK3X3FzHHUDasKIcff1Ai9gVK82NkgzFjF3AEOOpR/S7qczIMgdnR3amibHoIOMq7G9tLROZFZdRI5duKMXH8arPQf2hM8ANxmZjC1xE08jOVKlk3g43OWFexnvWYWdAt+AtodoXYtA/ReM0xtjaYyNTTFyNTm8M+VqUH6GOH3I3rERFMDmMiJ3X/ZY+I5s0FBphYnNk8nv0wt8M8jG+nIreugswsZIhhzsHZxvHKnyVyHRHVxPHcw3nV07JnreSgu/EFIcu2tulZyFPlGHs/CF4iSxSnBbvHJeokc+YHwbdQ04B0VPRk+/wHuDL5UIwey0GusfQGBCqyVnXgqvdhCj69rW7JHkf20OgXlDefpYizB0EAg/IGJe0D3Qf9Q9lfPNviW/QlfFoiV28ADISmIjivFbFtCVHNBrYECFYg1kfd5r9tWBCjWFCSaBdSmdRr/s3E+nbBGbpjc+ZsF709yr1csl9vqD9ag1ddthXZQtQIWOlJ18vGtKuEJAyPnzIOgLoUOsi9Fz4oCGFisqK7LTOrZ0SNGYRYLEisIZfKGViDwEQaFBRExdDga9RfbILmxTVkPAWGNMUCrqO1nLJaWeAQbHHJSkME8SHgiga2Mzd4FlCCTlIiXZ9wMDxfko1BG2E9CMvqwxjUQV7x84vJQ7HPqLlp1DQQBCINP4L4nUmRfKQTWB9kS3bn3eaWhfWzUGlFK/ikzeqOwNaGiXKdcYX/KpLFGFdWsrZqrN9UN8Lqoqmcts0ndyKXvTNH9iVTtY+7+NU2Ih2TeURXmwMLfIAy3CNZQBZjb3qxQRXYHkuCFuUonUQgXyTZQmH1D8fJf/Hlv7+6Ohe6z442D5wcPi7AOXCepB6XkAWLI8QztpjNk1+7E8SFpaGdBuI4w6QOgAYnXarCPzWbt3FlqWt+JFm4cY6F1YzZ3Ime8ZtAx+Qk2pzNoNVkAZp2jWSDlBCDbGl0ixkZ8nNiu7/qPzAYdhWsNIJM5kImDWbKyI+7mdhwHExdkm4KrTdIFtpxU2CGVOTHTQXGYTjlGxSAmU8f2NGiQcE0usZWbzIM0AaeJk8ilMIfs4k+8dIoyyGXolV3BAdFp47EGRNOYEkgIOWkRTN0Z/uvQtsJ07LnxHCLXRdLjFFNNjB9Jgybu4wOYI4auHHrp0AW5aa+5dASDooeo0ESoKMYvq3mwKO7EjbUZ+D2wdAhnGoDKiOPfziTBLwg+C/AMgFubBP7UxR3Fx5o2hCV7HCwd2gu3qx8kICoXAQ0Q5lYVSzE4FpyuHKEw4AvqtZXtRMge2hE/cfGgE0TEr7zNKvC/arPb3sVw1Bq0WeeW9Qe9r53z9jmrtG7hHVL2qDO86n0ZMoAYtLrDb6x3wVrdb+xzp3tusvZf/UH79pb1Blrnpn/dacO3Tvfs+st5p3vJTgGv2wPn7YALA9FhjyFDQarTvkViN+3B2RW8tk47153hN1O76Ay7SPOiN2At1m8Nhp2zL9etAet/GfR7t21gfw5ku53uxQC4tG/a3WEVuMI31v4KL+z2qnV9jay01heQfoDysbNe/9ugc3k1ZFe96/M2fDxtg2St0+s2ZwWbOrtudW5Mdt66aV22CasHVAYagnHp2OiqjZ+QXwv+nA07vS5u46zXHQ7g1YRdDoYZ6qhz2zZZa9C5RYVcDHo3pobqBIweEQG8bptTQVWzgkUABN+/3LYzguy83boGWreIjFuUwFXt/l7krNhehB742gOkqKc0pBPuD8usmw2zaR5Ad/qjYdbMA/jQxJcafbf4isW/mzV8qcMLrlocB4HqsLJ5kCzlLH1ZM5eWuayby4a5bJrLg6wK4/IDFhOUagNMEqZWWhH/F+96TkDqvOMBH6fU+SAb75w4VjBRHNIogiz1MAlSPwEYlfJdkcK99tIilrwCLarIhS9QBXjVyct7DLGHpwROJM738mQuMWr5oVHlSyfHEtrdP0of3tfuyapLG0+yJ4zmEHyDS7AO8ifwKuLpJWQza6xsc2xoom7bVU7hTyj29IRUimaDfOrYi9+1B1TaMsRJWT93tfsq3xOVYJUtkMA+TBbt10lZr5Da5224EjLOQxi4foJWKoUQyo87FmDQzjnPsPmmsnm+kolFIJKQJHyn4t+XMGkf2X+q9uD1biv9zMmDxSLwOYmHWs71VTVvw7fegC91y9vEAnMaIhTI7dB/CQ/DibD3tTEAPRXGCEq/DN3Lg58u6Bh+lKULJPtwkGlN8Dkgryt8gsD590mOQN2tQjN7xFiWrX6BgPVmAtZ2AvU3E2hsJ9B4M4Gj7QSab9fBgXJUEZYyhV2RbDkvQfaocXsrvljyHZZxfp+5oeJ5ZU/by+RkEpridjeDN1DNQHB3IgHKbZvlfW6ZY+HY+izwkyjw+rYPBa84uZ7wpYcQ13aOrTNqOO04hWzzdJomCTRq8rxt5DUsH6lOoHNLCJomL5SWQj4NqOfpiIawekgzvzQqTEvhK52g3uG0IZ+bhviDhg/FWemO0eCLA1VlKiWjd+csr6grZZAn9Mv6YuH1YV427W9YdAFAB+ldA76twHzol98aHMpbA1ySg0ArHwTWtw4C/z/DvwTO/3U6aabwVCsco70lcHSqnrMkX81HT1Y2eqr/V3Mzi8ZmKZjwGmkecx/yli9OzxRXPURXFWI0wTghzb74treIEeK5HDbxZpfLJcWR2tfAe3VnUiMHv6kRwKucpXBQjBhF58uDxG0hb5VGZ7V9FGAEZ5l+qw+d/8sDNJ5etg7d4aQrrlzEhF5cgCmdHPZDJsN+hkGzg9FyL2c8uosT30K8uRRThpLL4PQ+e8QrFMQqHQZCSLdgQqic+LNOPxv0s0k/D+6N4sUQntv9xyomZN03JGX1cuYzHMTgiH+ZDaK2mmczUHbG12ckZmh7e6wPkrtY/cbo2IzS0sa9WfCsj0HWMd5FQWyP55kHFT8XqaOmMQPROo6JxnQhiUrHJUxwhI5ZerwSSzKCTRaZfDQ5DhIadp1wcPGQ4Zh8NIlMxEPGiYZyGDQR/sDBIfyD5ChVKH6SJa4Q3kOeX/SIwi8kflA/AFVHXPpInKxipVOu7GQbonsKjX1OQ84vOY39Io3RnCkl+jLihxJRVLJZI5htGXjpwmGx506dSEMDcRsf0Ai4mLg+GUY5Oi+zqCilSpmz9kXOysaSJoMOguG0kLLXIeg3VPhkEFhV9yr8+bUkxm83c1nQo/BIh6g7MEdzbreGYKlYLhvJCpMROpEEPAgdUiUhN19F3ld5k0UVGmBY0gXtjlxJunND5BTpWmUu5FwM8IXxt9g+k2Odb6J8Q15oT+AVpWLq2QE4+OCqcB4O4WiBv2nAOeX2SnnOr/gf7Nw36FIfzMGw49wCHIdKmhdX+QReqEApj0pwu91eF6G2DuUL9g5YhKJnGtKDe094ZRljySDvjp7JvSPQZ34HRfDCyTt+7NDcj/Xx7MmLEqTVPB3h2Y23k1/d2MUORr1BjsTNOlbB799/ftgmewkUr78+/Pz+fRuoohIJjpV57+febqX8Rt87Rj1ytVnFXldtjGVfLCXCNFrf3QmDIwKzz7ua3tHc0Dbyt4UySbe3uFk2HL/g2i+GmHRkVYV4lYsqj71gVTE3c0gB9iOHndlxsg0WXGzqxE+QizPvOuTehd6bje/CQueMF2IR1Zz6xqWtdMUj2OmK0nD5wj9XmoTlkmI+Xanaw7u3t6iOm0nVmLgE82fBX5JNiLdfdfR9/vkTjzSr4Pu0RLJXzrlWdjvpyrcX2Ptv/N5Jeb/39DsuZ2mcBItKiRNYh+gcx+lYF9fBtGRk0VpEqFGfjIPzS7pZxW7od+9TJ8EitCdJfqWaHSTEzSodJ7I7T13Co86PEKxuqGcNCkEVhl/FfdwRsSEPm1KwyotPWM1uBkMeV8RqMynAev7bI6W8BjaO4LAvvl5DDND8T2mZlULhVKnno3ONVJVJBMQ2Z1XebMAhD9vdH2zlYlJZsV8qRex2VC3w8rW/9c6zZvFWCGuUikNwh/lV76Fye9oQ0pR/g65g+CB2VMMbrCS773pMvY8UUVUeb2j/AQ==]==]},
{".slimeos/lib/apps/slimepaint.lua", 52974, 1451651352, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 17647, 1181619011, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 1826, 1248163052, [==[hVVNi9swEP0rwmcT2C5t6cGHNNmWUNiGencpPRRka0LUKJKw5HjdZf97x5ItKV2H5BD0Ru/pY+ZpLFRNBaHFywtnRUa1FpDlglYgiowQkuXPxbu8K25zbuFokEZri7xKtTbLLTwjWA6APOy5ISt11K2FJnvNXwzowjYt4NBpaqHqw6RZORCmqKjDDI5bQa1q4rSStlEiMDwkWypBBBKDE6/BTKS1h4vFIjBMb1rNqIWJU/YGL0UeXTBlSmVBUzbx7hHibiyuVDdUV0qF65QhMHPxBoylTUjXDw/PTrZvLVOdDMshJmsMONIr0obi7Hhamy+IXHneY3k+nJdHaQhrfXdjCcDMODHtCoyHQ9258cgySVoldH7fMRXQuZ0DF+eHrc/4SjC0QKoYIxc0hp5iTdz4AH2R/S6DYjhqYgjWasHrpJLrGPDSdZAiN+i43KlJ8hUs2TjsFZv5JKGdKxp9u8XCfHZ4JNuGmv0FuxtI7G5izjoe13c0KsQZkyyHwAxbN1yGmm09GGl+auYg8AfqWGcP/JXvYn5dODjNO2Ny2uAN57Sbm7dWayULKX10Y7/2r6TapwsNIbaQVRsO9TMIa6X7pAcgCA1gGHv6ap6uqYnu2HrgBU9RIHi0BnoeU5AUonQBXwmvXM5dwuxV5xYKT1d1ZIWBStGGxZSeOHQxpU+IfEo/vk2ppw7/6FjsfdPSVU82Do7n33HJID6KVCbpERLZvYPXZWlzRNnawesyw/+mstLB67IDTiWybw7+J5vSZzTUnIqYwdIH/AfqFpP46TyJtQAqWx2fFULs9LH5HbXt/eOdnsYQIQ/+PeOvAds2ktB/]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEGK+OvPiC8+i/XOTjpbS3slmeu1EGnhk2z4yuxN1RlQ66aRGCnHfegO2sSCPrtRu1draxd5Yp6OtaBuXZGHLd8T0sbIt+xyY2cy8n31vJyx5G0gDQZvhwGd/YP5vYiYUiHK3VRnXLAA+kaHTL0FbDcWjnC4Vq//J/wU=]==]},
{".slimeos/lib/system.lua", 2159, 1185149454, [==[lVbbbuM2EP0VwUABaktzbWeNLRDTQGLnUqDbl2zRhyA1KJGyCNOkQNG3NZxv3yElWbLTPvQhljjXM2dmqCiTMhUxnFBCiAqHbKNTJ42OUsSxwFkss4hPRORyoSMr3MbqSERC81uvmGYXiiwo6gMPhyrqIlH0eMqMjRaSDvBwHHET1aotHf2zkLdg8rrYvtHUKGNL4sy9kg4ttnEb5YxtifK4zuLd8jdje4Nea6jpkTPH4NdsEiVmSqarl0IITgdkjEuz0fwPsRWKjnHKIBCk0is6wjumVMEKYekwvM88lgZRemD6dDpj0CS4zoViB1SjQcch9hkGZDQ+xa+aeBSkTQE4I9AHYjqBlGEcxRV0QxNiBePfGQBHzNNvKo49ewXmkdRRwaQtkYmBRNAXlPauC+15Y5C3tTaSFk0jOVfdFYTSG4FYF+7waBQX9hvjohFvrPpdlw6shX2BpJA2IK3qfi3eaJiB5u8WKMtFuvq7yYdiTUq2FSi+IuTarKJGclozekbsh9AdCoEkj99pT2/WSVWG5JNhFJ7T36rnL8N3Oog6+Ein281Ah1gddWChE/na/cOAnGvtVFOVWM9rQnZWOlG3F1exrutfCvdyKJ1Yh/hl43zkolzdL5t8Si5z6ORGYC9/XHZx4J3UreUuh5Re1BoliqUrnDB7Fe/JsoMXX1s66ZT4t9xB0bUGGUtTod2FyGRZa7T0SVJlyo6jFRwrszStpNjYQolTu9Y7elyzPf2KM8XK/C/tpILLJBy+yzX0UUuFy2LVPO8c7Q8H7cruiPKb0MwTp85UfW1a3m5LDDMzbm6yFK2Zy0mmjLGI/wobHOMB3hEAc9m5HSmFC/6Ixx9i0v8TpxBs5Uff7z+0FBCvUNz3CihrOqoGuT7S1qKqbI8PtIAXhWC6ZZELyxTJpOa4VwfuxcGX7iMGA3uofkkBd9mfxolaCBwAk907PThFV1gTIQr0o059R69YPtC76SAE7FRVRfYbp42DTHU1nb62JQFPo9taV7UZdHDrWBdOyF+2zXa1s3JPbz7dfQ7c1pJ9TUlbJu4l0vXwPf7hSx2O4hrPvsJTnz565cwWXbeLXsDEXVx6HaIKpoWqxmOG5/gBP9YcPeFnOiO7/gjPSN4f1YDDjfQ0ufni0zxP4KPZwHr0fKKHdxpU8+nwJr74DDNVVt9oTud9+Nz4Y+Pma0LzCR2Hw8OUjqqXCX3uD/8zzNc+euh/CVPaGXL/P0IzwE0LnN2I7sikeIn9PsKV9BM=]==]},
{".slimeos/lib/vfs.lua", 7939, 448106925, [==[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]==]},
{".slimeos/lib/wm.lua", 6965, 4263262376, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 6787, 4257482476, [==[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]==]},
{".slimeos/lib/apps/about.lua", 9041, 4105066984, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4890, 3511426605, [==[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]==]},
{"SlimeOS.lua", 63955, 3968675009, [==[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]==]},
{".slimeos/lib/startmenu.lua", 802, 2004353906, [==[jZE9b4MwEIZ3fsUpEygGlaRTpcxdK3XtYuDAVoyNbFPCv+/ZoYQ0GSohBPf1vvecMjVX4PHiGbRSKThBURRJnsOnkj1Cj3oEqcELhA/FvdRjD87PChOLfrQa2lHXXhqdXhjMDCYGgoH02Dv6Mt9oGaDmlcImS4DmrlOUMec36CzOV5VJegEclOyEB28GwKZD4LqhYMPtGSrjveljOIlm7yRro4x1RaV4fV7/JkFOSDcsuFQ7b6XuCotDuvsqj+WOBmRrQ1R/t3x+GNEaC5KFxQIPOXBpXRr3zKAxCdA+AaU1EzGc95Iiso0gCodDAKgptDjZlyxU/nXz+hLc5If/+AFUDsPEq67RJLuAjrayW04YT0mqCDDjTU4neUtXHWVDTUivGEcE2ngreuton3TEktCSLkLbg2xGrRtFg79njDDoIS5tx8hStoF1WPIRZoi9ubFKy4DqmG0bUDfJ9bUefC/y8gHz8f7o0Tp7YjCM+gE=]==]},
{".slimeos/lib/apps/installer.lua", 17589, 2195708306, [==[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]==]}
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 12337, 2228167114, [==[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]==]},
{".slimeos/lib/finderutil.lua", 5032, 2606336374, [==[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]==]}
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
