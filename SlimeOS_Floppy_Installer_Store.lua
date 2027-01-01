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
-- soft F# major chord with a long fade, in the spirit of classic computer start-up sounds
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
{".slimeos/lib/apps/settings.lua", 8921, 1408218779, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20828, 77450897, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[rVr5b9tGFv5df8WAqRdkLVM+0m5rxA2a+Ei3bRLE7rYL1zEoamRxTZFacmhZLdy/fb/35uBQh+0FtkAjcvhm3jHv+OaN8zJNcjHKkry8qfvirC/qtJKy6Iv5FM+qrKQ4EnEc93KmfPvh/ekPZxgK4jrPprKsB/yb5mUzitUwDwzhxcnPHztkTHGtpjNL8enk/OTTP0+OQfWnuAwMXZw3SXCFMVU1sk/jKqlUM1s31qXttYtcD8tSra60qJWcinGZj2TV/eJU6Aw3VS6yAszy3JsgHnpGgzq5kyOMspniSiaji2SYy1AbKRJlJf58MLTnrGYlZyVNoIkxv4AmCPpGKDIYXjKIWRP9A7ZA5jJVzGYPZFlVK37sgWuimtpMqco5PX7TF3KUEUWR5cLynslilBU3YmdHqImEEP9pJJbJCjHOs5uJsvqMmyJVWVlYihAG6ItRWcioJ7KxKEolJkrNaJVCnMetBO8uLj6KrIYj1WSBUYAlVFMVApx7gux4xP/GsaBFD8dZMQqD1xAcSpFRI5EUIxH8LWCDvA4iIg3UUUC/8AqYKp2EQaPSALJYhcikbnEtKZ7556HHosZWlQ7hMCuSauH2M+qRmL2zmF3gHWl45IwRyjtZqL6emGBuawsrBkSmxf86siMxvbKRjBnGSV5LbQxtaiOqpadXXy3sHnNh3uIIFiZlrusmTWVdB7x2T9i1EpVgTsIe+H2eh5H2KhAkpFItQ8jMLEOixYuEOG5+Wo5IliFvwTC+keqTrGdlUcu3+MJzIcpQKzS0K2ptOl5wmmS0925hJe/JFVVZqwp6hYlZSjM8Ei93X+pFDWHwHkYdl00xisUPNcJAzJphnqWvA8OsM/eAtHSv+992lzrL1LtmKBDYGTZvnmCxBPuu7FIm5cUJQluFwTllgLecAfq8BhmJCM0GkqNoL1kKFVmQCOEsUZPIUfPr4U3dDMPg8vPWfGtnK77+a3BFgW7dKo0stbZOPC6raQJRtra2dvd/A2l6OFwoWJpNHUVr2VdyXMl6Qpt0HnPe6NOWmKRBzzZlUDJBsO2xX53r5EOOFaxG80csWYtPRKFKmLgosFo3pH3yn8qEnTiOA+veOtbYaevDwSCZZfFNpiYNvKecDoh3PeDQNoJQsA/ASMHd68CIaHLiX62QnUQS6BXMBljyyG6bl8GczY33GyHzjA1Du92oLK/jBi5fwS+yP+Q/zj+8d+SQRi1mMqQJEcujKMutsdybZIQoqucQe1yVU6G9sGs6eHglrvvijhJwNkuwP2blUYmvdh8vX5gHsS32rjjVFcmUAvUupgeku6ziN5KNtxIDcJsa4vM4P4DXbt8Y7g55Zl7k2K5rGkCKNBKxOnFdIhKcFzmjmZzHZkhiYgoLDPnBT3H6k16vHSNJD/MSBkHGeIVp/oDmH3WziFMbGu3qqnAynamFrdukUeiIyA90vQx0xK4Pk7SpKrgWsdRfaAqYWVu3IXPFzsefiTeleXph5WiAX5bTO5MT33W85xU+c0boC+NRhoKqTB2XSPvmczAfBm15GT9eQspbKiB4ysNxzEzc+uM27Zu1QMyLgd8ImhqBok6OK2/Xym99JiQt+0JLmowVYq2bB44NocsFNgitzdZEohFvxUa2wnUYvE0KIib0REXm0RzuE8fiOKtvwTzPXwdR65/O/1mb8DEHQlFccR7PqYwa/AH+aQu5v3/ezpk4ZrPQM8+3cPjSj5ArWo0HqJZQ+o440mMOA2xmVh9nVUgUzmSPWuViApTG/PHb1MCVw4XQwJgtYw3jSetswKjbQImOS+h05PY2Wt63c8bJKCWAh7eHgtO21psd4CyuF0V6LOtbVc5OASFqbbjVcYc62mmnQJKyWpnlDbtJOtfwM6bDePIeabf2rOdsh1KEujkNAxTBPEklIVX73MpvN2V/V8NVomIjGYRlLdamBiDwT01xKMZSpRMG4/NJmUsL/8M5iqTAqvq9jrBeyWGUVXIwKsfQR6QJwhjq0XQkJRqrjbv+/P1v16c//HRy3ufHN/+6OKFzxzeoAF/v7oovxd7u/ssV384TPE0shOlGdEGRdhZXTfGxKm+qZGrJ2kRCJ731QcNaYt6/kVnZVVwEUdG3h56+mCaohEcGC/Rd5e/7EeKL9UlykjHzu7nmGZijRRz4PlA47taDdyffH7+uJEK6zu7k0V6wETWY8v6/4AY9pYMcEL3ep5iE+D8gC3PcAyjM7qm4mEMlAyiupLp6mnGNoVrN2JNQ7AE67elzdz1c6UitUQt09ZDIMC+HmuVdzFjYRMoLLRsnMSOmTfTOMzRScbPMFEJBnFhsrg0Du5sWDUbmWDmI44F/snQctIaXL/inhVWaJf7Vxc2xZ4CE/6xB9O+2CD1opUUyScmlmdakLhRwNArNuWLToWklpsSzjint2chtC7gm1DOAhEbZ79rcQKNale+8LKHRAUkZnGr3UGWJA9NNLD42ilPVTGcA9gNVC9QAi8miJYC7oofOtyiip3CZ8xmyaBgEDAiNTV/ufvu1LwOdBGVRNjcTLhqipjnLfEw1hRV3Vy1ewDqU/3U5IqKCtrwnfHenIGGfKK56rWvxFxbGpMYxVYQpugZaI52xoiVpNmEhUy+8I4veE41DlrJWlcxN1kJxrsyJiBPYUuqihNU5ANGa7LaRl7qG5WjRiRoNtFb04cmIAMzlKf5WbARSS+ovWdwge/3R/7QRY8Ft/x8Yy6PrnDYOcbqmHtIWNQa/CJ6Hlz4U+ULQBOv9NddfiLoKl1DcuR3B+ZkCJsPuVYVUhyLJ58miFgkZj87jvTVIoyksD4028M772yqyBm60oGtNtd1s6mZmLOpO2bpIPGbXltQ9WpN+DuMvo8Hl58HVNhnWdJ/a3sTaI5luK7Q7bjo35zF1ME3zZKsmUyCz69fPHCavESc6RrZ0ZPgkgy86r1sUTWaoZ9b2+mvkKMTXKXJJzZrrrfhqe9A+PtdZLlD+DhkZariRoS+8WPWTZZxjsESfjaZ7yRymfjO53zaP2U4P0VP25WPlc8+7zw0sdxQ25ljjEx7ccJ7LqMMRtInQEWgbuVYWg2c+ci2fqt/8cnHx4T0303swSXAmFSwP0k4oGKld8iBkRQ1xLCQe+jwR4UVt86boTDTG8hOPO+PbRVizxzPLKrtfZuDWzNZJudTo8mXEhndjfKnxbFCicWrTS6MF8P86Vtzu9hicfvX08m5bHlvYsO5o8LDiktPyToY4as70MaO92YD9JvE0uafspp+zIvQHbb8n8rubKOe8mM1kbvyVa3saA9keqEdjPdob+u7IkW6TRnSlsnmBHUsCULGx9zNCPcehDk6WulCc9wVhzPRwno0U7EqNXpzkcA+ju7jmKsdXfwJuB/jIBiTMmQLqou+zxygXC+4jeQhqGZd5WdXxEOfUW/fGdzxnVbJwItDhAEjIIPuhh+xNfBlUbxpNBJ6GlwdXodc7TYaMmgNdo4aXwNLciyMgmx5SjgrvWTqm7NMiFDi+gLp/z++oeotlmvkEW+7R+GqgkUhVFrLHinIiWNEJ4YUWa4dhHinpDTL2a3edY6ZzjdKtP1Q9dsI51tonB/Msvs8W33vM4ix61FpCz2IGZKTrp+Z1rmfMmaTTsufDHGFkU0Xpxk3n2BYhmv66aYsvC+POVzvzqN/dhjX2Zru1JjhgE2hXfY4dyNFAq+8wjYd7DqYP/zbyiFDv4NrSxUjdtmjt0c6E3Q0cgq7PNgtjUT7Z0QtmDXeXpvMET7NGWqjbWoKE3V5yCb1O1MplOvJ8I9eBp14lFZaKP/DzK27X8F6H7ShH2RuNsnSOTCVgeksw4GkaIoof3wRRezT1XMAJ3uluB7/vvTz4fe9gT9/D/v73YInAGKOskuJGrgSw0dpwebnMxQexfnqj/X7Bsu+Ir6KoY0GzVkuyLXzpacinZz295uUkK9qg1io6fNbX235CKJ31tQc439UnT0e7HyitgTGRmFt9nxFlXEBst99rpsJj5lPEcdrUof+nCtGm/jIFmv4zjnjuDNEpKfv27zxiKi3UWAEHDKBr8Ct6KOU8BLwSt9RlhN96PGGzTPG5uYN9TbplBuO8LKswtAJg/XkEp9yP9NbRtTvFC35MJZzQdFT8X/F8gFYlHt/pv2UA8Mj+IBTc/o0HisQxiipd8+NHD7zFHfGtf2XPFRc1gVyyUaos7P2VfiOcsrdqPKZYUGbYa6PyyRqpp90TetBFib3sXrw60sWJL9W5eC7BNUKIw8v9q3DlIG3bSagCVqL9VqInMCA/sDNbNNhZC2IesEwL5JeDLtDx2nDdlLwg/GGZt4nY66xtyqn6FKIBfQfyrWprm2d6T8/TqszzlU1FHoo0DOInR/52klQrxOnE7rtX71dshTyJXvwSQvYuMfnizRftYwLYucLMNfeeZsdAYEnfH+ViZclbuVizot2HW8megR/cZFAO0/y8c3W77z7tELmL22lr5bP5amd/4wJoUa9xZbud/h9MtLu7tERj/oaId3JHN3bXcKJ7Jo9wI52nvj32Pkd13QXRlGuuWZd10Xv1oDPy6jX14ycnzu7/BQ==]==]},
{".slimeos/lib/menudata.lua", 1970, 1146529706, [==[hVVNbxshEP0raM9WpDRqqx72kNppFVVJrTqJqhwqYRjL1BgQsN5so/z3zsIusM1W8cHiDe/x8WaGlZpRSWj9/Cx4XTkpjlAtJN2CrCtCSLV4qt8t2vpiITwcHdIo83VFt7rx1cLDE4LLHpC7vXBkqY+m8WCrl8WzA1N72wAOg8btwUrNDqNsM+JE8IIdBLhEGPFIYKV8OdHiJViawXEjqdc2TR8bJ9L8TQ/IWtIOMoNp5a2WaY0IyZoqkInE4SRYPuAqwrOzs3yHzjWGUw/pEp1D48h9CJZMpT0YykfeLULcjeeVmKVmq3X2KwVmzLXgPLUpJT8inJxs33iuW5Xtx6StMBBIL0jrC2AnZJH/L4hCCbzHEvgwLQFtIK31PYwVAHfDxLgrcJEOdRXGA8sVtipo476DFdCGnRMX5/utJ3wtOWavVAyR/2gcPeWchPEBurr6tUmK/qhFyfDGSMGKTK5yIEpXSYrcpKNS0FQhN/QA5DJGZrhC7fRI/QqeXAccV7+eNxTba0tzF6wxiZ8DHsjeUrefqxBsHgdF87jsbytUNaFRKSdMvIKcZRsrVMrvOoKBFqdmDgK/geWaiCBe+SrnIoRTVcYqGquyr6NQlefnr8uyUTxZeh/Gce3HojJO8w8Uy0/askmH+pmETJuueC8QpMeiH0f6cp5uqMuVtI4gCh6yQIpcGtgfaEGRiE0IxExE5eX8K6vbsFBqc92SJQa2mlqeLT0JaLOlD4iipR9fWxqp/T9WLL6T49LbjlwHOJx/JxQvXtRSpugRCtltgG/LyocUZasA35Y58aeUbQJ8W3bAqUL2LcB/ZKN9zgATVGYHNzEQP5gXaOKnqYlMAlWNyW2FEL8K+aE8Gt/F5h1bo4+Qu9jP+LPgG6sI/Qs=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 44017, 3897170036, [==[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]==]},
{".slimeos/lib/vfs.lua", 9272, 2363905064, [==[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]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4863, 3159037357, [==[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]==]},
{"SlimeOS.lua", 80318, 29134903, [==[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]==]},
{".slimeos/lib/startmenu.lua", 776, 2828597659, [==[jVE9b4MwEN35FadMoBhUkk6VMnfq1LWLgQOsGB8ypoR/37NDCWkyVEII7u593DtNpdTg8OIE1EprOEGWZVGawqdWHUKHZowsutEaqEdTOkUmvgiYBUwCWgHKYTfwF32jFYBGFhqrJAJm+GAsaKLzGzQW58AFk3ItSNCqaR046gGrBkGaiouVtGcoyDnqQjkKlu7kStJkh6zQsjyvf1PLLljTr7FMD84q02QW+3j3lR/zHRMkKyCov1s5P1DUZEEJvxQoA6qXyg5x2DGBiiLgfXxgliZOat4rrqg6hJAN2INr0XBpcbLPhZ/86+b1xbtJD//xA6gH9IxXXTIsu4QcbCW3XkuOmzzhwwz3OJ3UrV003PUzvr3GOCLwxlvRG6J+gggjHhIvQtuDbKjWjYLB3zOGMPjhXOpGsKVkE9Zh6Ycwfe1tGIs491Edky0ATRVdX+vB922aP8R8vD96sC6eGPRUPw==]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 14125, 3126882886, [==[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]==]},
{".slimeos/lib/finderutil.lua", 5622, 3984346493, [==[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]==]},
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

  -- Give the disk a recognizable volume name when supported.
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
