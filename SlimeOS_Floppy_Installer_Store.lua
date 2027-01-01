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
{".slimeos/lib/apps/calculator.lua", 4600, 4162175051, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/clock.lua", 6562, 3388392118, [==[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]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/scrapbook.lua", 3911, 3184642114, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8237, 1865802982, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20347, 56058741, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[rVr5b9tGFv5df8WAqRdkLVM+0m5rxA2a+Ei3bRLE7rYL1zEoamRxTZFacmhZLdy/fb/35uBQh+0FtkAjcvhm3jHv+OaN8zJNcjHKkry8qfvirC/qtJKy6Iv5FM+qrKQ4EnEc93KmfPvh/ekPZxgK4jrPprKsB/yb5mUzitUwDwzhxcnPHztkTHGtpjNL8enk/OTTP0+OQfWnuAwMXZw3SXCFMVU1sk/jKqlUM1s31qXttYtcD8tSra60qJWcinGZj2TV/eJU6Aw3VS6yAszy3JsgHnpGgzq5kyOMspniSiaji2SYy1AbKRJlJf58MLTnrGYlZyVNoIkxv4AmCPpGKDIYXjKIWRP9A7ZA5jJVzGYPZFlVK37sgWuimtpMqco5PX7TF3KUEUWR5cLynslilBU3YmdHqImEEP9pJJbJCjHOs5uJsvqMmyJVWVlYihAG6ItRWcioJ7KxKEolJkrNaJVCnMetBO8uLj6KrIYj1WSBUYAlVFMVApx7gux4xP/GsaBFD8dZMQqD1xAcSpFRI5EUIxH8LWCDvA4iIg3UUUC/8AqYKp2EQaPSALJYhcikbnEtKZ7556HHosZWlQ7hMCuSauH2M+qRmL2zmF3gHWl45IwRyjtZqL6emGBuawsrBkSmxf86siMxvbKRjBnGSV5LbQxtaiOqpadXXy3sHnNh3uIIFiZlrusmTWVdB7x2T9i1EpVgTsIe+H2eh5H2KhAkpFItQ8jMLEOixYuEOG5+Wo5IliFvwTC+keqTrGdlUcu3+MJzIcpQKzS0K2ptOl5wmmS0925hJe/JFVVZqwp6hYlZSjM8Ei93X+pFDWHwHkYdl00xisUPNcJAzJphnqWvA8OsM/eAtHSv+992lzrL1LtmKBDYGTZvnmCxBPuu7FIm5cUJQluFwTllgLecAfq8BhmJCM0GkqNoL1kKFVmQCOEsUZPIUfPr4U3dDMPg8vPWfGtnK77+a3BFgW7dKo0stbZOPC6raQJRtra2dvd/A2l6OFwoWJpNHUVr2VdyXMl6Qpt0HnPe6NOWmKRBzzZlUDJBsO2xX53r5EOOFaxG80csWYtPRKFKmLgosFo3pH3yn8qEnTiOA+veOtbYaevDwSCZZfFNpiYNvKecDoh3PeDQNoJQsA/ASMHd68CIaHLiX62QnUQS6BXMBljyyG6bl8GczY33GyHzjA1Du92oLK/jBi5fwS+yP+Q/zj+8d+SQRi1mMqQJEcujKMutsdybZIQoqucQe1yVU6G9sGs6eHglrvvijhJwNkuwP2blUYmvdh8vX5gHsS32rjjVFcmUAvUupgeku6ziN5KNtxIDcJsa4vM4P4DXbt8Y7g55Zl7k2K5rGkCKNBKxOnFdIhKcFzmjmZzHZkhiYgoLDPnBT3H6k16vHSNJD/MSBkHGeIVp/oDmH3WziFMbGu3qqnAynamFrdukUeiIyA90vQx0xK4Pk7SpKrgWsdRfaAqYWVu3IXPFzsefiTeleXph5WiAX5bTO5MT33W85xU+c0boC+NRhoKqTB2XSPvmczAfBm15GT9eQspbKiB4ysNxzEzc+uM27Zu1QMyLgd8ImhqBok6OK2/Xym99JiQt+0JLmowVYq2bB44NocsFNgitzdZEohFvxUa2wnUYvE0KIib0REXm0RzuE8fiOKtvwTzPXwdR65/O/1mb8DEHQlFccR7PqYwa/AH+aQu5v3/ezpk4ZrPQM8+3cPjSj5ArWo0HqJZQ+o440mMOA2xmVh9nVUgUzmSPWuViApTG/PHb1MCVw4XQwJgtYw3jSetswKjbQImOS+h05PY2Wt63c8bJKCWAh7eHgtO21psd4CyuF0V6LOtbVc5OASFqbbjVcYc62mmnQJKyWpnlDbtJOtfwM6bDePIeabf2rOdsh1KEujkNAxTBPEklIVX73MpvN2V/V8NVomIjGYRlLdamBiDwT01xKMZSpRMG4/NJmUsL/8M5iqTAqvq9jrBeyWGUVXIwKsfQR6QJwhjq0XQkJRqrjbv+/P1v16c//HRy3ufHN/+6OKFzxzeoAF/v7oovxd7u/ssV384TPE0shOlGdEGRdhZXTfGxKm+qZGrJ2kRCJ731QcNaYt6/kVnZVVwEUdG3h56+mCaohEcGC/Rd5e/7EeKL9UlykjHzu7nmGZijRRz4PlA47taDdyffH7+uJEK6zu7k0V6wETWY8v6/4AY9pYMcEL3ep5iE+D8gC3PcAyjM7qm4mEMlAyiupLp6mnGNoVrN2JNQ7AE67elzdz1c6UitUQt09ZDIMC+HmuVdzFjYRMoLLRsnMSOmTfTOMzRScbPMFEJBnFhsrg0Du5sWDUbmWDmI44F/snQctIaXL/inhVWaJf7Vxc2xZ4CE/6xB9O+2CD1opUUyScmlmdakLhRwNArNuWLToWklpsSzjint2chtC7gm1DOAhEbZ79rcQKNale+8LKHRAUkZnGr3UGWJA9NNLD42ilPVTGcA9gNVC9QAi8miJYC7oofOtyiip3CZ8xmyaBgEDAiNTV/ufvu1LwOdBGVRNjcTLhqipjnLfEw1hRV3Vy1ewDqU/3U5IqKCtrwnfHenIGGfKK56rWvxFxbGpMYxVYQpugZaI52xoiVpNmEhUy+8I4veE41DlrJWlcxN1kJxrsyJiBPYUuqihNU5ANGa7LaRl7qG5WjRiRoNtFb04cmIAMzlKf5WbARSS+ovWdwge/3R/7QRY8Ft/x8Yy6PrnDYOcbqmHtIWNQa/CJ6Hlz4U+ULQBOv9NddfiLoKl1DcuR3B+ZkCJsPuVYVUhyLJ58miFgkZj87jvTVIoyksD4028M772yqyBm60oGtNtd1s6mZmLOpO2bpIPGbXltQ9WpN+DuMvo8Hl58HVNhnWdJ/a3sTaI5luK7Q7bjo35zF1ME3zZKsmUyCz69fPHCavESc6RrZ0ZPgkgy86r1sUTWaoZ9b2+mvkKMTXKXJJzZrrrfhqe9A+PtdZLlD+DhkZariRoS+8WPWTZZxjsESfjaZ7yRymfjO53zaP2U4P0VP25WPlc8+7zw0sdxQ25ljjEx7ccJ7LqMMRtInQEWgbuVYWg2c+ci2fqt/8cnHx4T0303swSXAmFSwP0k4oGKld8iBkRQ1xLCQe+jwR4UVt86boTDTG8hOPO+PbRVizxzPLKrtfZuDWzNZJudTo8mXEhndjfKnxbFCicWrTS6MF8P86Vtzu9hicfvX08m5bHlvYsO5o8LDiktPyToY4as70MaO92YD9JvE0uafspp+zIvQHbb8n8rubKOe8mM1kbvyVa3saA9keqEdjPdob+u7IkW6TRnSlsnmBHUsCULGx9zNCPcehDk6WulCc9wVhzPRwno0U7EqNXpzkcA+ju7jmKsdXfwJuB/jIBiTMmQLqou+zxygXC+4jeQhqGZd5WdXxEOfUW/fGdzxnVbJwItDhAEjIIPuhh+xNfBlUbxpNBJ6GlwdXodc7TYaMmgNdo4aXwNLciyMgmx5SjgrvWTqm7NMiFDi+gLp/z++oeotlmvkEW+7R+GqgkUhVFrLHinIiWNEJ4YUWa4dhHinpDTL2a3edY6ZzjdKtP1Q9dsI51tonB/Msvs8W33vM4ix61FpCz2IGZKTrp+Z1rmfMmaTTsufDHGFkU0Xpxk3n2BYhmv66aYsvC+POVzvzqN/dhjX2Zru1JjhgE2hXfY4dyNFAq+8wjYd7DqYP/zbyiFDv4NrSxUjdtmjt0c6E3Q0cgq7PNgtjUT7Z0QtmDXeXpvMET7NGWqjbWoKE3V5yCb1O1MplOvJ8I9eBp14lFZaKP/DzK27X8F6H7ShH2RuNsnSOTCVgeksw4GkaIoof3wRRezT1XMAJ3uluB7/vvTz4fe9gT9/D/v73YInAGKOskuJGrgSw0dpwebnMxQexfnqj/X7Bsu+Ir6KoY0GzVkuyLXzpacinZz295uUkK9qg1io6fNbX235CKJ31tQc439UnT0e7HyitgTGRmFt9nxFlXEBst99rpsJj5lPEcdrUof+nCtGm/jIFmv4zjnjuDNEpKfv27zxiKi3UWAEHDKBr8Ct6KOU8BLwSt9RlhN96PGGzTPG5uYN9TbplBuO8LKswtAJg/XkEp9yP9NbRtTvFC35MJZzQdFT8X/F8gFYlHt/pv2UA8Mj+IBTc/o0HisQxiipd8+NHD7zFHfGtf2XPFRc1gVyyUaos7P2VfiOcsrdqPKZYUGbYa6PyyRqpp90TetBFib3sXrw60sWJL9W5eC7BNUKIw8v9q3DlIG3bSagCVqL9VqInMCA/sDNbNNhZC2IesEwL5JeDLtDx2nDdlLwg/GGZt4nY66xtyqn6FKIBfQfyrWprm2d6T8/TqszzlU1FHoo0DOInR/52klQrxOnE7rtX71dshTyJXvwSQvYuMfnizRftYwLYucLMNfeeZsdAYEnfH+ViZclbuVizot2HW8megR/cZFAO0/y8c3W77z7tELmL22lr5bP5amd/4wJoUa9xZbud/h9MtLu7tERj/oaId3JHN3bXcKJ7Jo9wI52nvj32Pkd13QXRlGuuWZd10Xv1oDPy6jX14ycnzu7/BQ==]==]},
{".slimeos/lib/menudata.lua", 1970, 120039330, [==[hVVNbxshEP0raM9WpDRqqx72kNppFVVJrTqJqhwqYRjL1BgQsN5so/z3zsIusM1W8cHiDe/x8WaGlZpRSWj9/Cx4XVFjJFQLSbcg64oQUi2e6neLtr5YCA9HhzTKPPK2uvHVwsMTgssekLu9cGSpj6bxYKuXxbMDU3vbAA6Dxu3BSs0Oo2wz4kTwgh0EuEQY8UhgpXw50eIlWJrBcSOp1zZNHxsn0vxND8ha0g4yg2nlrZZpjQjJmiqQicThJFg+4CrCs7OzfIfONYZTD+kSnUPjyH0IlkylPRjKR94tQtyN55WYpWardfYrBWbMteA8tSklPyKcnGzfeK5ble3HpK0wEEgvSOsLYCfK/H9BFErgPZbAh2kJaANpre9hrAC4GybGXYGLdKirMB5YrrBVQRv3HayANuycuDjfbz3ha8kxe6ViiPxH4+gp5ySMD9DV1a9NUvRHLUqGN0YKVmRylQNRukpS5CYdlYKmCrmhByCXMTLDFWqnR+pX8OQ64Lj69byh2F5bmrtgjUn8HPBA9pa6/VyFYPM4KJrHZX9boaoJjUo5YeIV5CzbWKFSftcRDLQ4NXMQ+A0s10QE8cpXORchnKoyVtFYlX0dhao8P39dlo3iydL7MI5rPxaVcZp/oFh+0pZNOtTPJGTadMV7gSA9Fv040pfzdENdrqR1BFHwkAVS5NLA/kALikRsQiBmIiov519Z3YaFUpvrliwxsNXU8mzpSUCbLX1AFC39+NrSSO3/sWLxnRyX3nbkOsDh/DuhePGiljJFj1DIbgN8W1Y+pChbBfi2zIk/pWwT4NuyA04Vsm8B/iMb7XMGmKAyO7iJgfjBvEATP01NZBKoakxuK4T4VcgP5dH4Ljbv2Bp9hNzFfsafBd9YRehf]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 2175, 1037301614, [==[lVZdb+o2GP4rEdIkZzMe0IOOpmKkFko7adtNz7SLqkNO7BALY0eOIeQg+tvnj4QEul3soiTv9/M+72unQqVERAQmGCEkvJDtZWq4klEKKGQwi3kW0RmLTM5kpJnZaxmxiEl67wzz7MqQeUMjUC+ErOtE4NM5UzpaczyC42lEVdSYDnjy95rfW5e39eEdp0ooXSKjHgU3YH2IuywXbBuQx00VF5a/Kz0YDTpHiU+UGGJ/1T4RbCF4un0tGKN4hKawVHtJf2MHJvAUpsQmsqXkFk9gRYQoSME0Hvv3hcPSIkprIs/nCwaJfOiSCVKDBg04jaGrMEKT6Tl+k8ihQF0JizOydk9ML5FQhII4QFc4QZoR+o1Y4IA4+lXg2LFXQBpxGRWE6xKo2JJo7QXGg9tGB87Z6rteW02HptVcuu4rfOt9xYoL1spsV5h6pQRl+ndCL+q9Fr/K0lhnpl8tCAvDIw88vBXv2O9E+3dvKcxZuv2rrQ9iiUpyYCC+IejWLVDFKW4YvnTgltLUBQOcxh94IPe7JLTF6Wwc+ef8l/D8YfyBR1EPH+pNv11wn6tn9qz0Mt+Gf1qYS6+9bkKLzf4mqNLcsGbcMOS67X/DzGtdGrbz+cs2+ERZuX3ctPUE3+R2snsGnX616eOAFZedZ5Xbkk7VOSWCpFuYEH2T71mT2qlvPQ03gv1bbW/oe1sdSVMmzZVKZVnntHFFUqHKXqBmFAq1UZ2m2OtCsHN3zCt82pEj/gozQcr8T2m4sJeLF77xnZ2j5AKWxbZ9Phg8HI+6I1wh4U5Gu08UGxXm2o68Oz2x3Zlpe7OlYEdMjjKhlAb0J3uiYziCFbJgridXoZIZHw9o/Ckn/j95Cka2bvXdfWBHahFvQTx0BtvWfBIWuRFx5xE6O8IaF/ZFALvdvMiZJgJlXFI4aBIPYh+LjxGxC1uHX1TYu+0PZVijtBxYJvt3vA+KbrAmjBXge1P6Ad+wXOOH+cgn7HUVMrsTJ5WxlZpuenPtWrI8Te4bWxiztdlbRxsvAXf5tqer25VHfPfjw8+e20ZzbCjp2oSDhJsBfITfXavjSdzgOQY8jfQ5Kie66IddzcJu3NWl1yOqIJKJsB4LuIRPcNVw9Axf8AJVwwlcoHw4aQD7G+l5dvfFlXmZ2Y9oC2vl+ARPH9iblvPxXXz1WSaiDN9sipdD+/lxYhvmegLLGZ564WmOJ+Flhl+G4/9M83UInoZf/Jb2ltz9z9AucDsCo/esvzIp3EB3HiWs/gE=]==]},
{".slimeos/lib/vfs.lua", 9256, 709054239, [==[zRlrU9u49nt/ha+6mbGLcJtCSwuje4dHadlSyBQY6LKUUWwnMTh28IPwGPa37zmSbEuOk97e7of7IWBLR+f9lKPE45HFaZ961KcBc103EksD9uj32WOYB+OMPT7RaRj7yRQfn54GRezlYRJbAwDmvu34bhBnRRrshKndN948R6IbMt9NA+4f834U2NwJB9bQykcB4vD7riQzlP+tJH18Essl0WH5JLaC2Lfgt6GxkfHbwHbSIC/S2PLdaQqIFCmKmBwB7/aLMMrDeHMyAUHOyVEUjgOrx8M4JxeMZPg6EW/0nBwkOe751m4YBbgdw8KE+7i3HYWTfsLTetMrV3D7yEs5vCXX1XZWruD23pgPA8Fiinuh9gq7J1/3rb04y3kUyf0ijcLqnSqut6Ok8CumPfGm26WWdM+3R8oIIRtk7jDID/g4gMXpCLizwvWs6Ntd+s5hjGwnk3srGVjETwBabr0XypMYrpihxPPwAgwJirGuwDLiASgEd2GWZ0AAluA1zNARRo6wtjJRHEZWjfUa+UomQWyPKEmJo3BeW/OPROxa+NN+GIPhr13QQAYPcDICMZaXFZPrxHWvDDRXAkkDp6Y4HoU8O+YpqAl4VpyM/j+kU7AQrxAB0fqY597IJt87y51lwfa67S45vxFhr2eaTMK5NhECWMiFbE4Lb9M5vA14lAUad8k1m8D/yL6WmCnoW9IHbSv0ukUQY6JQAjk/iIIc/U8zBGw3mfYByMuP7ycASsc0FpjAtscpz0YElD9izNP5JMdfjz4RSo72974QxAYHxgbA7uH+DgDsHux8LgGaBtfBN/f3jhr4ZgLLgO/19hG+d3BMNG2xeD1KpkEqdJGIkFp+i8Hm+oPJdEx0FEeHBx8Bxc5u75QEoPX6xKo4ERXchN/+2gP4/ZPNs1b4/C5HVam1FbE29sUSPE6DyEvGwb8MlMcfzo4B5YedPSmFWt453D7RlaFZapiGfi/J7Am9cW4YeOXIHfM7SCk3GDYrpdu+XrIny12nc/PiPV1ZEmCDKElSWyy/vHFevGkG44hnX4Kcg55LV6yKxTl4EjDfxwghhI6ci79YSziDVSUGdCGaOiPWPCetlNGctfic3CyYRndUprxC+pYEuaVTVmsiRcG7dMUp2OMgB3Qsox4EdJ6kLKd37Jbes+mTgZQVFhrQKlx1YKNwqyNCqkK6KsvAcsI1MSeFURlCxUxNDHLkZUTv6P1cuVG0WkdaPqNGqXAK947dAQv37H6jLLcNeuPkNhB4Huim89Cg9+BsNlY2MRweGNs0ck0VZ5VqHi4abcL55gUz9o2XyglKLKpzMPCUayWmGqbxysy8vMUeXJe8JANQ/TYdWmFshdAwpJn9WDNBdRxPDlRSeXgHeic8+AGPyVND3AVGP6ga/HwLInRLKmTn/MMF2xTkXFcCPN9a6jpV9wOodunHGtkOIhuef7xgw/PdC/yV3KvcCgcmEHW0qM/UXCtOlJPpro2BoSdJxOE8A9gc65CdM/aA7p4bMjhK2VrpEbRBIAn4/AFkKYWRArW7FZA8Fbo8yjmUjU9GKigt9Qk4IORiNgKMo3SP/k4/0336xWk7zR7v2B5E5u8Qy5/piO3T2zCYsi9POmdSJwfsser4UMtPqmkuaR/avZLP3voQ5SXnHbvjdNxOp7MEBftF5z+d8873zm8XkFRhrUs07Jf9HiPfweyH0E0LD1DrwVd6GRzhrwd/TvDXQ0cPpL1gvxFkgQrzS1+1fhjcAOYACh300qfEFa1kkhHcrBiAZ8kC0GqeOLrPwHWs3STyoTV1kJv62Ik8ZpjkANJLL00wyQZ+o72Cck5UWYdjek7I00K2H7NJDBDo59JkXD5Cw5zmxURUTLUkGufDo8utJMn1dbPj1oFll62vyGnBeu2+mrP8Uh8qJEhfiFe1a8DkS+JoS2Bup1VekA5sJW0rJcVXiRTsUj2d6ATQeAZ2sEorer0Rrls8w1ai1+pB3Oq2am8NZ22jQESbJvhR+cGDwIe1du8QFPfAq36F4l9AEVvkpgi4JjCWtui4YyhYqmPW+Cji8KYIRO07pWdOI7hzfg0N86RKRNVMMAG92yZTpyiqYEYDA9EFYeJoQf9NFwepKvEltW+GCb9pNekPesnOKFEpgr9iZ5Wn4Thgd9zz7x33QgwGgJK/kuoUx+ZD1vh5l3U35KgoPKeqZ/w1y/I0jIcuVBZABOrMLA8GyE7WyQj9g/Luv7soOrEgJfCuSLL0UmmTr5jy8temwHzFkJivCJGBGd5d6lozVwBo6qMgGhymO0HmwRaPc5uvgv4luV7DWfiqYKdk5k1j+1TuAkc9TC+t0Vly9oaxHjo4f1N6eE94eK/Nw7FJQvc+TjATCwb56hzeTucyBUdk0jNnUr7qzIQKJV/CLAMrWVjmyznmVAXlaVtQ6jgkx8eJCCMkoDnGW62mwA7y9ZaxU6upLRRI0TULABwqQ9KM/XZBqoNWJguPLtF8B2jBtM1jJIqiWdwaiPoFTVEOLVCeARJtfONrrJEPtMYY+Cw96B3l79VYDACIGcSmfK30av5uNo3RPJERZHN5yaLkMBRh5g5QZZ09BMKKppyrqQEh+6qqM5ccGaZZs1o8tLY35Xy+g7YZ9L90ytqWcGAsPVTT+hkztdxuC6/Kzf+M+mc0pZD3KfeYeau4ViuZPiZpOMQSw+CUtIK/mbMEVDBJML0WuUcc2Mmuzxjnohpw7t6JlW/ayv0TRaNUPPf1Npz7lAdNEdeoCjy/vEytJRB7rX6P3awlLAxOL5M32H5DxJM1he4/DTKYOwN/HTN3rSXPabYMP0DpWujFgG4M7VBm8VxUAqG7GdSwtlESBuRQb5rkA518lYY1150U+Rb3rm0+KC03ZHxQGUqpVXPNYZtrHiQWGjSMAQHOLBYe9jkg0LLCyLzPHlY2q64K+cgt/cJqS0FJmhYTqHZCZ20kQj291siM63UelpJeMQ1GDL+1mFdSTIAxwoeHRi670ruR1oAaUAD6mYCayU1DR/dQgc/IRlcUFNiwajCe5PcyHzkzJvSkaOYnhxkXEeN6rI3rgCCC8wCLc2+TTS3beXAJ5OgXAJ42j3G4PkW5N37yPgDBR7O3ALm4d3LE8IJaJJgWRubVQFkv9YtooYEh3iHhdRAwpXf4ZeXl5QWsNssuCKUxNGFybMcStKAAzG9FYM1swNsrQVmLgSBIZ4mbBhEGz9T1g7h1aNxBSPR8dU6RNvqSRsEG+yki4hKjUcDWqgKmX11ALlX32vMFEBkQtjUJ6qs1QCChdV7WHKfx5Uovyc80a/jFJAo9uMMom4JfqLyK3Qrl3JRTVt0z7bOQ686py5p/QFqpynLEXqvZQWNrDf199gwaBstD5MAxHskuvz0d4ZTRXt9nMs6aszBDLe6F0iAGQZXSKR87eoO2wKePR2Ux9KS2+4ElcflkXif8042T3v0KFYzFFDJW8Sge3PpJPa4PIBHZkMJoVzYb+uqff1bLLaT34lvwbcg/IMcPvWbGvlJ7sAxdkjXvusPwkrbaDKTBq7Dy3lsSkvygaP16F7ggTcINY/Ut+Di4g8QUQ8POapSxTJQHbn1d+JhMGMkBmFD8y3hMUaP4P0s90UcS8tQgNGwSKtWcMA23SPSJbCcT+K7HFCFD3RVviYubwmkSF1mQvC76Pgo9FofRq2LFPv2f+dBCpf6cPoJRDC6fAZZKg1kD/IKue3ky+y0WaCjNtSa8CrvoJEpkJWNekRM1Y5U+XKNj7SO4oKLbVPsOI1NJhcJaMErKGxGlfEfnCfIbKa/92ifbioDBU2uqR2w/HHPbEmxN459PtPJjpW4EXV4tM9bGmHNXsNj42qTfvDVYkDQWSf6TE7zJf5vT/migbwFs5imD34WOuWbNznAn8XWcTGOrOmYlE6KD0YO/AQ==]==]},
{".slimeos/lib/wm.lua", 7575, 2180189481, [==[tRj7U9PM9nf+ikydO5PYbT6SFkW56wygiKLiG5VhnG26TQNpUpKUPvjwb7/nnN1NkxTwu869M0o3Z8+e92s3TgMRW4L1WcAGTLIhC9mIReycu64b0+ZwmgRFlCbWhR2zMUscBU554AbTLDsdn4lkYJUfp/FZNLSStLBSqxjJxMpkMc0SSyaDHdx41vUU/JzI5UUWJaEbjERme1tPOsm/ur7DgjROs9yNo3BU7MVTaQB9WDsyzuVtp/3tduJUMdfIOCAECdLQLFPEWKF1m/K4nXc8jXbFx+0CvoZpZs1gx2PTjmcNUjDIDI51Hfy9Yr1tJE9YczjhsSuDFbM58z1Am8Ki5xOaMqbfJeiY9XARA5UtBYGFIqdEWPDrWZQM0lnOr29YIufFqwH3mADxr+TzTIQ8iWL9+VHm0VIi4KZUcOGGsjhIg2kuB7ajPbJwNc1T74wkX2H30ayf04MsTQp76WiHLtccisrusj0rSqxoIqIst0uiDqgO5/Y418cK0Y+lm8lxeiVXaGzXURtRksusqGx4bOmsWJn/VSmnST4SA1kR0CXAYE1Os4FWgY8RX7rDaRwfwnrBx6IYuWMxt32mllFiA5wF7qgDuG3PIU9sVDgTtf04Ci7sJZvM2WThbFjKVUk6Y7HIC57mbgCgC9thS7eIilgd2LCqX/y64HhiMudEhk8WNxuWVgfJWGBhQOjg2i2ebbpbCKGvyfwXHFp9LuBzUVN9KDBVQPgGU7ACManbq2pQyrHSakU2lTvaZGC6EZnQU4Q1K0TZaJoJ9M/lCfnz/x5FjXBYummyj+zVsQm4JrZLIIQWMr4/vIZA295nzx2U7wVb3iPf0r2Ab873LaiFNmr5HP3yHGRxqtouSz4aAJ5YY4tpSnxVQC15RRTkZbzVSNIK1WWTJjniyBD5Dd261yr+rQpehtYam10wtGZxwEtD7ZQrqGDrBj1AQ/6BC2/zm0giyGN5PJHJKupUf1LZZL6g7mmVU8A9zqIwSqhCVGKz0Sle2odat1eY4HkhsuJzNJZZCX8N+s1GUSyVyUAtBT/iKnQnAkoCHJ1AMr24kuA6B2U8AmE4bxVIq4UN9ejUB8ArpXs/k+KC5Hl9+uB1G1CPysx5wd5UDPkaDQnkL6dyKhV9xXeaEOc3UFffuInTaIVvedUIO2sWUVjv+FsMcOutS2Vn6c7bVDGHcZpmNvhm1vGdv3xtieMSe6GwFw3sURX7fYk9Q2xfs/xQgkdV8EcdRWPoglCnV2b+pDdi2pjhxicYSe4eVtLsOhjxltViw5DrgQH8V0jWL7/7MZjuBq31EQ7xT7dFxmfb+a8E+qjYI6VSHEXZjEqmqLSojbQoEjaQ1BcgtbXicMi9zpe/tjbU1/e1fqbsDeZ+aHudw4eHThu6iONsoMQAnjNsduA79p1V9WVVYzgbYYlaG7p6m87TTE7Q9+XsFWZiUZu9XgJAU1gLmMcYAkS3Ze2jouCJ28RoEsIj7e8dry5O17tfHK3MyHZe2pvuZhfTAA3R6EZo4V7Vwl/+6u0ccjDeQ7vb8R+aZP/KK+q8a6NcnXfOw0OysEI5qaIcI8qic1xH+XaHy963yULvDbZzv4c/tCmnPpToqJf9lZ2wb+y7Y1T2tqhTwF6zeEONKUzd/1E2ietoALVBjZyMAvIHxSVkYyuUicyioMVotoAN+sUdRabF5lzaP1S16EHlKQWnXOjAlkr2bQenLLYgbKoWXeazipo4i8EW1QDPV9gzXh5nI15uMpjfTuATfwjSQ8ihghwi5BHLcEbGsgjQcv2LU1Nj/TQbyCyWeQ67lQ8ag1iSUvuBLbNScGgFBULpF7jAnJ4mMJqjlGrBsHPh+PXD1SuAfAqyNI4JpJYAO5ILAsAvnoHAVkdgoWiGhmYI329TmOq/TAik10z3SM0Ju2WavIchUUFoBRBqXAShFUB2p4MofTGeFEqA1eeNCYEyFtrezj2De7ML1waTRuX8WdkH5zfCcgCWo5EC81Js8gdVRuqGtZpnzIVGbJ4poPA4nOHmKid8JrpM9JjY4tXKhzOtxnjEBV6WPi3ARuN9qhpmnBGPuXiEPPZCg72tIQcl5ImKIv0luOi2bfGEepiHwbepiQ33Qi48gjcrHKI1YcZoB81TYf1AuMIt1jjgpfge4sUacSqXDeobtdYEsydE7c+JSGTc0iP6Xtk4Sw4bSLta1k2TA9PQoWFjf2d4C5VK9IihapGr/NR07IqPmdhm4rEjhjwyYL8tetA0wCtiC38fq6vOrRdIpNUmXE/Tu6Wj4FqV0ls4hwZGVoUhw3XtZvtUDQuk8h3XBRSo5PDXQH/TVG+z9c66H5XJG1GC1ldYSnVdz5Tu2sp9rqf69xmaGJGrAAx9vJqtwaEoRAOKnIULFWAAGiviCrMK0jR2Qm1twUSfrHX67QyM0Tq1zhoTgdq/IwFWtiGCPSTY+u1MUQmsgOt0LVLlKlvfnR0QBj24Bie36dODVXMG1r2Oyf1HKOI2jvoPRPBM6AgDZkAQ/ongaT7t24A+gDioiiM5aFEdmoAokMCpCRSUZK+AgcsZxAIVyZNqzfGpBTo64H0sl+cYlCdMIbT+bpFaDBKQQc45uKty5E4U85S3ljA63FVqGQnq8d51UKDmzLaKdn0IWDXClThTypcNmzBF+ZzYzO1Wu1Ub++qPiKAD/te1QaX5mtGIolHJp2phZnPV0yvpUzWE9l3IxIiv7q00BCyZGEI9MPdSEepIGD4toK/CYASCfwQuEm52Wfa0FnBi5FCYeMxfPZJmcqAFs+p3OhFB8q6eCCnfI2WzyA3n9FRBq18cfiAL1ZyGoEUJWuj3C4XJaJPpvZlZjMrbZN8NBPTyr1Ee4XRFD0ca9qb+KKZlPOfXSsT6g6U4d0WMY4WAdI+ZGKO9xMUv3nopC+tVMkxbJNfA7UuIHHILnlGkrsfpQPIWUTDDqcD619pVoDHUKBECMEZgC6eqNJHcsLeJ21h7Zmwb9W5qswnwg/Y3jLKxkTJhInXWxNBIdUH2DfB3ogiKeggTclyiZQIRsW+tgoh29Yu7SO+WGMep0vgTXgprElpM1p7nNPIlL19HcXbvrcbz7iZ7ICaqGLa3aa21aj8ylxaYYR8bSnn1SkTExCXWs3Y5phUNjFFHZDWMYnTbmAYtOMdMLvDPJYNx+a6GjZiAV8e65dobary7uvblb/qz1mfKqXMYI1HDQNL1wn4JhX1K12GUbPqblkXnfVQW/pQW1/UBaPWce/TScl1xoAG4T4zhZxzoiazjYzu+YlCvoP8eH1VasCqlILUIApkUFJzAHSN9FeqmG5CASGNfJIGMz/5JGwZqPzMZFPx6DtLBnRCMAWJdwh0P7z8X3zgI1i+S71zM1sJ7BHmgX7ltAeVqcX+o6+dAw7IW+uWLp6aw5AaNKumCcwHjJ8ihTiFs/gxhIKJKx/m/9Wd7q9YWdpGSyvNK0cJnNiSyq5N410YJqs+6SiKV9us2VyxJgnnbr0owbz/5I/7qOgzwdSHqr9ilqdZdAXdYW+z984KzeldGWfY4v5CL3IVAg374P7ehIZ9PREDD6ophHoiJ/COOdap3me+u7wX7ycT5fwA=]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 6787, 4257482476, [==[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]==]},
{".slimeos/lib/apps/about.lua", 6144, 417171510, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4890, 3511426605, [==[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]==]},
{"SlimeOS.lua", 73763, 2971726690, [==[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]==]},
{".slimeos/lib/startmenu.lua", 802, 2004353906, [==[jZE9b4MwEIZ3fsUpEygGlaRTpcxdK3XtYuDAVoyNbFPCv+/ZoYQ0GSohBPf1vvecMjVX4PHiGbRSKThBURRJnsOnkj1Cj3oEqcELhA/FvdRjD87PChOLfrQa2lHXXhqdXhjMDCYGgoH02Dv6Mt9oGaDmlcImS4DmrlOUMec36CzOV5VJegEclOyEB28GwKZD4LqhYMPtGSrjveljOIlm7yRro4x1RaV4fV7/JkFOSDcsuFQ7b6XuCotDuvsqj+WOBmRrQ1R/t3x+GNEaC5KFxQIPOXBpXRr3zKAxCdA+AaU1EzGc95Iiso0gCodDAKgptDjZlyxU/nXz+hLc5If/+AFUDsPEq67RJLuAjrayW04YT0mqCDDjTU4neUtXHWVDTUivGEcE2ngreuton3TEktCSLkLbg2xGrRtFg79njDDoIS5tx8hStoF1WPIRZoi9ubFKy4DqmG0bUDfJ9bUefC/y8gHz8f7o0Tp7YjCM+gE=]==]},
{".slimeos/lib/apps/installer.lua", 19645, 1386442742, [==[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]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
{".slimeos/lib/apps/music.lua", 30955, 547116105, [==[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]==]},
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
