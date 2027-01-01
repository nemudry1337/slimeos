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
-- SlimeOS System Release 3.0 build 178
return {
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8921, 1408218779, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20828, 77450897, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 1970, 1146529706, [==[hVVNbxshEP0raM9WpDRqqx72kNppFVVJrTqJqhwqYRjL1BgQsN5so/z3zsIusM1W8cHiDe/x8WaGlZpRSWj9/Cx4XTkpjlAtJN2CrCtCSLV4qt8t2vpiITwcHdIo83VFt7rx1cLDE4LLHpC7vXBkqY+m8WCrl8WzA1N72wAOg8btwUrNDqNsM+JE8IIdBLhEGPFIYKV8OdHiJViawXEjqdc2TR8bJ9L8TQ/IWtIOMoNp5a2WaY0IyZoqkInE4SRYPuAqwrOzs3yHzjWGUw/pEp1D48h9CJZMpT0YykfeLULcjeeVmKVmq3X2KwVmzLXgPLUpJT8inJxs33iuW5Xtx6StMBBIL0jrC2AnZJH/L4hCCbzHEvgwLQFtIK31PYwVAHfDxLgrcJEOdRXGA8sVtipo476DFdCGnRMX5/utJ3wtOWavVAyR/2gcPeWchPEBurr6tUmK/qhFyfDGSMGKTK5yIEpXSYrcpKNS0FQhN/QA5DJGZrhC7fRI/QqeXAccV7+eNxTba0tzF6wxiZ8DHsjeUrefqxBsHgdF87jsbytUNaFRKSdMvIKcZRsrVMrvOoKBFqdmDgK/geWaiCBe+SrnIoRTVcYqGquyr6NQlefnr8uyUTxZeh/Gce3HojJO8w8Uy0/askmH+pmETJuueC8QpMeiH0f6cp5uqMuVtI4gCh6yQIpcGtgfaEGRiE0IxExE5eX8K6vbsFBqc92SJQa2mlqeLT0JaLOlD4iipR9fWxqp/T9WLL6T49LbjlwHOJx/JxQvXtRSpugRCtltgG/LyocUZasA35Y58aeUbQJ8W3bAqUL2LcB/ZKN9zgATVGYHNzEQP5gXaOKnqYlMAlWNyW2FEL8K+aE8Gt/F5h1bo4+Qu9jP+LPgG6sI/Qs=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 44073, 1043605273, [==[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]==]},
{".slimeos/lib/vfs.lua", 9272, 2363905064, [==[zRlrU9u49nt/ha+6mbGLcJtCSwuje4dHadlSyBQY6LKUUWwnMTh28IPwGPa37zmSbEuOk97e7of7IWBLR+f9lKPE45HFaZ961KcBc103EksD9uj32WOYB+OMPT7RaRj7yRQfn54GRezlYRJbAwDmvu34bhBnRRrshKndN948R6IbMt9NA+4f834U2NwJB9bQykcB4vD7riQzlP+tJH18Essl0WH5JLaC2Lfgt6GxkfHbwHbSIC/S2PLdaQqIFCmKmBwB7/aLMMrDeHMyAUHOyVEUjgOrx8M4JxeMZPg6EW/0nBwkOe751m4YBbgdw8KE+7i3HYWTfsLTetMrV3D7yEs5vCXX1XZWruD23pgPA8Fiinuh9gq7J1/3rb04y3kUyf0ijcLqnSqut6Ok8CumPfGGe0U6EKv4X7dTLfmeb4+UUUI2yNxhkB/wcQCL0xFwa4XrWdG3u/SdwxjZTib3VjKwiJ8AtNx6L5QpMVwxQ6nn4QUYFhRlXYGlxANQCO7CLM+AACzBa5ihY4wcYX1lsjiMrBrrNfKVTILYHlGSEkfhvLbmH4nYtfCv/TAGR7h2QSMZPMDJCMRYXlZMrhPXvTLQXAkkDZya4ngU8uyYp6Am4FlxMvr/kE7BQvxCRETrY557I5t87yx3lgXb67a75PxGhL2eaTIJZ9tECGAhF7I5LbxN5/A24FEWaNwl12wC/yP7WmKmoG9JH7St0OsWQYyJQgnk/CAKcvQ/zRCw3WTaByAvP76fACgd01hgAtsepzwbEVD+iDFP55Mcfz36RCg52t/7QhAbHBgbALuH+zsAsHuw87kEaBpcB9/c3ztq4JsJLAO+19tH+N7BMdG0xeL1KJkGqdBFIkJq+S0Gm+sPJtMx0VEcHR58BBQ7u71TEoDW6xOr4kRUcBN++2sP4PdPNs9a4fO7HFWl1lbE2tgXS/A4DSIvGQf/MlAefzg7BpQfdvakFGp553D7RFeGZqlhGvq9JLMn9Ma5YeCVI3fM7yCl3GDYrJRu+3rJnix3nc7Ni/d0ZUmADaIkSW2x/PLGefGmGYwjnn0Jcg56Ll2xKh7n4EnAfB8jhBA6ci7+Yi3hDFaVGNCFaOqMWPOctFJGc9bic3KzYBrdUZnyCulbEuSWTlmtiRQF79IVp2CPgxzQsYx6ENB5krKc3rFbes+mTwZSVlhoQKtw1YGNwq2OCKkK6aosA8sJ18ScFEZlCBUzNTLIkZcRvaP3c+VG0WodafmMGqXCKdw7dgcs3LP7jbL8NuiNk9tA4Hmgm85Dg96Ds9lY2cRweGBs08g1VZxVqnm4aLQN55sXzNg3XionKLGoTsLAU66VmGqYxisz8/IWe3Bd8pIMQPXbdGiFsRVCA5Fm9mPNBNVxPDlQSeXhHeil8OAHPCZPDXEXGP2gavDzLYjQLamQnfMPF2xTkHNdCfB8a6nrVN0QoNqlH2tkO4hseP7xgg3Pdy/wV3KvciscmEDU0aI+U3OtOFFOprs2BoaeJBGH8wxgc6xDds7YA7p7bsjgKGVrpUfQBoEk4PMHkKUURgrU7lZA8lTo8ijnUDY+GamgtNQn4ICQi9kIMI7SPfo7/Uz36Ren7TR7vGN7EJm/Qyx/piO2T2/DYMq+POmcSZ0csMeqA0QtP6kmuqR9aPdKPnvrQ5SXnHfsjtNxO53OEhTsF53/dM473zu/XUBShbUu0bBf9nuMfAezH0J3LTxArQdf6WVwhL8e/DnBXw8dPZD2gv1GkAUqzC991fphcAOYAyh00EufEle0lklGcLNiAJ4lC0CreeLoPgPXsXaTyIdW1UFu6mMn8phhkgNIL700wSQb+I32Cso5UWUdjuk5IU8L2X7MJjFAoJ9Lk3H5CA10mhcTUTHVkmikD48ut5Ik19fNDlwHll23viKnB+u1+2rO8kt9yJAgfSFe1a4Bky+Joy2BuZ1WeUE6sJW0rZQUXyVSsEv1dKITQOMZ2MEqrej1Rrhu8QxbiV6rB3Gr26q9NZy1jQIRbZrgR+UHDwIf1tq9Q1DcA6/6FYp/AUVskZsi4JrAWNqi446hYKmOWeOjiMObIhC175SeOY3gzvk1NMyTKhFVM8EE9G6bTJ2iqIIZDQxEF4SJowX9N10cpKrEl9S+GSb8ptWkP+glO6NEpQj+ip1VnobjgN1xz7933AsxGABK/kqqUxybD1nj513W3ZCjovCcqp7x1yzL0zAeulBZABGoM7M8GCA7WScj9A/Ku//uoujEgpTAuyLJ0kulTb5iystfmwLzFUNiviJEBmZ4d6lrzVwJoKmPgmhwmO4EmQdbPM5tvgr6l+R6DWfhq4Kdkpk3je1TuQsc9TC9tEZnydkbxnro4PxN6eE94eG9Ng/HJgnd+zjBTCwY5KtzeDudyxQckUnPnEn5qjMTKpR8CbMMrGRhmS/nmFMVlKdtQanjkBwfJyKMkIDmGG+1mgI7yNdbxk6tprZQIEXXLABwqAxJM/bbBakOWpksPLpE8x2gBdM2j5EoimZxayDqFzRFObRAeQZItPGNr7FGPtAaY+Cz9KB3lL9XYzEAIGYQm/K10qv5u9k0RvNERpDN5SWLksNQhJk7QJV19hAIK5pyrqYGhOyrqs5ccmSYZs1q8dDa3pTz+Q7aZtD/0ilrW8KBsfRQTetnzNRyuy28Kjf/M+qf0ZRC3qfcY+Yt41qtZPqYpOEQSwyDU9IK/mbOElDBJMH0WuQecWAnuz5jnItqwLl7J1a+aSv3TxSNUvHc19tw7lMeNEVcoyrw/PJytZZA7LX6PXazlrAwOL1M3mD7DRFP1hS6/zTIYO4M/HXM3LWWPKfZMvwApWuhFwO6MbRDmcVzUQmE7mZQw9pGSRiQQ71pkg908lUa1lx3UuRb3Lu2+aC03JDxQWUopVbNNYdtrnmQWGjQMAYEOLNYeNjngEDLCiPzfntY2ay6KuQjt/QLqy0FJWlaTKDaCZ21kQj19FojM67beVhKesU0GDH81mJeSTEBxggfHhq57ErvRloDakAB6GcCaiY3DR3dQwU+IxtdUVBgw6rBeJLfy3zkzJjQk6KZnyBmXESM67E2rgOCCM4DLM69TTa1bOfBJZCjXwB42jzG4foU5d74yfsABB/N3gLk4t7JEcMLapFgWhiZVwNlvdQvooUGhniHhNdBwJTe4ZeVl5cXsNosuyCUxtCEybEdS9CCAjC/FYE1swFvrwRlLQaCIJ0lbhpEGDxT1w/i1qFxByHR89U5RdroSxoFG+yniIhLjEYBW6sKmH51AblU3WvPF0BkQNjWJKiv1gCBhNZ5WXOcxpcsvSQ/06zhF5Mo9OAOo2wKfqHyKnYrlHNTTll1z7TPQq47py5r/gFppSrLEXutZgeNrTX099kzaBgsD5EDx3gku/z2dIRTRnt9n8k4a87CDLW4F0qDGARVSqd87OgN2gKfPh6VxdCT2u4HlsTlk3md8E83Tnr3K1QwFlPIWMWjeHDrJ/W4PoBEZEMKo13ZbOirf/5ZLbeQ3otvwbch/4AcP/SaGftK7cEydEnWvOsOw0vaajOQBq/CyntvSUjyg6L1613ggjQJN4zVt+Hj4A4SUwwNO6tRxjJRHrj1deFjMmEkB2BC8S/jMUWN4v8s9UQfSchTg9CwSahUc8I03CLRJ7KdTOC7HlOEDHVXvCUubgqnSVxkQfK66Pso9FgcRq+KFfv0f+ZDC5X68/oIRjG4fAZYKg1mDfCLuu7lyey3WKChNNea8CrsopMokZWMeUVO1IxV+nCNjrWP4IKKblPtO4xMJRUKa8EoKW9ElPIdnSfIb6S89mufbCsCBk+tqR6x/XDMbUuwNY1/PtHKj5W6EXR5tcxYG2POXcFi42uTfvPWYEHSWCT5T07wJv9tTvujgb4FsJmnDH4XOuaaNTvDncTXcTKNreqYlUyIDkYP/gY=]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/proc.lua", 20461, 2325305743, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4863, 3159037357, [==[lVjdb9s2EH/XX0FoL3anaJYdN+lWFdgHBvRhRYAE2ENgBLJEx1okURWpulmQ/u27D1KiZW/AAgQRj3fH+/jd8ZiLC/GxMbLbZbkUWvVNoUWdFVLsOlWLRhkptpXKn+hTB/CZVeImEoc6EkWZVeoxEl92WqQijuMguLgQqpHE/KN4KRttur6WjYlEW5p8LxZxvLwECVUBORKmzJ+0MEocstKIrdypTorSvNpzbkHtSyDyCtgE/MDqJdxnJoyS6yherl9fo0CA+l5Mdi+j+PI1egm/Pleq3YNFQFuiRJSQzF59kd0g43O9G/RqWcncOJ5tiXqvQO8aFdNyucRltCR21crGN6Nrw+htFK+InZfJCvjBgpFwTQrYprxSWk4UEMOxgtXa14An+PJZVfnyy8Wx/HpqwGKqcDUqBAQ05myQ1kOQik61o9fbTMsCEh5G1y5QnI/FqFXnnQIj/XRhHBPWZ55bOUkm4CVOOMYSkTrs6ibr5BEUthnjxJMeN7NKdqM7W1lVbNg15ZOWa7vK92UtOd0uvZ97qU2pGpa2DACW9doXgHS8jVbsSZfp/dRW2Gf4DIG6RIlkiJRFCDlbt+Z5qgATShqc82s0MfEpC4upkTRmfTx3yee6qD30rT1oV/VGcgJRwi4ZORyKXLXPY5TbqmwemWGFAt56aQXaTBt5IrCcCLwbMdLJJqvlOeRduYryiMvEghhFoeVwmkm0BAg/eKxg1FuUntITCsfy7NYVb1FK/uKOcF45cf5P7etReQcAy9B0H2Ek6iHsigEWHTNYyOl9bwp1aI4Q7oyyy+WgYID8VXSJ4q7pPmYtKqAWmcaLZWRLNo2TiOoTiFcRN2X4vH4NrKBuChR0erClQ2YjUUH6aSPCTbu765uc6gmvilkzD4RV0srsCYo8FTdxJb/Iajb/sBAZqL6J7d4MmMvdwGn2sgmEaEG6mlli3FbZ8yfQHInmPtlEYvVmUPfDTVxnX98096sN7i43c2wsRYC/eH+hqObrTvSNKSu60fbZcE9FdCSUAWw20BZgX2RwldWymzrX9c1My8+RKCMSlQUcdtiXFdy18vN9uRGFAttZii/D1O7cX25gB/xkMkYAbLJanNMuyPdKx4SeO7RiRiJvFvFiPd9g5NmEVxTopOk7FEV3BUefD5zjcc5MkCq/h3zvskpLLz6DZ5BsCvIMK3XMnvwMkrf3SNxQltBmpKpuTGiaLjiEbAybwgoadQAF4E2OQ4fNNAKIVdowHC480nsxA8jaBRwTJ/Mz2kf+FBUEY2qS+ZB6mnQgnAKgr8FL8F8RwEStcIpxEwpSclW3PV5HeAhgYLc7Dc4ndXDxQUUPUQP9SZRtVnZ6djua/PI6ZyBgwCDxbL+upGxnuOZU+ilrLGgt0yJeWS84jEWXPT6iI6nN4JFpkIXGzMasgcuYcAmVQvHGdZqGhOjQQc0WNfA5zEmoHYvRA1t8tIOBLqufKNAHKsIDkKF4ul5aXySYNp5Xq17LB+orw6knjgjyoGz+wKlvJELyMCnUapIFJAfmS8oKkQ0MKdusE5nLHeY5wkKEkRQruzRaHMAKQB/PwOyWhNinaTJUG5FWm/cp5L2OH6W5Lf+Ws/lFYvE8FEWIQ2noMoZuenvs4X+EAJ3mCPj+Y9zO8/ftEC/YGkRcy/ACNrESp7fBytNQnzuL74JwqsmS51OhHKbKE2a8RE5Zn+Sz7wZiKE2BqGMe+yZKiIhanBpPACca3eKLBorLoxcw0hs51YTc59NBg8uJ+Uw9sb8o9dMJL48j55kfaJw4EWHqmUsJLhkCJ+BWNhIfMHgxMcQBYK7EtdB9nktZ6OlttFfqaaa2qD+CZ5PZqwJuQL9/q64ECGT4hmC+e2bjvoB5mzmW+bc0dJrD04Z7LI6YsrwzeCfOh34CQ09f4XRgsm0lY8jZ03ACcc4ZDcwHXeRbSuCcBI2csDi2VrDCviGVLA69PrKa4sYLMMUFH7Rh3snMyD+pE4SwxkcdpIIY3Gs3hIt/V3Y17rtXgeOBlzBQaxidPhpZ36nfyg7ZuM6mLHfqDt8IyECPhWMOGv8HBlodM8Dt8wsiFz7tBH+8X/QwWefgDpoSkt3tRAXP2W6fV8ccWppfq7Ldqqwr7uRXc14PVcTAFzoKMFkI0tuUw4oXSB17hOB46UMFWvIAzRygj0D5Dti5VevA12uZASsex3uWmlQYSdmKx1/Pxp/p/ewsglXgffumnRz1YXH2mAy7IiPTqZnNvVO3HbTcO/U7vbXpZJ8STNanwcHLF2YK7PWjLVQnSJ5YRC96Z46vl5W5ZoNXpKoKoYEBJtUtTBii1DSb4RY/pLkVgaDZw44/jdNVC2UBAdvBhQzNae6cRU042eNHwH98l+h/RPNhbuR/GfHs/69vgamPZJ1ruHSiVTv2U9shQCb4Bw==]==]},
{"SlimeOS.lua", 80460, 3263869405, [==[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]==]},
{".slimeos/lib/startmenu.lua", 776, 2828597659, [==[jVE9b4MwEN35FadMoBhUkk6VMnfq1LWLgQOsGB8ypoR/37NDCWkyVEII7u593DtNpdTg8OIE1EprOEGWZVGawqdWHUKHZowsutEaqEdTOkUmvgiYBUwCWgHKYTfwF32jFYBGFhqrJAJm+GAsaKLzGzQW58AFk3ItSNCqaR046gGrBkGaiouVtGcoyDnqQjkKlu7kStJkh6zQsjyvf1PLLljTr7FMD84q02QW+3j3lR/zHRMkKyCov1s5P1DUZEEJvxQoA6qXyg5x2DGBiiLgfXxgliZOat4rrqg6hJAN2INr0XBpcbLPhZ/86+b1xbtJD//xA6gH9IxXXTIsu4QcbCW3XkuOmzzhwwz3OJ3UrV003PUzvr3GOCLwxlvRG6J+gggjHhIvQtuDbKjWjYLB3zOGMPjhXOpGsKVkE9Zh6Ycwfe1tGIs491Edky0ATRVdX+vB922aP8R8vD96sC6eGPRUPw==]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 14129, 4244599381, [==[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]==]},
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
