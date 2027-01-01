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
local function bootRu()local p="/.slimeos/prefs.tbl"if not fs.exists(p)or fs.isDir(p)then return false end;local f=fs.open(p,"r")if not f then return false end;local s=f.readAll()or""f.close()return s:match('language%s*=%s*"ru"')~=nil end
local function bootTr(s)if not bootRu()then return s end;local t={["Welcome to SlimeOS"]="\196\238\225\240\238 \239\238\230\224\235\238\226\224\242\252 \226 SlimeOS",["Starting Up..."]="\199\224\239\243\241\234...",["Loading System..."]="\199\224\227\240\243\231\234\224 \241\232\241\242\229\236\251...",["Loading Finder..."]="\199\224\227\240\243\231\234\224 Finder..."};return t[s]or(s:gsub("^Loading (.*)%.%.%.$","\199\224\227\240\243\231\234\224: %1..."))end
function bootUI.draw(progress, status, extCount)
status = bootTr(status)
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
local hdr = "SlimeOS 3.0"
if cardW >= #hdr + 4 then
term.setCursorPos(cardX + c((cardW - #hdr) / 2), cardY)
term.setTextColor(colors.white)
term.setBackgroundColor(colors.blue)
term.write(hdr)
end
if cardH >= 13 then
drawLogo(cardX + c((cardW - 16) / 2), cardY + 1)
end
local title = bootTr("Welcome to SlimeOS")
local ty = cardY + (cardH >= 13 and 8 or 3)
term.setCursorPos(cardX + math.max(1, c((cardW - #title) / 2)), ty)
term.setTextColor(colors.black)
term.setBackgroundColor(colors.white)
term.write(title)
if cardH >= 15 then
local sub = "Release 3.0"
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
w.write([===[local function a(b,c,d)do local p="/.slimeos/prefs.tbl"local f=fs.exists(p)and not fs.isDir(p)and fs.open(p,"r")if f then local s=f.readAll()or""f.close()if s:match('language%s*=%s*"ru"')then local t={["SlimeOS has stopped."]="SlimeOS \238\241\242\224\237\238\226\235\229\237.",["Press a key to restart it."]="\205\224\230\236\232\242\229 \234\235\224\226\232\248\243 \228\235\255 \231\224\239\243\241\234\224.",["Ctrl+T returns to the shell."]="Ctrl+T - \226\251\245\238\228 \226 shell."};b,c,d=t[b]or b,c and(t[c]or c),d and(t[d]or d)end end end;term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])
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
-- SlimeOS System Release 3.0 build 155
return {
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8930, 389724709, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20828, 77450897, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 1970, 120039330, [==[hVVNbxshEP0raM9WpDRqqx72kNppFVVJrTqJqhwqYRjL1BgQsN5so/z3zsIusM1W8cHiDe/x8WaGlZpRSWj9/Cx4XVFjJFQLSbcg64oQUi2e6neLtr5YCA9HhzTKPPK2uvHVwsMTgssekLu9cGSpj6bxYKuXxbMDU3vbAA6Dxu3BSs0Oo2wz4kTwgh0EuEQY8UhgpXw50eIlWJrBcSOp1zZNHxsn0vxND8ha0g4yg2nlrZZpjQjJmiqQicThJFg+4CrCs7OzfIfONYZTD+kSnUPjyH0IlkylPRjKR94tQtyN55WYpWardfYrBWbMteA8tSklPyKcnGzfeK5ble3HpK0wEEgvSOsLYCfK/H9BFErgPZbAh2kJaANpre9hrAC4GybGXYGLdKirMB5YrrBVQRv3HayANuycuDjfbz3ha8kxe6ViiPxH4+gp5ySMD9DV1a9NUvRHLUqGN0YKVmRylQNRukpS5CYdlYKmCrmhByCXMTLDFWqnR+pX8OQ64Lj69byh2F5bmrtgjUn8HPBA9pa6/VyFYPM4KJrHZX9boaoJjUo5YeIV5CzbWKFSftcRDLQ4NXMQ+A0s10QE8cpXORchnKoyVtFYlX0dhao8P39dlo3iydL7MI5rPxaVcZp/oFh+0pZNOtTPJGTadMV7gSA9Fv040pfzdENdrqR1BFHwkAVS5NLA/kALikRsQiBmIiov519Z3YaFUpvrliwxsNXU8mzpSUCbLX1AFC39+NrSSO3/sWLxnRyX3nbkOsDh/DuhePGiljJFj1DIbgN8W1Y+pChbBfi2zIk/pWwT4NuyA04Vsm8B/iMb7XMGmKAyO7iJgfjBvEATP01NZBKoakxuK4T4VcgP5dH4Ljbv2Bp9hNzFfsafBd9YRehf]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 43983, 2921467063, [==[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]==]},
{".slimeos/lib/vfs.lua", 9272, 2363905064, [==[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]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[nVfdT+Q2EH/PX2GFl0S3TY9T7wWJSj2Wh1MPFhXae0AImcS7627WTm0HjiL6t3dmbGed/TiqPrA44/HMbz48M251zVtmtHbslFVVlbVEmMLXC3sUxkqtYJ0fV+/zCWuMRBpuvrLXwNtbYabSAHFuq1qvH6QSBUnUhuWVbeVaaAun83A8L7N5r2qHoqeVEQtpnTBFI+ZlJufMPXeCPtg/oNjxh1bkKCrSK1z4TeuMVIucuaVQzAjXG8XmvLWCCdVk0yoovI2n7gAkrLPA6kwvMuT0hgygeO2Klj+IdsJMr8oo+YUREWRsNuEDf1+DwsGYF4KLnltrJZ02YL+TriXSRSRlUs01Oi5oLtSEdWWA8zRhS9jrqoVw1/JvUZTZACRHwgnLIWTsCX/yb7RewvlK2jPdalOUjKuG5fRBHvRLFhCBWX/10ogmh1AC/EnGCQSFF9dFfiOsA+Bb8LrKCveJ16uF0b1qvLIaf2310AK9ZMRyI7650ebTUjqB5+tWcMRHbGe9sdpcaVscT9gxEp8M8BX5NWbO7JrNfs0H0wkScyCZWaFcjsDLiUd7hlL/J9yAaFBDssA1qfxriIrYle+jZWOo0GriBPvesffVR8xpy35mH32aIiNQKWEGN/kDNjUTLUSqD7INQODalfvzrIOrAJQ0z64i6UCebdLps1qFbCIb4POLeBRtUcKtveKdMOkuEcL+ntRhQ+qwji/2OAz8oaA6dJUST1fAAVLSC5yfLUW9YlKtgBtVURrr3nU9RN7w53zjOzx+g+ZussVhzoaov5labkCZwALp+2DNNgiYtGBU23okkcG7O+QMOxwpqkppnKbSrlig7oZqQNYAG1zuKyMw9WFjhA+ieKmJJw/lyCemo5jkX7BkhSg67QtnQRIhorSJArFIKK3AHRBYUEsMS26n3PFBobv9cEfpxd3yhP24X+QF3DWHHHCszATU5ETcL30j9Y68i97K+hBEOuJDDQJTv7sDxev8T1HvVK8J0/b+P3p040/UtscblJf2vhKoiYKIxyOu0Q6E38oGow3NIhRmAojlF71+CXBEIFBPImVEwRSIkM4Tlu+Wg7VuxHrcdIjwVinA9vEVukIrrI0dJH57pF+pZ0yy/DfRKOFCwApDX3B61gkVvZNr+PDH6lZbOAegoQ2t4SbBxf48Dae1xRhH+ufp3sLiw4riR1HF/kyqdVAcfeXxMSSjl0edArDsF0Iw90gJ8Nlbfred4KtxGb6OpB3fJ6MF6OHNc7i6e+rpJyG63VIajndV1/JnSCEobUtukBEL3ocQBDpLQQhQsH499Pb5zVJVh4ik5pwNtLfbynTUVabYTzDBZiqm1ixkx2w+zw/3ErpOasd8kIWaZokjYTBaKGzHOBywjXW+Fi4gE4ysSXI0MdBG9Vg8yhrzI0Hyurcyb0y9AXHbtQt6l+yWwvCWBgOcX6F2wQW4EG6pGxv4j7YYw26oxy+v2ISxFNEwC33ROt62w9gGv9NKGKPDXJ7O1q3mze84nvs5uBgKH0zq0sLQXoThfVz4sPzMQfU9OFyCS6RisuMSBMC5FnJkOFayRqNMZDux/UPxw08lOwUXVm3P/Vweh2uIGKDE4RlAIX+RPBeCPK8P7cXCfX9++Qd6AFwyF+qxKGMYNUwGMMZjLHDYJ8GEQnkzNvsdsLfFXJWxhKPxeoVScbX1+vCnozdvjwa/vmPH2KHIGSgo/Uvdja4ZQPYuxMN7UvF16slxyC9hE8JD7gxtG7LFX4F9WQTs5fAA84kR9bhECQlBoTF5TuMCeDfPI3dHVgHi2yOEHcx98ZhP6d9kn4h4nygRh77Xu23H4M0BDz+mATRkXgjQUBCjEGAO8OgwFYstGgqsPLTERU+Gd8NOGW4QlTkMP4QeJdFT0qBrTjdPzPQGILjEpJdYEyhrYLPTqqGX5+u2qfAaRPUTJuH5pvXKRps5WFskJsTa4q/4rbyL6clHSJRsk2GuQ5cdMpZGlI0CX+CSFyiZXtCMGy/A8FjcIWAyjqfyA2/HDbjtqHJ0xoQlYRpc4kPxHY/n53jztgsqhizzL+3d0hZOTrN/AQ==]==]},
{".slimeos/lib/apps/sounds.lua", 4890, 3511426605, [==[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]==]},
{"SlimeOS.lua", 80420, 3251875656, [==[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]==]},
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
local trU;do local ru=false;local p="/.slimeos/prefs.tbl"if fs.exists(p)and not fs.isDir(p)then local f=fs.open(p,"r")if f then ru=(f.readAll()or""):match('language%s*=%s*"ru"')~=nil;f.close()end end;local W={["SlimeOS System Update"]="\206\225\237\238\226\235\229\237\232\229 \241\232\241\242\229\236\251 SlimeOS",["A previous update did not finish."]="\207\240\238\248\235\238\229 \238\225\237\238\226\235\229\237\232\229 \237\229 \231\224\226\229\240\248\229\237\238.",["Put the previous System files back?"]="\194\229\240\237\243\242\252 \239\240\229\230\237\232\229 \244\224\233\235\251 \241\232\241\242\229\236\251?",["Previous files restored."]="\207\240\229\230\237\232\229 \244\224\233\235\251 \226\238\241\241\242\224\237\238\226\235\229\237\251.",["Could not restore:"]="\205\229 \243\228\224\235\238\241\252 \226\238\241\241\242\224\237\238\226\232\242\252:",["HTTP is turned off on this server or computer."]="HTTP \226\251\234\235\254\247\229\237 \237\224 \241\229\240\226\229\240\229 \232\235\232 \234\238\236\239\252\254\242\229\240\229.",["Checking for updates..."]="\207\240\238\226\229\240\234\224 \238\225\237\238\226\235\229\237\232\233...",["Your System software is up to date."]="\211 \226\224\241 \239\238\241\235\229\228\237\255\255 \226\229\240\241\232\255 \241\232\241\242\229\236\251.",["Download and install it?"]="\209\234\224\247\224\242\252 \232 \243\241\242\224\237\238\226\232\242\252?",["Not enough free space on the computer's drive."]="\204\224\235\238 \236\229\241\242\224 \237\224 \228\232\241\234\229 \234\238\236\239\252\254\242\229\240\224.",["Not enough free space on the System Disk."]="\204\224\235\238 \236\229\241\242\224 \237\224 \228\232\241\234\229 \241\232\241\242\229\236\251.",["Installing..."]="\211\241\242\224\237\238\226\234\224...",["The previous System software was put back."]="\207\240\229\230\237\255\255 \241\232\241\242\229\236\224 \226\238\231\226\240\224\249\229\237\224.",["Could not put back everything:"]="\194\229\240\237\243\242\252 \243\228\224\235\238\241\252 \237\229 \226\241\184:",["The computer will restart now."]="\202\238\236\239\252\254\242\229\240 \239\229\240\229\231\224\227\240\243\231\232\242\241\255.",["The update server sent an unreadable manifest."]="\209\229\240\226\229\240 \239\240\232\241\235\224\235 \237\229\247\232\242\224\229\236\251\233 \236\224\237\232\244\229\241\242.",["Press any key..."]="\205\224\230\236\232\242\229 \234\235\224\226\232\248\243...",["earlier version"]="\240\224\237\237\255\255 \226\229\240\241\232\255",["unknown"]="\237\229\232\231\226\229\241\242\237\238",["copy is incomplete"]="\234\238\239\232\255 \237\229\239\238\235\237\224\255",["file and its backup copy are missing"]="\237\229\242 \244\224\233\235\224 \232 \229\227\238 \234\238\239\232\232"};local P={{"^Cannot save (.*) on the computer's drive%.$","\205\229 \241\238\245\240\224\237\232\242\252 %1 \237\224 \228\232\241\234\229."},{"^Copies are in (.*)$","\202\238\239\232\232 \226 %1"},{"^Installed: (.*) %(build (%d+)%)$","\211\241\242\224\237\238\226\235\229\237\238: %1 (\241\225\238\240\234\224 %2)"},{"^Installed: (.*)$","\211\241\242\224\237\238\226\235\229\237\238: %1"},{"^Server: (.*)$","\209\229\240\226\229\240: %1"},{"^This address is not allowed: (.*)$","\192\228\240\229\241 \231\224\239\240\229\249\229\237: %1"},{"^New: (.*) %(build (%d+)%), (%d+) KB$","\205\238\226\224\255: %1 (\241\225\238\240\234\224 %2), %3 \202\193"},{"^Downloading (.*)%.%.%. $","\199\224\227\240\243\231\234\224 %1... "},{"^Cannot download (.*)$","\205\229 \241\234\224\247\224\237\238: %1"},{"^Cannot write (.*)$","\205\229 \231\224\239\232\241\224\242\252 %1"},{"^Cannot back up (.*)$","\205\229\242 \234\238\239\232\232: %1"},{"^Verification failed: (.*)$","\207\240\238\226\229\240\234\224 \237\229 \239\240\238\233\228\229\237\224: %1"},{"^Update failed: (.*)$","\209\225\238\233 \238\225\237\238\226\235\229\237\232\255: %1"},{"^Copies of the old files are in (.*)$","\209\242\224\240\251\229 \244\224\233\235\251 \226 %1"},{"^System updated to (.*)$","\209\232\241\242\229\236\224 \238\225\237\238\226\235\229\237\224: %1"},{"^The update manifest is incomplete (.*)$","\204\224\237\232\244\229\241\242 \237\229\239\238\235\237\251\233 %1"},{"^(.*) arrived damaged or the server is still updating%. Try again later%.$","%1 \239\238\226\240\229\230\228\229\237 \232\235\232 \241\229\240\226\229\240 \238\225\237\238\226\235\255\229\242\241\255. \207\238\226\242\238\240\232\242\229 \239\238\231\230\229."}};trU=function(s)s=tostring(s)if not ru then return s end;if W[s]then return W[s]end;for _,x in ipairs(P)do local r,c=s:gsub(x[1],x[2])if c>0 then return r end end;return s end end;local a="https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/"local b=".slimeos/update"local c,d,e=b.."/new",b.."/previous",b.."/journal"local f={{"Finder","System Folder/Finder"},{"Imagewriter","System Folder/Imagewriter"},{"Updater","System Folder/System Update"},{"System","System Folder/System"},{"Loader","SlimeOS.lua"}}local g=...local h=fs.combine("",type(g)=="string"and g or fs.getDir(fs.getDir(shell.getRunningProgram())))if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))then for _,sn in ipairs(peripheral.getNames())do local okT,tp=pcall(peripheral.getType,sn)if okT and tp=="drive"then local okD,hd=pcall(disk.hasData,sn)if okD and hd then local okM,mp=pcall(disk.getMountPath,sn)if okM and type(mp)=="string"and mp~=""then if fs.exists(fs.combine(mp,"SlimeOS.lua"))or fs.exists(fs.combine(mp,"System Folder/System"))or fs.exists(fs.combine(mp,".slimeos/System.pack.lua"))then h=fs.combine("",mp)break end end end end end end;if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))and(fs.exists("SlimeOS.lua")or fs.exists("System Folder/System"))then h=""end;local function i(j)local k,l=1,0;for m=1,#j do k=(k+j:byte(m))%65521;l=(l+k)%65521 end;return l*65536+k end;local function n(o)if not fs.exists(o)or fs.isDir(o)then return nil end;local p=fs.open(o,"rb")if not p then return nil end;local q=p.readAll()p.close()return q end;local function r(o,q)local s=fs.getDir(o)if s~=""and not fs.exists(s)then fs.makeDir(s)end;local p,t=fs.open(o,"wb")if not p then error("Cannot write "..o..": "..tostring(t),0)end;p.write(q)p.close()end;local function u(o,v,w)local x=n(o)return x~=nil and#x==v and i(x)==w end;local function y(z)print(trU(z))end;local function A(o)local B=fs.getFreeSpace(o)return type(B)=="number"and B or math.huge end;local function C(D)write(trU(D).." (y/n) ")while true do local E,F=os.pullEvent("char")F=F:lower()if F=="y"or F=="n"then print(F)return F=="y"end end end;local function G()print("")print(trU("Press any key..."))os.pullEvent("key")end;local function H()local p=fs.open(fs.combine(h,"System Folder/System"),"r")if not p then return 0,"unknown"end;local I=p.readLine()or""p.close()local J,K=I:match("^%-%- SlimeOS System (.-) build (%d+)$")if K then return tonumber(K),J end;return 0,"earlier version"end;local function L()local z=n(e)if not z then return true end;local M={}for E,B in ipairs(f)do local N=z:match("\n"..B[1].." (%d)")or z:match("^"..B[1].." (%d)")local O=fs.combine(h,B[2])local P,t=pcall(function()if N=="1"then local Q=d.."/"..B[1]if fs.exists(Q)then if fs.exists(O)then fs.delete(O)end;fs.copy(Q,O)if fs.getSize(O)~=fs.getSize(Q)then error("copy is incomplete",0)end elseif not fs.exists(O)then error("file and its backup copy are missing",0)end elseif N=="0"and fs.exists(O)then fs.delete(O)end end)if not P then M[#M+1]=B[2].." ("..tostring(t)..")"end end;if#M==0 then fs.delete(e)end;return#M==0,M end;local function R(S,T)local p,t=http.get(S..T.."?t="..os.epoch("utc"),nil,true)if not p then error("Cannot download "..T..": "..tostring(t),0)end;local U=p.getResponseCode and p.getResponseCode()or 200;local q=p.readAll()p.close()if U~=200 or not q then error("Cannot download "..T.." (HTTP "..tostring(U)..")",0)end;return q end;local function V(z)local W={files={}}for I in z:gmatch("[^\r\n]+")do local X,Y=I:match("^(%S+)%s*(.*)$")if X=="slimeos-update"then W.format=tonumber(Y)elseif X=="build"then W.build=tonumber(Y)elseif X=="version"then W.version=Y elseif X=="file"then local T,v,w=Y:match("^(%S+) (%d+) (%d+)$")if T then W.files[T]={size=tonumber(v),sum=tonumber(w)}end end end;if W.format~=1 or not W.build or not W.version or W.version==""then error("The update server sent an unreadable manifest.",0)end;for E,B in ipairs(f)do local Z=W.files[B[1]]if not Z or Z.size<1 or Z.size>200000 then error("The update manifest is incomplete ("..B[1]..").",0)end end;return W end;local function _()y("SlimeOS System Update")y("---------------------")if fs.exists(e)then y("A previous update did not finish.")if C("Put the previous System files back?")then local P,M=L()if P then y("Previous files restored.")else y("Could not restore:")for E,B in ipairs(M)do y(" "..B)end;y("Copies are in /"..d)end;G()return else fs.delete(e)end end;local K,a0=H()y("Installed: "..a0 ..(K>0 and" (build "..K..")"or""))local S=a;local a1=n(fs.combine(h,"System Folder/Update Server"))if a1 and a1:match("^https?://")and not a1:find("YOUR_USER",1,true)then S=a1:match("^(%S+)")end;if not S:match("/$")then S=S.."/"end;if not http then y("HTTP is turned off on this server or computer.")return G()end;y("Server: "..S)local a2,a3=http.checkURL(S.."manifest")if not a2 then y("This address is not allowed: "..tostring(a3))return G()end;y("Checking for updates...")local W=V(R(S,"manifest"))if W.build<=K then y("Your System software is up to date.")return G()end;local a4,a5,a6,a7=0,{},0,0;for E,B in ipairs(f)do local Z=W.files[B[1]]local O=fs.combine(h,B[2])local a8=fs.exists(O)and not fs.isDir(O)and fs.getSize(O)or 0;a4=a4+Z.size;a7=a7+Z.size-a8;if a7>a6 then a6=a7 end;a5[#a5+1]={name=B[1],target=O,info=Z,had=fs.exists(O)}end;y("")y("New: "..W.version.." (build "..W.build.."), "..math.ceil(a4/1024).." KB")if not C("Download and install it?")then return end;if A("")<a4*2+8192 then error("Not enough free space on the computer's drive.",0)end;if A(h)<a6+256 then error("Not enough free space on the System Disk.",0)end;fs.delete(c)fs.makeDir(c)for m,a9 in ipairs(a5)do write(trU("Downloading "..a9.name.." ("..m.."/"..#a5 ..")... "))local q=R(S,a9.name)if#q~=a9.info.size or i(q)~=a9.info.sum then error(a9.name.." arrived damaged or the server is still updating. Try again later.",0)end;r(c.."/"..a9.name,q)if not u(c.."/"..a9.name,a9.info.size,a9.info.sum)then error("Cannot save "..a9.name.." on the computer's drive.",0)end;print("ok")end;y("Installing...")fs.delete(d)fs.makeDir(d)local aa={}for E,a9 in ipairs(a5)do aa[#aa+1]=a9.name.." "..(a9.had and"1"or"0")end;r(e,table.concat(aa,"\n").."\n")local P,t=pcall(function()for E,a9 in ipairs(a5)do if a9.had then local ab=d.."/"..a9.name..".tmp"fs.copy(a9.target,ab)if fs.getSize(ab)~=fs.getSize(a9.target)then error("Cannot back up "..a9.name,0)end;fs.move(ab,d.."/"..a9.name)end end;for E,a9 in ipairs(a5)do local td=fs.getDir(a9.target)if td~=""and not fs.exists(td)then fs.makeDir(td)end;if fs.exists(a9.target)then fs.delete(a9.target)end;fs.copy(c.."/"..a9.name,a9.target)if not u(a9.target,a9.info.size,a9.info.sum)then error("Verification failed: "..a9.name,0)end end end)if not P then y("Update failed: "..tostring(t))local ac,M=L()if ac then y("The previous System software was put back.")else y("Could not put back everything:")for E,B in ipairs(M)do y(" "..B)end;y("Copies of the old files are in /"..d)end;return G()end;if fs.exists("/SlimeOS_Boot.lua")and not fs.isDir("/SlimeOS_Boot.lua")and not(n("/SlimeOS_Boot.lua")or""):find("/SlimeOS/SlimeOS.lua",1,true)then pcall(r,"/SlimeOS_Boot.lua",[===[local function a(b,c,d)do local p="/.slimeos/prefs.tbl"local f=fs.exists(p)and not fs.isDir(p)and fs.open(p,"r")if f then local s=f.readAll()or""f.close()if s:match('language%s*=%s*"ru"')then local t={["SlimeOS has stopped."]="SlimeOS \238\241\242\224\237\238\226\235\229\237.",["Press a key to restart it."]="\205\224\230\236\232\242\229 \234\235\224\226\232\248\243 \228\235\255 \231\224\239\243\241\234\224.",["Ctrl+T returns to the shell."]="Ctrl+T - \226\251\245\238\228 \226 shell."};b,c,d=t[b]or b,c and(t[c]or c),d and(t[d]or d)end end end;term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])end;fs.delete(d)for _,ob in ipairs({".slimeos/System.pack.lua",".slimeos/Finder.pack.lua",".slimeos/lib"})do local op=fs.combine(h,ob)if fs.exists(op)then pcall(fs.delete,op)end end;local usp=fs.combine(h,"System Folder/Update Server")if not fs.exists(usp)or(n(usp)or""):find("YOUR_USER",1,true)then pcall(r,usp,S.."\n")end;fs.delete(e)fs.delete(c)y("")y("System updated to "..W.version.." (build "..W.build..").")y("The computer will restart now.")G()os.reboot()end;local P,t=pcall(_)if not P then print("")print(tostring(t))G()end
]====]

local BOOTLOADER = [====[
local function a(b,c,d)do local p="/.slimeos/prefs.tbl"local f=fs.exists(p)and not fs.isDir(p)and fs.open(p,"r")if f then local s=f.readAll()or""f.close()if s:match('language%s*=%s*"ru"')then local t={["SlimeOS has stopped."]="SlimeOS \238\241\242\224\237\238\226\235\229\237.",["Press a key to restart it."]="\205\224\230\236\232\242\229 \234\235\224\226\232\248\243 \228\235\255 \231\224\239\243\241\234\224.",["Ctrl+T returns to the shell."]="Ctrl+T - \226\251\245\238\228 \226 shell."};b,c,d=t[b]or b,c and(t[c]or c),d and(t[d]or d)end end end;term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end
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
