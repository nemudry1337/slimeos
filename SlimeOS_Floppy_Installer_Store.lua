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
local LAZY={}for _,n in ipairs({"clipboard","clock","about","devices","calculator","slimecloud"})do local k=".slimeos/lib/apps/"..n..".lua"if aE[k]then LAZY[k]=true;aF=aF-1 end end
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
-- SlimeOS System Release 2.0 build 122
return {
{".slimeos/lib/apps/calculator.lua", 4600, 4162175051, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/clock.lua", 6562, 3388392118, [==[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]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/scrapbook.lua", 3911, 3184642114, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8237, 1865802982, [==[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]==]},
{".slimeos/lib/apps/slimepaint.lua", 43167, 1947473318, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 19967, 1197740203, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 1936, 2461965220, [==[hVVdb9sgFP0ryM9RpK7apj34oUu6qZrWRUtbTXuYhOFGYSGAAMfNqv73XYMNePXUPlScyzmAz/2I1IxKQuunJ8HrihojoVpI2oCsK0JItXis3yy6+nIhPBwd0ijzyGt066uFh0cEVz0gd3vhyEofTevBVs+LJwem9rYFXAaN24OVmh1G2XbEieAFOwhwiTDikcBK+WqixY9gaQfXraRe27ytlbdaJkaEZEMVyETicBIsX7+OcLlc5heeXWs49ZCeeHZoC7kPwZKptAdD+ci7RYi38XwSs9Q0Wmc3UmDGOgvOU5sM/x7h5GX71nPdqWwupmSNgUB6Rlqf3p0os/sJUUjwW0zwu2mCtYF01rewVgDcDRvjrcBFetR1WA8sV9iqoIv3DlZAF25OXNzvr57wteRYRKViiPxH4+gp5ySsD3Cuq1/bpOifWhQEb40UrMjkOgeidJ2kyE06KgVNFfKVHoBcxcgMV6idHqmfwZObgOPpN/OGYvM0NNf4BpP4MeCB7C11+7kKwdZwULSGy/52QlUTGpVywsRPkLNsY4VK+d1EMNDi1sxD4DewXBMRxE++zrkI4VSVsYrGquzrKFTlxcXLsmwVT5beh3U8+2dRGaf58cPywFq16VE/kpBpcy7mBYI0LPp1pK/m6Ya6XEmbCKLgIQukyKWB/YEWFInYhkDMRFRezc9Q3YWDUpvrjqww0Ghqebb0JKDLlj4gipa+f2lppPb/sWJxTo5HN2dyE+Dw/p1QHHIDlTJFj1DIbgN8XVYOUpStA3xd5sSfUrYN8HXZAbcK2ZcA/5GN9jkDTFCZHdzGQPw5vEQTP0xNZBKoak1uK4T4q5AH5dH4c2zesTX6CLmL/Yx/FnxrFaF/AQ==]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEGK+OvPiC8+i/XOTjpbS3slmeu1EGnhk2z4yuxN1RlQ66aRGCnHfegO2sSCPrtRu1draxd5Yp6OtaBuXZGHLd8T0sbIt+xyY2cy8n31vJyx5G0gDQZvhwGd/YP5vYiYUiHK3VRnXLAA+kaHTL0FbDcWjnC4Vq//J/wU=]==]},
{".slimeos/lib/system.lua", 2175, 1037301614, [==[lVZtb+o2FP4rEdIkZzMe0IuupmKkFko7aduX3mkfqg45sUMsjB055u0i+tt37CQk0O3DPpTE5/U5zzk+qTIpUxHDCSWEqHDItjp10ugoRRwLnMUyi/hERC4XOrLCba2ORCQ0v/eKaXalyIKiPvBwqKIuE0VP58zYaCnpAA/HETdRrdrR0d9LeQ8mb8vdO02NMrYkzjwq6dByF7dRLthWKI/rLN4tfze2N+i1hpqeOHMMfs02UWKmZLp+LYTgdEDGuDRbzX8TO6HoGKcMAkEqvaYjvGdKFawQlg7D+8xjaRClR6bP5wsGTYLrXCh2RDUadBpin2FARuNz/KaJR0HaFIAzAn0gphNIGcZRXEE3NCFWMP6NAXDEPP2m4tizV2AeSR0VTNoSmRhIBH1Bae+20J43BnlbayNp0TSSS9VdQSi9K1hIJZqz2BTuuDCKC/s74xfx1qpfdenAWNhXAAEwAvKKh7finYaZaP7ugcJcpOu/mvwo1qRkO4HiG4JuzSqqJKc1w5cK/FC6YyGQ5PEH7entJqnKknwyjMJz+kv1/GH4QQdRBx/pdL8Z8BCrow6sdCLfun8amEutnWqqEuv5TcjeSifqduMq1m39K+Fej6UTmxC/bJxPXJTrx1WTT8lVDp3dCuzli1UXB95L3Vruc0jpRa1Roli6xgmzN/GeLTt68a2lk06Jf8sdFF1rkLE0FdpdiUyWtUYrnyRVpuw4WsGxMivTSoqtLZQ4t9d8T08bdqBfcaZYmf+pnVSwXMLhm9xAH7VUuCzWzfPB0f5w0F7hPVH+ZjTzxKkzVV+blre3J4aZGTebLUUb5nKSKWMs4j/BjY7xAO8JgLnu3J6UwgV/xONPMen/iVMItvaj7/cBtBQQr1Hc9wooazqqBrk+0taiquyAj7SAF4VgumWRC8sUyaTmuFcH7sXBlx4iBgN7rH5JAbvtD+NELQQOgMnujg9O0Q3WRIgCfa9TP9Ablo/0YToIATtVVZH9jdPGQaa6mk5f25KAp9F9ravaDDrYOtaFE/LLt7ld7aw80rsfH34O3NaSQ01JWybuJdL18CP+7ksdjuIaz6HCU58+e+XMFl23q17AxF0tvQ5RBdNCVeMxw3P8hBc1R8/4hc7Ivj/CM5L3RzXgsJGeJ3dffJqXCXxEG1gLzyd6+qBBNZ8O7+KrzzJTZfXN5nTeh8+PPzZuviY0n9BxODxN6ah6mdCX/vA/w3zto6f+lzClnSH3/zM0A9y0wNmt6I5MilfY30dYSf8A]==]},
{".slimeos/lib/vfs.lua", 9206, 1747402571, [==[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]==]},
{".slimeos/lib/wm.lua", 7448, 3341017703, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 6787, 4257482476, [==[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]==]},
{".slimeos/lib/apps/about.lua", 6144, 417171510, [==[jVhtb+JIEv7Or2h5FMkOjYMNCZNcnNNlcjtZMdpbiTnlA5MdGbsJFsb22ubAG+V++z3V7fewt8NMDK6uqq73qu4w9tyQZV4qRMTZYcfZf0SaBTFesiJ7CFLmMNM0B4PRiHmxL1gW/CFYvGbC9TbMTRLOgojN7wehYoTVDCSv6yDyRepYtjnmzI+9/U5E+XfhB3kMqGVOwD8MdiJxgyh37Kn5kTMPPLbOzLT4gIGZtw9dwp6aNmdRnAPXdy7NKSdx3WQVx1tnAmTQBXhzU98Zm9dvg1KUioP4noujCCGUm2UizfUwdv11EApdM6UIcXYRBquLJADWKj6a4d7VDEM3zB4HMkEqSK2MuUyis2Dnvgim28eJAmQsESnzRBga7BDkG/ZrybUUar2PvBzWBbaX71OhewfIv+GK2hiwUnYwkGZ8G7B1nLLCGXNvM7JgyQGTkCNBDhWkJEtKEoUSAOUS6yxZBkPrGWtyE/14bg+DM9i0OJ8Md26+MddhHKd6cGEbBoOCDcNoj4BYv3C2egF5zx56srSeebK06TGhx5Qel/S4ejaIi9Rj+UF+KRFej9gXHszTIHoxvY2b6tjEqHYh4aUE8pEK2ChSXAYE6RuRgkf3OIvBNQZbiWkom33nCYVmAKQ009UKWcO7gfS5Hh+HUn7QDaUOTCrBpBaM1FC2oD/yvAwVloRuJHLlWpeRDsyNfPzcxXFUirdyo0ik0tzKxzZC9orXYutHXtSe9iG5XwD5OLKRE8Xoul4BUHon+x1B6x/P/ePQL879hpb20GkFYT+jtbFpT40L69r4zWZDWirk0kii0BJSCWsDFqxZejc2Z7aUPr21TEv97JPcjRlM6d99NK8Mlm9EBP+UXklvgSiJvDiM08wsYOL4QPglIE7d6EWUvsSW/q0DPhUbAPTjSAo71IvRJb5vHVuu1o5XfA6bIBdlYBIbssPd1SnMFypjDaYyXwCLQ5mPhgp2L8704hwaDwk6Me7w8694dVcoEkqtlCN25IjjaGqVukwrI+9unesObx0Qi0x0HBZ305nRtt9L6hYt64XByyb/TLDKflBjNoToE+NsMnOc8V/YSlFYFkgujbPLyZ9QyH3uw73o5pxaXIWut6UcMKqymniUxQOmmfPex9S4BD91Pg24jfvQAt/Xnx74i/y8B8+/4P8J7Pn8BPZJ3iclWXQ+DfjzZ/kuPw34tPJdLnNTgeeLp86/xVyB330AfivtHERbMvRSM7Vnp+1czp5673OnFUGcPXReB2zh9COKs3undvAeHL44rdDm7LPTzoFaIg8lt6lq15xd9opaFTyQfZl4ywIl/ybbr/Tj0OL4M56ZiiSU0ySNwTzLUC1TVU43brgeUZnGmvACmkH69R64VO1VC0HjTNw0R/l00y1nUrm6NEZV8VSt7XBun8vXnXvUMZCo3ygMlmJiGMOxeQnquqOoPSpdsZfV0jU58oTKMKVYUjg/VLWS423UQSPCscx/Kbqss9DkTypO6TlZdgxDdaW+dYpcZPpO5JsYRqY9MTSxdbZUoOfO7lEQtitYDAtK5+Il1BsazrQLTTGLt1LYvEiEHhmOo6Fvr0Sqddk2PbMnXZYId4vRSe/4aFz16shFd23aNaaoINmI1A3NF5H/gkUQGmrYIWN2lr9KkYBDUpX7lGLRHtHQej9TRCeFXMchxrv5vZ4gQGpB8zh3QyUs9l5nZkCDscKputlJLdbkuSxXmEZnVENsUNcAhhfvVkEkJBKcQGoQWu2+cjciULvV8qjvIeHACguM3iWWCqF3Okv8C2tsT08qHyci+scq3ue6cvhhZ64xuGe65hJUMzqebgUPsmNT5Rsl1fSKlycK82C0k21WwzHL1ubFOQNSz+/JHJX91dkDKBACFJg5n3CgiA86Og/b4qdTCsVZHuShcDQpOfu6CTL2Kd4l+xwxgOKHQblVB/RKrNHBwLSLsoTRGpPwwSEdHNgfcj7RC74f6R01KvjDXWGHtRtmgjhmOcRxXsEqDkNn/EawOFqo17pGHIKI+1ABxS0yJYmpKKBmHzQEIhlUcZqLostmK4oqJPDTcfDIzH2i3NHn5fQBI+tvdQCkVZfvMYNlox9kNzzNrgRJI6nYU8p8CgOc6TrqoFPw1T7P46jSSr39t5yMbmnLw2jyPtwkMmS2rB/WnYhwLBOKkNY3I/uHVW0ySWnzkLqHrjKe0eT0E2ePdEy6OQR+vtER+t7NRlDp1ltYTUV0C+qaPOM4+6xejOpkUsFas6Acw4DTAsn2Uh/XvBucaEO0M4s/8UeuMY13SDtEA6KoO50te5s6tBjdlZlcor4vF0jgiYJpC5oU/rXQOgt2fXtwg6TzNrq2PPPPzOchagck15CtrbGjQ4ojkqZ7hj22rxosGmA6WBg4tF/Ebu+nxQms6tBrXapznjSJPRsG/IqTZbRv1nSicfu3gJ80Iu1iy6Oaxkr9sIeqJazZr5y6Ors37pVFFrMC6gxiQfVkDeX5k5u4XpAXGsKigf4EtAUWhHYqQrYrdNqmtVL7bRWzSJZyAzMmm99r0sB/13q6wGbaQ5Btb2g2BTspnVHlnWogxFaKK9s7ge7Kg0I5b4HPRzzxpehHhG1clJp2Bsn+maJvWwyNGulcySM5tVTfJ93BLUZ/pFsh3ajjgKKS1KqqPPv5QXKLZResoD8/9Eigga79O8nh1ht25u/Y2dj2M824QdRgQ7216T65uBrDTfvkDN8dLiT/QvYQ2rLqJnDBsXndkEcWyVZi1FOP0U3TMfJUReS4TlU5r7/PVGUZGiTQPmlnHAte6wTkdf98e+PsVXZFhypzfQ/0ncfwZtqaS9BUD7KdZtVQUo0bxH8p0U3qss8yJuSlXgdaDj1kmD6BI9uCWiznPBqKHNYgYUpT14OaZK/9VL5A1g5S79pQU0wVzVdUSvZPBX9H2NwsljtIY7FfFaTGlpNDKSmsu/xAz/KaioTm7zWXRq1iunNVlsKaIHwcWWMCnuj6Jw8gfTzOpBQjYtdOjF2c5eBhNU6VE2TjU6KS91slZr0bvXM5by7t5zofiQf2cCwuBS+joDObSptgddiX8bmKGInYxIKipsssazwEYRkhKvNxmtK+zTTevkQxGoypxJBSlodGJMnUMNqc5dWzU90dlnmrnZnWmgpgo2Nr39noA1GpO0f8KNeqwnYtF6xpTXuhrNU+/p6QuOv/MqmRz9RkyJzt/ttO6voYV9cUjAwWtdNvk3G7OVLLZv+P6FHSWD9EI8V8U2fGspfUo/7gfw==]==]},
{".slimeos/lib/apps/sounds.lua", 4890, 3511426605, [==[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]==]},
{"SlimeOS.lua", 71201, 914590103, [==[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]==]},
{".slimeos/lib/startmenu.lua", 802, 2004353906, [==[jZE9b4MwEIZ3fsUpEygGlaRTpcxdK3XtYuDAVoyNbFPCv+/ZoYQ0GSohBPf1vvecMjVX4PHiGbRSKThBURRJnsOnkj1Cj3oEqcELhA/FvdRjD87PChOLfrQa2lHXXhqdXhjMDCYGgoH02Dv6Mt9oGaDmlcImS4DmrlOUMec36CzOV5VJegEclOyEB28GwKZD4LqhYMPtGSrjveljOIlm7yRro4x1RaV4fV7/JkFOSDcsuFQ7b6XuCotDuvsqj+WOBmRrQ1R/t3x+GNEaC5KFxQIPOXBpXRr3zKAxCdA+AaU1EzGc95Iiso0gCodDAKgptDjZlyxU/nXz+hLc5If/+AFUDsPEq67RJLuAjrayW04YT0mqCDDjTU4neUtXHWVDTUivGEcE2ngreuton3TEktCSLkLbg2xGrRtFg79njDDoIS5tx8hStoF1WPIRZoi9ubFKy4DqmG0bUDfJ9bUefC/y8gHz8f7o0Tp7YjCM+gE=]==]},
{".slimeos/lib/apps/installer.lua", 17589, 2195708306, [==[3Txrc9s4kt/1K3D0+EImNC3JsePxxpnK2pPH7s5sKslsdkpxUhQFiTxTpIqkLGmyud9+/QBAkKJsZ2av6uqqkkgkGt2NfqMBJc2jMBWTJEzzWemLl74oo0LKzBeruTgXQRD0UgJ5++Pzy18///TuJbx13spwshEHYhGWlRShSJPsWuSFeJlUr5ZjUchF7qh502UWVUmeAWxRyl+K1E2yxbLy1HAJ6Kq8rIokm/EI4nEc72xWLseu82m/fOT41gt4/o5f9HBuya8ffBo5Hx9cPbAgH9Cb7x5swTqfVjNZAZ5imRnsnQB/lM4tvCdTkeUVgM7DKooBNq6qRfnD2eGh44kqlhkIsVoWmciSVMhs0lOPZQ8fukTLsn8LoneXRarlG6UyzIAneGVIuaNPP+xdPfKAEsgaRnoaij4Vs4eGV8aUrzJZ+KRbX4yLMItiM2NrEbOkipfj/SDK54dA7hComc8K7Es/1JIg9LTynkXpd1H4DrCilBqYYaX4QEi75UvU8ENrKwAalr4YzzmYv4PYeAI93aKvL3qaaK6qJUb15WuXdqdJKn8O5/JFkc/Rf75ZuwybAYq2OGuBkdctinxWhPMgXYYOSY+m1EtUKBpwwpI0jp9Nk2ziOgHIbeCLqlhKrzGZPoJAOPVsLTkY6Vp/mpTVZZHcyNI1tghh4lx8+dqbAtufIWYlEymSTCSLMClKdyGLZBHLIkwDcGSUHUz1xCTX06/fA2sLQLGAx7QF/36zkIyS1X79XoTZhOBh7RPkhOVhsF36Ig5Lg26SlNcBvLgMq7CB6JIQIWhj+k++mC+as4GNn/JlVr0Jq7iB4ifmBVh05wuPOOLg6dAA4Plv0hc+TMsgKS+TgiDZs5bVaA+F90gMrlCCLLlz+gAukCQ8wURwq3GSSddxkDlPWab9twrHqQzKvKhcwOgbfbmw5rGn3SEMiMJTMeYvMNPTCodpnfYu0TbBcEGqkGdkUZoggd7f9jbwz1fv378Rz9+8FkkJqaxExiYB25aW8UUso2tfRPjxY4H+iLgCev7l7d/YqXTAYOgOQgApxoDyWk7OhINmbHKXxuxZZAsJKVXW1ECr3esCwA5qlxAy0jwERYYQArYoyiaxKCdNAiqk81aWizwr5QW+RWPoeO+S1w/7fYVhAvaqMBTA4HMwRtQVGEOalwCN3BIVMDGYpUMqTduhFOARA0tTUoDCsx0fEexMa38pwaSKcKVdf4rxrpLralklaUlLc81jsISlFVDMJDDx3d9/RhY7Bn+jQVoPedI088htNOWtiA7LIXTEEQTVLLwBlaCdNa3MJ01qT55CFUWcG7sifpAigDHJipFs03ud3QCnE0F0pxD6VXHVCJmAZqcHMfh7SLbuLNbS4zxDPM7iQGUdlOEX6/krsvlFOPMwyTD9zbHKKxyIAYwknhQUO0bOLyCNg+czmVUOhhPnXZrM5d/fHWjLtWelgIU9z8EipUyqvNiQXKYQdiaOjuXjworkml8reIeLBHC4DlUCUAjAc8DFANUCmFjLw336A6+p2sCHHwoZLYsSgvf5AAoyIAY5ECQTqLwM33RO1sIC3Wn35ZgEpHxcPWkURu0wXo1Ba//F0C3DRTMbp3XghocA2eLwbVmA1iN4e9nIb0kl55ZUagQgFcCOwwGiJoQQoMZOTY0GF5BHtrOFGVJJg3gg6qM9ZkLlCQNoov9WeVNLUlU4lkBNkeObtfEnZJW0lLACEhyLwJgJvmN6DNMBYiCsKgK9R0F0+UYZ3khMzO6CUivGHq3vSVJw8oM4iWmThIbyxYE6rZLJloFcQ11SQrouVIED7+bhtcSZ9LImHhszKoN8ITNF21nV5W/cCAHTEJYMABdhhoOrAhTAUZS0heXTzmwQBwTu8spiE7wVaqzILLmMZxchONhf5cbX3y9kmpZtsU3Akt9FMkuiP4fR9aTIF+4LX3zwxSstvWu5gRV+YOaIt1e4OHwNsqvpsA6t53OE6dnE2fYZ7QJ8cBET5odiCPTg40iPrW3IOC+S33JMD+DZcTBN8xx0GAN8PzjpmwgogcyvnUCnx3VdnS8nxEbvi0Ai/WDw2Bcb/tYHG+eX/e/hK7/tPxZffQP95NRAHxlomtgFfWRwD49r3Kc19NGxDX7SN+AWK08scBt6YKAfD++GPjWMP+7fwsrX7VydYLWazt1oDZYUlvJXH+0edxsehTGM2oAyriN5tW6qIVpDvHETcSggVj2kqfCiHxi1VMgD4RYHIuH0LZ4BWhXtoMxccDoD1PX7Nb5XwXqxHlWbq1G1xrAW5WlelJD2IHIRNmRgUEMLA60DoZ6RghMIuxpWDOaLf/r4768dK7PW45tVxCSbCS7sACxliNKhNyibA7CG41peUNpide7C2EMA8EBQw2MUGUyHFxt88T3HKwB8eg5LofIIhp+iMAAt8RSOIWzBdJDQ0LMTTwqqSzfUkVn8ExBP1mox8HWDiFNL3Kkl7tQSd9oSdwoCTEncrpuSHIDRfVgpZKO+R1OUVGfYeEIu1TMWE1vbDvyLAtqwOQEDB7BOkBGQ2lzVWXOtxld6XFfJqa1GiIWwLFyJjh6cAzntRqmVdDkmWIUIqchdA/4oDVAlixVqAACDQj1qSGTW3TAk6moRG0j1SGpjvZK0SaGsQ+KI+UZVPsOAcdwQXJrM4urPsBhLeKsYkkBvDIX8dS07TqS4XBUG7QJG86gkgRySuczDtQtbeTWjHrfFYOwKxQEyf0hmjmukBxfjJ6yrooHhY0+v9ynCHdtLbC9JM03Ag2BwzDbtoqyOACVK6hgN6kgZ1DauaBNmLTRHNRpGMUQUj3eiaLLT27YiLV4llBVUGVosZZIRtygDjGtAnY3umZbpI4a3Fc2MIVMn246ygSSZryxl51BizW7nDf6Sh4x05GuFrvEA4/Zg08qMrMphH0LWdsI8GnraVXLLU75AWXgAuaYPmQK/DsxXcMgBf6vfMaD4annWGFmhWD9AMeSjwRXzht+HVyi9sRWJxlYkGluRaLxuhvIxrH5sB37yEdGUQwm0y24pDE5ACjpOPBJDK1APVegGzkqLm5Kc2WJJv2jwVQJfamBnjjFZAgR3VFM6wJc29hZiAkDsnYh34DA5EJ85Cg27cLaSYlOadUHw2K/tfODXMeW0y6SGpx4IGeyqnk8h/GQHku877bKPSA6OKMrAdFjck75KSE20WJ0ZvEML70knc4x36BmVRCoNvWpmGSgoOBPZVe0o2miJwThPV1nqQ3P6AlJPxh1OX+czVT5Z5cAN7jTXiJUjocUv1lBD72oUYdwZwliCGfeqtxglmoWbHpAY3VBeVt+ACsQZGLf3TeDQFXiEjHK15ISN8KTFyCi50nsZmkPRifE+oy/09oq1AIA3uCtgSDItpiDUuz+pIeBTWJnLmkThm45QeGKbHL++UsHcYL9pFBH2WtBUYBFNCvqNms9OgO80UCuIzmCHC3/HSUVtoNEJBC7+t28TPG4RHM/UFnKmRPknjYI+wDTFJ6yMwUo8QxKMaBQZJ/wieCMYRHFYuIPhKQzgZE9xNGu1cI31DtB6W5bbMtur2lgHaKx1NQUAbM7AyVXvxRk222gHEMF+EkcpdNOXof5ydOU1OGntJKKwmLyVUeWC2S3NhmylI/IcsiluTYynHoHbVhghPAMc28CDVrhYAuxRDWuqFxweNrzeRbQRFXVD8gszaXPLJHfJaoKpsT1V7b+NcFbYjbY7F6aBTmFrNQ+mebQsXWdZpJ+TrKzCNJVF63Swlt8qyT5gI59Ob4NV/faVzetgqA94AyqczTEsRZteWUk8iECSjt+Df/EBvmHnLC8oAvWm+hQI3k/tAdU+xgZMbxZj41E/4XnR6wnHOnp4n8Nq6scXSaox0iO1uxVSOviB7/YpkN+rwmImK4MThFMtEcqcUut3F3Y1NCvCTcfetZTVOwJ25yW4CgB7MDswSE2PBYbV6XQ9bghY5RjS6TLtED5u5Hv0EdIxIZF8roQib6gWBumsAD6VlDEIWqOkCBrXatjhUbC+5zXlag2OBRM81KptG8apwGn2DNQtjG5zCLJS85jZTi5toG6Gsdn0Gu8CYI8J/AXcBbxFz/KVHD2IN9MkTV0DAZ7uCMdvFDp+o4R/CZrRNn+TlB/s9UOdgiXBsG4HlgtmVrv9IkdzABZQJswEZYmXAQQtWf0jKZNxqur4evYZniYPWJrUHfsXd+7UCMqBAkSNvpWDwWFzirN9OoFBsGfMPatBD9PIAY9Ys+N8hU0xZIgIKniqo8x3nOTpAL7mQRAqTb5boF1GBy5a6XMAc3DLIcVcBWELMk1QHFXpWnukOQfBozc3kxAXsPF/dniI/qbPALxa6YU0B4wWW7NYk21fkwDSs3iL6gvs94PL2zdaBLbcgyCwDWwJVgiRGg2Wj8vUXhogG0cHrcMYtV4Ea5PGSRhjFGGarQ4Ady8S8O0Rd6q9jsV8e0nWoQueQPe5Bb8bJ+jGRHHEjS/qEN/Trq1Gqdffa3j5ngahmV1xHAcakbxnAo1w+BJRvQBQCp4Tif2JOjxw90uvPsmx1u8zR3zu4PmN9lJzibV0tKViBXUvFU/ocN8+HbIt2ZyJdmi2dax7Pw0okSsF0ImppYHOKyL/TmWEfC7aJTHwSIpne8QbxjfYkFe2ZSnBdwSJYpm9l/OFW9+HUkvsrnEquibhHAYltgbz8jOWRvCSL6zUh7CsFXPSAxC+xmwfxqp9h6Wfhips+i8DYPVvyxArFcRHaOpDoErfsNAnv2UwkamsIAjQ0K7EDBy+4bs0LuSRt8vsvoIokvmcSiSt1ntcOdPn59ppGUV9rqXfdN4Ewm0d0UnzlSxcT98g2keQ73RVauyx45aPchtZ4tkaqlEbUOmoEqO2vme6GaFtdWQPq01kjcq6r7JjRkBXW3ybaNMg0xSv2jRxKQI+L8fbbWB6+r/ByuS0kGX84h36Y+1r74DS5EwckqPV1Jr+hTUJGRGTbJisnrPTFCdKLpQY7TTGNsZxaCtvbVvmNE8ndB58f8NUL0aHHz9eEcxnPhbVqOr7Zwa5yTj/5y0Lz3m2UNWGRQvy7EhLnidLYB1e2nslK8HpIStQN/dN5o3eWO1IdVTXcFFwV9aj7gUe7rOjWJcRDFvUwW2wlrQYUbO78ik8/kLFYX2zA16pmx3LUhZRnlUyq+iSx35p/tQVADGi7iAYA2nUAoZ9O4mb/M0c8MmESd/a5xvuXmtSqbdGrG8UtP2/paHmMzZczQHCnaCmcdIMF2zpFuiz7SIQlZ9JsQKhYh1Ft7Nc0NvBM9EQZQORr424LqX4vMFTDLfQ/0ddou3ASybdgdYqFBoWol5EhQwr+SHJIFi5X3rXCXX0Wv0Rv1clFVs9bhkOdQVvXUnye9zJ6mEbZ+j3sLeE7RO/F/O3V35vzu0Ufj3nLgqPgMCT3/DODhoO3dOgVgMHSr+XZ5d4M+i8bufAxvQFunoEVjwxoRUbUefixdkqmVSxCzJ4cRZL3FHBersvW1Tcu6q7UI1OEu7/mp0ztTuO1G6Ou88avLlTpsaI/WDNtonctr+m9r/mLYFpCUrBUKet9c5egt55JuuaUecN/bqAQgeo0hcP8Fo+1owP6t8anDWDVpubRifBIB8ic/52/8LSUpufx3gbpyrSR/9QP3oQ/xLiR4hIhUmdO8SpOGkjPEFZmq2A0wRvBWIzFwUztBFcpDIs7tPywMZBjAchg363wE99iLw/rs/Mntq6U4fhly7WgSerZkay8m5drtW0txWu9hGoP/s14bYDblK+5VtkW1BdlqKgMa/DJpFqBCo9iI5DBkQFqYvVqPcHTWaroXW71di8YRmnWgm5Yo5e4dOtPKkslPVZItY2DZN9m+oxqBJhiab70BNMyhXwjTtQF/kcFghicg9N2YI9FD3LYsVqa97i7/NwfWk33fdMtUSx6UCcevb5B4HX1/GzjmUl+k7KmIoC7J7uXM5lUl7r6rgu0xJVmxHIoVUTbskLD8h8pNSwbkXyG2RhlX2YWgg5rZ4Cn7KEtveNN41IABnvW6LBiUaAmeI+gYBS9hZ53DX8nK++hXJfzyUT3jUR7160Jj6xJ/4nUt41WdUD9uzh6TcvuDsSmTrbDjvUJqy3OypVq3pixmf65s4w2xUZnbrryt0PV79SF1/xpfo1jtWE6wxkRKorxO4OCouoqotE3ivoPY59KmWV5YcNaLqR0u8Te9uh5AizwhslqjMo7Pb3hbs/OdyfWK03YMEXNQG/if8+5QKWGlTs2mfYdHGoc2G3rUYfYtO1QVXENOLxN5wT4CaUOdO1tOjAyCBbWDsciIr8jkLApRylbvRaO6Z7Z9u69n/Nt00aYlP73aYcO4sADlYd3tUVDfQ2RIkE2FxSkXqrdJvV0JDmmLM0vdyKjmGsgYs87Yi1WGxfpEl03aq28TyoVWevghWvbBVwPL5fCa2LWVPI7i5g6UbXuQr6JyRz0gRM5u9P6fsj8b3alLXOR8zdvG4cWPi1EA1ONabtYzj82Vbf3vRToShbNeqdZZoVGrsyWs3ssWGl2UI2q3rWWBXdKTK597aqoRMvXkFyeXpTcOONUUa38JXI6r6zmm2Jud8Ws16b1aylfV/X5CetycOT7cn0m8jtucPT1tyjI7N4+1ze0mp92t2h1W7NblXa/z/0OlCyarUxtxV00lbQ4H9ByK3a4ndEZxbmeUMzt8SU4z+8CBVN47BoBdMo3roB0Fxex+mEPt4/b9542LqH0D4Z52KpfTDuqyPxPWRFMcq/G7H5vJabezJKznsPdtWPV87p9ymQxyCNlYswkkapOMcUBrctji8E7VyaudXV+IkOm5XNAR8pNcg/FXhT424OOqgPPTVyD8qpnFaml9hxl4TbUncgKbCwuhXLo3tgifO53Imkf9f0kQOrda52IkBp3smCpLaP5dqdd2M603t3KG6fvvDdmXbK2FZU7bjcKmt6BFZY3+y7+n8UMHeeEEvzv+QYfSw+ZlePGqeKv9/lid6tXs8/IaKFfuWI9T8=]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 14125, 3126882886, [==[xTprU9u80t/5FRkznbEbxU0CtPShYqZAaSj0xqWQMhxGSpzExYmD7dzg0N9+dnWxZcfQp33P854PENtarXZXe5eCsMOCCiOcdEiXeKRH+mRAfPKD3JCADMmIhGRMbklEYuq6bt899kZs6J0kLPHoyA+2AoEgoWsN9dibjDqJH44qE3vqyE8zmpu35fcqozCpzCphVJm5Y5YMftKp+K0kA29UibxkEo0qUxenVLxRV6Ge0xt75nYmUQwTw2h15ibePKk2SIOkz46aLN//iifcbpB5reG4rt13OwyGv/mxzwOvwkZd699WGFkWDBrwcydbMuVm8RQ3M8SlWKFlrKAsMqR3VLGGaythTF0/3vMjgehOkFFbd/4KwpkX2Q6llhtMmCVQ3tE7xVZtQyBVa9xVSsh+a0/JjiJ8lyITfm91d3tHUvcHDP3GTkjQPQCd14aAwO0FYRjZOy+aDsLt1nYAaJfuCm72yF51B7bJC2Kvoj82gHZgqmJwuVvG5Tt7nyBnQpL7qFZCpPjgg1y/RGHidRKva0tOHHNregxXRKQwH6FPIxYPvgCYhgYsU3foJUwIRT66vWQx9mBfTo9PWlY5Pknke9qL3U445P7Isy2L7LsxSlmKVCjf0rrvHyEwb333M39E94nYIkkpQcEr3SJyc+iqfIWtib0AhPA2CKjA+KAJkd+9rjDnHjDbIgcVf1Txx8yPYluDeaMk8r0YSL5/cLphBag+KNGPJaytLR557Kai91EDDCdB4os19ZeAxclu4HduDiQtiv8kmnhlm/7BPiQtbe6H2YK0hft+KBf4iZjEvqkPl60rSh9DeWQfKq39SO8fgEM1SbImZfPJkM2hlooSSLaGmPDxcvVjtXFFP2nmK6jdAk5Tq0hTaC6zAY0BppcOGybxsYyVz6ZJaOfylJ5+AS/QjVi/74/6+/6o60UHiTcU9JUNwKdwfMqivpeg4XwRgF/cGwAAq+gJuOteGMCPJYdQXem+gvMBBShOjqJ0Vx6hMOXtq72vtumYCscyZHPwFfvurNZUAyfZwDoMDNKBU3PGcU17qTO6plb5lgGckZMU4Nyc9612lvq3C3OlDL6dfW6KdSRT9+MZPSbjAT0hU9+bndNT8XsajumZeNoJkyQc0m/ipUXPyfQCJkzPxnSNTPfC2YhekCm4is4NzllXz0feKFuvTi4gdpBBGxYZHHm9hDbI4NjvDxLaJgMFD1+b6Utuchtk9VAi9e9gb6eKu2v6Ug2zOj3dpmt1sa+NJppeXQ81cGh9XQy9zo006bpwNQyYKrOn1Mso+HW6irGr2qiCU+56Y+E6K3XU75xTVOpqfClxUYAtZZetk9U8vApeKAAgMwNskvUqW1f8sw1qBGyrVoM0oiJgO54f2EBk7N95ksYXjXpzHTIM69C6zvBdk1W2odZRqoE0nFNYCOee02uCxgQf6qQLhMFDg3TCUQIiQqjqdZXVq6xRtlXsZWohh1S5Vy36VzQzH7ZJ2Gs9wLaEZ0K9Awv2YSnLiPiMU/ZKDJ7rCR39Rersb21olzCPjmFLAW8mY05Yt/rKAczZtw5AVrncDySXIlSnppYGI6g2hFsFBiiqqKbSYZsGFvWRMOZqGTqAqwjQIqtFmo28jfVMO2GbtXQtNd5/WoSpwJBq9rrW2GL9HMaULSlRmQzlYVZT8jRsy0wC2SvCeoT1iZAVsFvmP9kAggPzCfuRy5n2hff+qb33k1nNklqtyXWpUD3AynyQwDzH/g1EsrgThUFwIZ1B+gopopEgsh/ScAhIpGcEeAn7k8pk4mlRZ2u182u1H1+rX1yrLddCzpfQ5rH+BlJNf+nGBGpjhpn1Cpemha226/DJSM5GVEkfptp5mUMya+elZsK0DRiDTUfzkCrOqAokljEQ2mxM2C1hEWExYQlhE6ENt29oPUc0gNVNmqeU3SJ7LN5msgpi0baaAoN5+d4+Z9ELFmMZwW5NA53lzOm2xnTRxuaUjQX+ybaMVWyWosexqok/ecEmz9msWndzFRabEzYt3beFze4Ie0vYDmG7hO0R9g4ckbYutos1EtulIAP0kTtvMj8gP2zn7D4nqGy5PTMFadbYW83bvhrwR/YqLq+8EkBAgAEa9t5Qtq94vfsLA5wNQ3u1hqRX1V9s35GUO49p53uDy1bGpfD7B7ROeK1RyVz8B8p2quxACP3DtuH6pPg/vKElTAtch4Crk8N1RIFgdihwHW3ThkRxlKI4N4tT9pGwT4R9pqCMQCaEhAPFGE7/WBDEEWEfiJ7ipIl6/m9JFF9QFGALOXf7WMj9Sn/f5NTU4+WpFYa5VBYH9ConhJ1SNEAQiU4QSfoCSR5Jg9xy2GPHsPlf0V0VOT2zU73u9QnvO5kKpZ+R5E4YhFHs8gAWAzDjU4Cp5/uILUo9xjeNCILzBWFtwr4LjeJ10AJ2YaoBb1CbnVO9/W+l7ThVrvPKgZ9Q3gBdawsI3njD2lX2fUswAWDPcZEdfLAbNXYOObKfiASugm0g19LvmvIZvHsGJ31gogjDg4n3GLNCdXBxEPOFEP/ZmFj/sogxlyxNRJGkE9KdrBf2ErfbyeHG6oBY019gV6JsEr6mtCUrCYjxlqrLOSlJozYdkg8sGKolNYMUU5tYb/4WrwUK2ujXTUoEtRq9qGQ0/u1f4C/ROL5uoyP4ochvQY0qXULho5v4Q0/VzGPAENhh7HbYqOMFpzhCloHFcuZn0X14xIfwDRlM+UvCXzlIlQ7//OVz+JLDo5o9bO7HENxJ1488gYXCbDYMJyNQ/FdEEEGBTHA/USKotOvu2kZpPcc31WqvCWeEc8Ih1Z7qgD0tBmzJGoO5U+9EJj0FosA6OOWva4AnwZ07QSIo4E7UPvahEoN1ksFkyNUrLAiKpfCxSSmdXaCTe4T3tFPMOV36VLHzD3teEBT3qAhCF9Lj9GSgOxurVxmh0DJTHeM9qmHEJ6EH1sIiEI9l/9MAymamYAaU6RF0NqPIb4MP/i9EA0FK5lB76FDBuUuKNhVFvEeeWAYpQVRGHs1BDxAVIgUHD2JvbKX88QEx8hxNU63hFFvBab8ok9dA0emJbRCeSH0QGyF9R7YTcu8kmCHkeWEvFJgxOYXLb8bg15vxX3O2grBsZ7zlnQHywGyeWlNuTa+4NV7p1swf2Zrzp7bmV6087tv8B+E3OiwFhW45/yF75Gp4SH+4vbAziW1dpBKNyuYjXabwkdFjp5QLFywElk+t4TUjiYe05/a95BzwhjPRC7J5oBceUx5KQYeCaaRKuAU1fkvruv/BI6MB8gPbnoBPd4h5lG+RyqIVpvNb7GM8Eili8HCFPjyNgbr0MAFJckob+o+321XlWi98uFj60qZmpbYPW9CJPOxICc7se8FQuh+JnwQe5TcgIaAQGEXPaZ0sYuwm7/nxDbbKYJNB1J/YUMjYIXNDvHNUuo0qv3228bxJFsbIAkfWcGSdzIzv4iAxLYHWNsnAndVeQnZnwAxyMI2XADOorTkE3s5pYxN/W/Q1ibzYv2McOEAVJrE8aRF6BOIW8YCPid6D+wdiCptokZJUlCQVISkcb2TvGKdp/YGEo70IKthMocFc79LIxpNCH6/Q6ME4yBPH7KkUnIZ2GyVdE7M7ko+PsochHITR7MhFTAWSVeHrdKk64RPCp3QIE8WRmvo4o5B5uy5br7iuDdNkZm9V8HQAM3LxEKfWfzKm4ryUT5Sbgw/w57pWBdHwCTZZK5PY61o6LEzLIacCshd5noCEkqbnQ4LXkInneAa/QBnJ1TTLuasqhHAWn6kDSzHd+cVMv7fKZ9VVoEiEpfGsUJPipxoOI2b4/8sUN2OgWcaAqFvMmiZTg5+GGqxIOQNgvpOqz3wbtWI3aQV93jUZGB7v/t7CRrZFrE/iB7CJE8jzB3JvYWcbRk7ED46IVjeOoBOBkUPxgyOi+Y0j2PyGkT3xgyOiG/6A3eQVYGNwuXaVD7eQFWsVH1w2rhRXAeNeQG2hcIPL5hVoHJafkBAiEFiDoFqo37+E7k0tR90NwEnOX5E3tnExx1FbjS/iYoH1b0sIwqcNsirWyWrW8ZzOqz5EUiB1PNeti/G82LrQez+ewxYKHGIVn/gFZZJE58rNnV+UoCtIA1JrdDRWnmqf8jnhi0K3lhQaqvI0dPrYaahCdPebp4rikJAnjwOEkyT2u/KgR54AqyYbv8ulXOkBg+4gEWxIdWvAGvNqfKH90lsqsQA3n9HjphP2KH/7VC9A7Ib2eO8KwIWmgJirV9yhtylZfJfiPQKb7+AdjwQDjyg0+I7obVzynSvVdTuqNrBRxXfFgNsNO9jTyq9apgxiaezSqQX3KF4J2dSvHmVHqqts/85JmqNyaHsT/NSe86yJvlu6WhDcHjpa4VnFAmZvVU140ZR+SzROMUv9UIUCdC9rKupUSKgpR2LM3f1M5Uct03dZB5R9ducgKvjfdGC3NcS+cdZTDvE+h2MhIBYIkepKK4cjD2Hzd4S/JxxK1VaWk+Zbws5jfWJMT/X1AG05B8XzNv5Bf2llx6iMSee6pVpmEC8+ZM6nRXm9qu1WTZoa9wlaVwrRDm1iFw2EPTXl/M9ah62u0kiPmY1fmt+vnHIz+sMTWMXXIc3uc/EjOrIzF587Xwbfb17MikFso77bGbDIvn7vxgFkbp/HnvTI5odLaSVXYmBNllEvHfzBdVwXeHeEjUAuAoG2mQsy5hEGkxGy1qitsg0HwNhGRUzEgpPJIKmjHzDCj1x3pOXKAp/FQjpv8QkF1L00ry9dQXzbg2pqCPpgEY3OUWYH7yLS5oMr/yhyMFwj7Po93+tKSRWgPhH+maZdM8RDrGfdF8+GL55BiW/4gwwP7FK97ogy7ZPM2j8rvj5S/llte3hDkrDLFo/ixvnhjZgvAamBxjrFT5bZ2E+Fxj8SzXEhpQJj5QcqoZJ2rM9jiulQtbGVJYU47Si928YPIFXQ5yviWLcUf1neKDM2k2h5/ID1Qf78AcYgPxBFRa6MEN0zwr8sFxOYBvAvlDbVRSQzJdQNrbW0l/UVK4zimc3Ksl/hvVqzWmirXa0I75JdoTMnhxHEd3pvRR4mgWHERn3M+RZeEIQzeEC7Ej8qwMHzkPVhOWY9KBQsgTJVZGGkYyQlArMqvk2/QmlHJV4J9dOkKAchpl6ypNq46rkxm3q2eRiIj1J6P3XoM0ZwoJuK3ikOryzl3/+gsDP/xb1qUWUpzXu8quRlpcybUcyzygbwwqUfrBwazQlZ6BHJpHOYb0ocZu2IlbSqTKNvvrgsv/uQCaeVnk5r63hMuKjlJWVOhupPK52SEqektikpasqqmeaVOqDG7t5cN/cwf29eqVpdZO1YtfyJwLM7C3VDlVWJ0MQSYWXp5Jl/xUOFDrzc2DpqHlMPacdUdAJpq3A6J2NPxQN3w7xvBAJ+stw4EYSpjmbD7NjKCslsrRtnyLq9XjhDVkhPaYm6q7EzynvV4knA36possICyT0FmuQdTn4KtHSrr+TLGXz31CN896pc9yGK92FTb3FiEp+z75Or8prm9zlUY98yW9s0G7rijp2joc4pIJG0SwZNXoFV/k3Qfa4iR3b/FljBT+Kiiro/i+/vZAJZfreBX0i1+AszohOZ9ZsNM8rVAcvXmjGAnbM3lB9XlGEUbxD33RC8lKwe34E4kT8RfPU9GkWeujCOuS4/cRSynMVo5oA3JDq/FL/YKhBF+VfNWJveP/xfNBI7yt8NncQ7ysvqyL87vH25ytt43/he3K7l38m8DltGFvDfI+Gc8tMavIYL2Nga8x7klfLlGlue68Fmie4b5W0yBET8lAwBEz8j8Rzzh3kVQlu8wMdFFbKLYTgF+YhGP1FFunrLbgqjNB/SQudJH1Xcyv+1c5D1Jr2fN1ASiwYKYt4Uz/D/7KHvygb4DkLxpHjj+28RqL1+CZMG7VDUYcR/sqxbKuSun+AXDP16m27IRa/f0PXq6kL5t2Xjbv2ZbUfhDE279T+07NaTht36E7uWRXe5fZabYxOtca1q8zqUA8830CrX0CKbv2uNnrTG3v+DNZqhCsoLdVifqy8GeHcBHuT5bVqHhLFnwjnp1QvzGoHY/fyntA0odqxw60BRtAU5eeG0LjGO/QgKBf8t8N8M/4lvxnkZIHlwxNmaUtn93BEmeUuOyFfCBoQFhK8T7v8H]==]},
{".slimeos/lib/finderutil.lua", 5517, 1037052213, [==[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]==]}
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
