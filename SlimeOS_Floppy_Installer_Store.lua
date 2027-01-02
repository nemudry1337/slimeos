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
local BG = colors.cyan
local oldBG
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
local icons = {
{"kkkkkkkk","kwwwwwwk","kbbbbbbk","kbbbbbbk","kbbbbbbk","kwwwwwwk","kwwwkkwk","kkkkkkkk","........"},
{"kkkkkkkk","kbbbbyyk","kbbbbyyk","kbbbbbbk","kbbggbbk","kbggggbk","kggggggk","kkkkkkkk","........"},
{"kkkkkkkk","kbbbbbbk","kkkkkkkk","kwwwwwwk","kwkkkwwk","kwwwwwwk","kwkkkkwk","kkkkkkkk","........"},
{"kkkkkkk.","kbggggbk","kbggkgbk","kbbbbbbk","kbwwwwbk","kbwkkwbk","kbwwwwbk","kkkkkkkk","........"},
{"kkkkkkkk","kllkwwwk","klkkwkwk","kllkwwwk","klkkkwwk","klwwwwlk","kllkkllk","kkkkkkkk","........"},
{".k.kk.k.","kkkkkkkk",".kggggk.","kkgyygkk",".kgyygk.","kkggggkk",".kkkkkk.",".k.kk.k.","........"},
{"...rr...","..rrrr..",".rrwwrr.","rrwrrwrr",".rwwwwr.","..wrrw..",".kkkkkk.","kkkkkkkk","........"},
{"..kkkk..",".kbggbk.","kbggbbbk","kgggbggk","kbgbbggk","kbbbbgbk",".kbbbbk.","..kkkk..","........"},
}
local pal = {k=colors.black,w=colors.white,b=colors.blue,l=colors.lightBlue,g=colors.lime,y=colors.yellow,r=colors.red}
local function drawIcon(i,ox,oy)
local box=pixelbox.new(term.current(),BG)
box:resize(4,3)
box.x_offset,box.y_offset=ox-1,oy-1
for y,row in ipairs(icons[i]) do for x=1,8 do
box:set_pixel(x,y,pal[row:sub(x,x)] or BG)
end end
box:render()
end
local function fillRect(x, y, w, h, bg)
term.setBackgroundColor(bg)
local line = string.rep(" ", w)
for row = 0, h - 1 do
term.setCursorPos(x, y + row)
term.write(line)
end
end
local function center(y, text, x, w, fg, bg)
text = text:sub(1, w)
term.setCursorPos(x + c((w - #text) / 2), y)
term.setTextColor(fg)
term.setBackgroundColor(bg)
term.write(text)
end
local drawnBg = false
local termW, termH = 51, 19
local cardX, cardY, cardW, cardH = 1, 1, 36, 12
local perRow, iconRows, iconY, shownIcons = 8, 1, 16, 0
local function bootRu()local p="/.slimeos/prefs.tbl"if not fs.exists(p)or fs.isDir(p)then return false end;local f=fs.open(p,"r")if not f then return false end;local s=f.readAll()or""f.close()return s:match('language%s*=%s*"ru"')~=nil end
local function bootTr(s)if not bootRu()then return s end;local t={["Welcome to SlimeOS"]="\196\238\225\240\238 \239\238\230\224\235\238\226\224\242\252 \226 SlimeOS",["Starting Up..."]="\199\224\239\243\241\234...",["Loading System..."]="\199\224\227\240\243\231\234\224 \241\232\241\242\229\236\251...",["Loading Finder..."]="\199\224\227\240\243\231\234\224 Finder..."};return t[s]or(s:gsub("^Loading (.*)%.%.%.$","\199\224\227\240\243\231\234\224: %1..."))end
function bootUI.draw(progress, status, extCount)
status = bootTr(status)
if not drawnBg then
termW, termH = term.getSize()
if term.setCursorBlink then term.setCursorBlink(false) end
if term.setPaletteColour then
oldBG = { term.getPaletteColour(BG) }
term.setPaletteColour(BG, 0x6668B4)
end
perRow = termW >= 39 and 8 or 4
iconRows = math.ceil(#icons / perRow)
iconY = termH - iconRows * 3 + 1
cardW = math.min(termW - 2, 36)
cardH = math.max(5, math.min(12, iconY - 1))
cardX = c((termW - cardW) / 2) + 1
cardY = c((iconY - 1 - cardH) / 2) + 1
drawnBg = true
fillRect(1, 1, termW, termH, BG)
fillRect(cardX + 1, cardY + 1, cardW, cardH, colors.gray)
fillRect(cardX, cardY, cardW, cardH, colors.white)
if cardH >= 12 then
drawLogo(cardX + c((cardW - 16) / 2), cardY + 1)
end
if cardH >= 7 then
center(cardY + cardH - 5, "SlimeOS 3.0", cardX, cardW, colors.black, colors.white)
end
center(cardY + cardH - 4, bootTr("Welcome to SlimeOS"), cardX, cardW, colors.gray, colors.white)
end
local barW = cardW - 8
local barX = cardX + 4
local barY = cardY + cardH - 3
local filled = c(barW * math.max(0, math.min(1, progress or 0)) + 0.5)
term.setCursorPos(barX - 1, barY)
term.blit("\149", "f", "0")
term.blit(string.rep("\143", filled), string.rep("b", filled), string.rep("3", filled))
term.blit(string.rep("\143", barW - filled), string.rep("8", barW - filled), string.rep("8", barW - filled))
term.blit("\149", "0", "f")
local st = tostring(status or "Starting Up..."):sub(1, cardW - 2)
fillRect(cardX, barY + 1, cardW, 1, colors.white)
center(barY + 1, st, cardX, cardW, colors.gray, colors.white)
local want = math.min(#icons, extCount or 0)
for i = shownIcons + 1, want do
local row = c((i - 1) / perRow)
local col = (i - 1) % perRow
local step = math.min(5, c(termW / perRow))
local x0 = c((termW - (perRow * step - (step - 4))) / 2) + 1
drawIcon(i, x0 + col * step, iconY + row * 3)
end
if want > shownIcons then shownIcons = want end
end
function bootUI.finish()
if oldBG then term.setPaletteColour(BG, (table.unpack or unpack)(oldBG)) oldBG = nil end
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
bootUI.finish()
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
-- SlimeOS System 3.0 build 10
return {
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8921, 1408218779, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 21180, 3793821019, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10121, 1189111363, [==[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]==]},
{".slimeos/lib/menudata.lua", 2036, 3766927851, [==[hVVNb9QwEP0rVs5RpVIB4pBD2S2oQltWbFshDkhOMmXNOnHkj01Dtf+diSexEzaoPVR+k/dmxvPhlargkvHs5UWUWWKkqCBJJc9BZgljLEmfszdpm12lwkJlkMYLmyU8V84mqYVnBNc9YPd7YdhKVY2zoJNT+mKgyax2gEfibbX6pXllktS4fPSE0YvR0QrPTnKrvN5/NnvQUhWHkbIb8ekU/G6ctJh2KfjMc+WMCK43PWBbybs+uai9UxbmCdVoaXg5CnsC2yIOGVlRHEQvGjIacSAUmje5UjHnYJgE3nUGCzovhaqtVjJUgyAGr0EG7yUcRRGjrwleXFzE+J1xTckthPg+FHvwRs88zdvjZRqM5To09RvBmeO9s6Vq69gLbPsaDcFnP0JPQk4m6BMiP0RvcYjezYdINRB8ffXnGqA0w4cxKvY1JHXjzwPLTKpSQ0txh6ZB6yMHLn7vQ8/4SpY4C1PFYPmPxvBjLKk/H6DLkp+7oOhTncxu6Ropikkj1tFA0nWQIjfouBQ8NHjDD8CuybLAFfWTGqmfwbJbj8n77XJBcUFzHjdqi0386PFAtpqbfbIwIYVUJtxlRWDQtCL69zQu5YyJV5CL7EaLOvR3S2Cg0aeFROA3FHEmCNCVb2IvvDlMJU3ROJX9HPmpvLw8H0tXl6GkD/5Mvn9MJuN49sTR1eOjuHIhqe9BWKimi3XqQdj1/kz01TK94SZO0pYACR6jQIo4GrgfWIJJI3beQJ0g5fXSJcxetd5RWHPVshUacsV1GUt6FNDGkj4iopK+Py8pUfv/OLH4zI2u847dejjk/yTqEuICTWU1r2Aiu/Pwddn0HUTZ2sPXZUb8mcp2Hr4uO+CnieyLh//IxvKZBgrBZazgjgz0k3uFRfwwL2IhgdeuiWuFEB/1+FBWje1oecfV6C3snvYZ/zRYp2vG/wI=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 44697, 917363506, [==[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]==]},
{".slimeos/lib/vfs.lua", 9377, 1015314032, [==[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]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4863, 3159037357, [==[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]==]},
{"SlimeOS.lua", 84700, 153241495, [==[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]==]},
{".slimeos/lib/startmenu.lua", 776, 2828597659, [==[jVE9b4MwEN35FadMoBhUkk6VMnfq1LWLgQOsGB8ypoR/37NDCWkyVEII7u593DtNpdTg8OIE1EprOEGWZVGawqdWHUKHZowsutEaqEdTOkUmvgiYBUwCWgHKYTfwF32jFYBGFhqrJAJm+GAsaKLzGzQW58AFk3ItSNCqaR046gGrBkGaiouVtGcoyDnqQjkKlu7kStJkh6zQsjyvf1PLLljTr7FMD84q02QW+3j3lR/zHRMkKyCov1s5P1DUZEEJvxQoA6qXyg5x2DGBiiLgfXxgliZOat4rrqg6hJAN2INr0XBpcbLPhZ/86+b1xbtJD//xA6gH9IxXXTIsu4QcbCW3XkuOmzzhwwz3OJ3UrV003PUzvr3GOCLwxlvRG6J+gggjHhIvQtuDbKjWjYLB3zOGMPjhXOpGsKVkE9Zh6Ycwfe1tGIs491Edky0ATRVdX+vB922aP8R8vD96sC6eGPRUPw==]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 14125, 3126882886, [==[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]==]},
{".slimeos/lib/finderutil.lua", 5938, 1511037168, [==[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]==]},
}
]====]

local IMAGEWRITER = [====[
--builtin:imagewriter
local a={}function a.text(b,c,d)if not b.newPage()then return false,"The printer is out of paper or ink."end;b.setPageTitle(c)local e,f=b.getPageSize()local g,h=1,1;for i in(d.."\n"):gmatch("([^\r\n]*)\r?\n")do local j={}if i==""then j[1]=""end;for k=1,#i,e do j[#j+1]=i:sub(k,k+e-1)end;for l,m in ipairs(j)do if g>f then b.endPage()if not b.newPage()then return false,"Out of paper or ink after "..h.." page(s)."end;h=h+1;b.setPageTitle(c.." ("..h..")")g=1 end;b.setCursorPos(1,g)b.write(m)g=g+1 end end;b.endPage()return true end;function a.image(b,c,n,o,p)if not b.newPage()then return false,"Printer needs paper and ink"end;local e,f=b.getPageSize()local u=string.char(127)b.setPageTitle(c)local sc=math.max(1,o/e,p/f)local dw=math.max(1,math.min(e,math.floor(o/sc)))local dh=math.max(1,math.min(f,math.floor(p/sc)))local ox=math.floor((e-dw)/2)local oy=math.floor((f-dh)/2)for gy=1,dh do local y0=math.floor((gy-1)*sc)+1;local y1=math.min(p,math.max(y0,math.floor(gy*sc)))local z={}for gx=1,dw do local x0=math.floor((gx-1)*sc)+1;local x1=math.min(o,math.max(x0,math.floor(gx*sc)))local hit=false;for py=y0,y1 do local row=n[py]if row then for px=x0,x1 do local v=row[px]if v and v~=colors.white then hit=true;break end end end;if hit then break end end;z[gx]=hit and u or" "end;b.setCursorPos(ox+1,oy+gy)b.write(table.concat(z))end;if not b.endPage()then return false,"Could not finish print page 1"end;return true,"Printed 1 page(s)"end;return a
]====]

local UPDATER = [====[
local trU;do local ru=false;local p="/.slimeos/prefs.tbl"if fs.exists(p)and not fs.isDir(p)then local f=fs.open(p,"r")if f then ru=(f.readAll()or""):match('language%s*=%s*"ru"')~=nil;f.close()end end;local W={["SlimeOS System Update"]="\206\225\237\238\226\235\229\237\232\229 \241\232\241\242\229\236\251 SlimeOS",["A previous update did not finish."]="\207\240\238\248\235\238\229 \238\225\237\238\226\235\229\237\232\229 \237\229 \231\224\226\229\240\248\229\237\238.",["Put the previous System files back?"]="\194\229\240\237\243\242\252 \239\240\229\230\237\232\229 \244\224\233\235\251 \241\232\241\242\229\236\251?",["Previous files restored."]="\207\240\229\230\237\232\229 \244\224\233\235\251 \226\238\241\241\242\224\237\238\226\235\229\237\251.",["Could not restore:"]="\205\229 \243\228\224\235\238\241\252 \226\238\241\241\242\224\237\238\226\232\242\252:",["HTTP is turned off on this server or computer."]="HTTP \226\251\234\235\254\247\229\237 \237\224 \241\229\240\226\229\240\229 \232\235\232 \234\238\236\239\252\254\242\229\240\229.",["Checking for updates..."]="\207\240\238\226\229\240\234\224 \238\225\237\238\226\235\229\237\232\233...",["Your System software is up to date."]="\211 \226\224\241 \239\238\241\235\229\228\237\255\255 \226\229\240\241\232\255 \241\232\241\242\229\236\251.",["Download and install it?"]="\209\234\224\247\224\242\252 \232 \243\241\242\224\237\238\226\232\242\252?",["Not enough free space on the computer's drive."]="\204\224\235\238 \236\229\241\242\224 \237\224 \228\232\241\234\229 \234\238\236\239\252\254\242\229\240\224.",["Not enough free space on the System Disk."]="\204\224\235\238 \236\229\241\242\224 \237\224 \228\232\241\234\229 \241\232\241\242\229\236\251.",["Installing..."]="\211\241\242\224\237\238\226\234\224...",["The previous System software was put back."]="\207\240\229\230\237\255\255 \241\232\241\242\229\236\224 \226\238\231\226\240\224\249\229\237\224.",["Could not put back everything:"]="\194\229\240\237\243\242\252 \243\228\224\235\238\241\252 \237\229 \226\241\184:",["The computer will restart now."]="\202\238\236\239\252\254\242\229\240 \239\229\240\229\231\224\227\240\243\231\232\242\241\255.",["The update server sent an unreadable manifest."]="\209\229\240\226\229\240 \239\240\232\241\235\224\235 \237\229\247\232\242\224\229\236\251\233 \236\224\237\232\244\229\241\242.",["Press any key..."]="\205\224\230\236\232\242\229 \234\235\224\226\232\248\243...",["earlier version"]="\240\224\237\237\255\255 \226\229\240\241\232\255",["unknown"]="\237\229\232\231\226\229\241\242\237\238",["copy is incomplete"]="\234\238\239\232\255 \237\229\239\238\235\237\224\255",["file and its backup copy are missing"]="\237\229\242 \244\224\233\235\224 \232 \229\227\238 \234\238\239\232\232"};local P={{"^Cannot save (.*) on the computer's drive%.$","\205\229 \241\238\245\240\224\237\232\242\252 %1 \237\224 \228\232\241\234\229."},{"^Copies are in (.*)$","\202\238\239\232\232 \226 %1"},{"^Installed: (.*) %(build (%d+)%)$","\211\241\242\224\237\238\226\235\229\237\238: %1 (\241\225\238\240\234\224 %2)"},{"^Installed: (.*)$","\211\241\242\224\237\238\226\235\229\237\238: %1"},{"^Server: (.*)$","\209\229\240\226\229\240: %1"},{"^This address is not allowed: (.*)$","\192\228\240\229\241 \231\224\239\240\229\249\229\237: %1"},{"^New: (.*) %(build (%d+)%), (%d+) KB$","\205\238\226\224\255: %1 (\241\225\238\240\234\224 %2), %3 \202\193"},{"^Downloading (.*)%.%.%. $","\199\224\227\240\243\231\234\224 %1... "},{"^Cannot download (.*)$","\205\229 \241\234\224\247\224\237\238: %1"},{"^Cannot write (.*)$","\205\229 \231\224\239\232\241\224\242\252 %1"},{"^Cannot back up (.*)$","\205\229\242 \234\238\239\232\232: %1"},{"^Verification failed: (.*)$","\207\240\238\226\229\240\234\224 \237\229 \239\240\238\233\228\229\237\224: %1"},{"^Update failed: (.*)$","\209\225\238\233 \238\225\237\238\226\235\229\237\232\255: %1"},{"^Copies of the old files are in (.*)$","\209\242\224\240\251\229 \244\224\233\235\251 \226 %1"},{"^System updated to (.*)$","\209\232\241\242\229\236\224 \238\225\237\238\226\235\229\237\224: %1"},{"^The update manifest is incomplete (.*)$","\204\224\237\232\244\229\241\242 \237\229\239\238\235\237\251\233 %1"},{"^(.*) arrived damaged or the server is still updating%. Try again later%.$","%1 \239\238\226\240\229\230\228\229\237 \232\235\232 \241\229\240\226\229\240 \238\225\237\238\226\235\255\229\242\241\255. \207\238\226\242\238\240\232\242\229 \239\238\231\230\229."}};trU=function(s)s=tostring(s)if not ru then return s end;if W[s]then return W[s]end;for _,x in ipairs(P)do local r,c=s:gsub(x[1],x[2])if c>0 then return r end end;return s end end;local a="https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/"local b=".slimeos/update"local c,d,e=b.."/new",b.."/previous",b.."/journal"local f={{"Finder","System Folder/Finder"},{"Imagewriter","System Folder/Imagewriter"},{"Updater","System Folder/System Update"},{"System","System Folder/System"},{"Loader","SlimeOS.lua"}}local g=...local h=fs.combine("",type(g)=="string"and g or fs.getDir(fs.getDir(shell.getRunningProgram())))if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))then for _,sn in ipairs(peripheral.getNames())do local okT,tp=pcall(peripheral.getType,sn)if okT and tp=="drive"then local okD,hd=pcall(disk.hasData,sn)if okD and hd then local okM,mp=pcall(disk.getMountPath,sn)if okM and type(mp)=="string"and mp~=""then if fs.exists(fs.combine(mp,"SlimeOS.lua"))or fs.exists(fs.combine(mp,"System Folder/System"))or fs.exists(fs.combine(mp,".slimeos/System.pack.lua"))then h=fs.combine("",mp)break end end end end end end;if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))and(fs.exists("SlimeOS.lua")or fs.exists("System Folder/System"))then h=""end;local function i(j)local k,l=1,0;for m=1,#j do k=(k+j:byte(m))%65521;l=(l+k)%65521 end;return l*65536+k end;local function n(o)if not fs.exists(o)or fs.isDir(o)then return nil end;local p=fs.open(o,"rb")if not p then return nil end;local q=p.readAll()p.close()return q end;local function r(o,q)local s=fs.getDir(o)if s~=""and not fs.exists(s)then fs.makeDir(s)end;local p,t=fs.open(o,"wb")if not p then error("Cannot write "..o..": "..tostring(t),0)end;p.write(q)p.close()end;local function u(o,v,w)local x=n(o)return x~=nil and#x==v and i(x)==w end;local function y(z)print(trU(z))end;local function A(o)local B=fs.getFreeSpace(o)return type(B)=="number"and B or math.huge end;local function C(D)write(trU(D).." (y/n) ")while true do local E,F=os.pullEvent("char")F=F:lower()if F=="y"or F=="n"then print(F)return F=="y"end end end;local function G()print("")print(trU("Press any key..."))os.pullEvent("key")end;local function H()local p=fs.open(fs.combine(h,"System Folder/System"),"r")if not p then return 0,"unknown"end;local I=p.readLine()or""p.close()local J,K=I:match("^%-%- SlimeOS System (.-) build (%d+)$")if K then return tonumber(K),J end;return 0,"earlier version"end;local function L()local z=n(e)if not z then return true end;local M={}for E,B in ipairs(f)do local N=z:match("\n"..B[1].." (%d)")or z:match("^"..B[1].." (%d)")local O=fs.combine(h,B[2])local P,t=pcall(function()if N=="1"then local Q=d.."/"..B[1]if fs.exists(Q)then if fs.exists(O)then fs.delete(O)end;fs.copy(Q,O)if fs.getSize(O)~=fs.getSize(Q)then error("copy is incomplete",0)end elseif not fs.exists(O)then error("file and its backup copy are missing",0)end elseif N=="0"and fs.exists(O)then fs.delete(O)end end)if not P then M[#M+1]=B[2].." ("..tostring(t)..")"end end;if#M==0 then fs.delete(e)end;return#M==0,M end;local function R(S,T)local p,t=http.get(S..T.."?t="..os.epoch("utc"),nil,true)if not p then error("Cannot download "..T..": "..tostring(t),0)end;local U=p.getResponseCode and p.getResponseCode()or 200;local q=p.readAll()p.close()if U~=200 or not q then error("Cannot download "..T.." (HTTP "..tostring(U)..")",0)end;return q end;local function V(z)local W={files={}}for I in z:gmatch("[^\r\n]+")do local X,Y=I:match("^(%S+)%s*(.*)$")if X=="slimeos-update"then W.format=tonumber(Y)elseif X=="build"then W.build=tonumber(Y)elseif X=="version"then W.version=Y elseif X=="file"then local T,v,w=Y:match("^(%S+) (%d+) (%d+)$")if T then W.files[T]={size=tonumber(v),sum=tonumber(w)}end end end;if W.format~=1 or not W.build or not W.version or W.version==""then error("The update server sent an unreadable manifest.",0)end;for E,B in ipairs(f)do local Z=W.files[B[1]]if not Z or Z.size<1 or Z.size>200000 then error("The update manifest is incomplete ("..B[1]..").",0)end end;return W end;local function _()y("SlimeOS System Update")y("---------------------")if fs.exists(e)then y("A previous update did not finish.")if C("Put the previous System files back?")then local P,M=L()if P then y("Previous files restored.")else y("Could not restore:")for E,B in ipairs(M)do y(" "..B)end;y("Copies are in /"..d)end;G()return else fs.delete(e)end end;local K,a0=H()y("Installed: "..a0 ..(K>0 and" (build "..K..")"or""))local S=a;local a1=n(fs.combine(h,"System Folder/Update Server"))if a1 and a1:match("^https?://")and not a1:find("YOUR_USER",1,true)then S=a1:match("^(%S+)")end;if not S:match("/$")then S=S.."/"end;if not http then y("HTTP is turned off on this server or computer.")return G()end;y("Server: "..S)local a2,a3=http.checkURL(S.."manifest")if not a2 then y("This address is not allowed: "..tostring(a3))return G()end;y("Checking for updates...")local W=V(R(S,"manifest"))if W.build==K then y("Your System software is up to date.")return G()end;local a4,a5,a6,a7=0,{},0,0;for E,B in ipairs(f)do local Z=W.files[B[1]]local O=fs.combine(h,B[2])local a8=fs.exists(O)and not fs.isDir(O)and fs.getSize(O)or 0;a4=a4+Z.size;a7=a7+Z.size-a8;if a7>a6 then a6=a7 end;a5[#a5+1]={name=B[1],target=O,info=Z,had=fs.exists(O)}end;y("")y("New: "..W.version.." (build "..W.build.."), "..math.ceil(a4/1024).." KB")if not C("Download and install it?")then return end;if A("")<a4*2+8192 then error("Not enough free space on the computer's drive.",0)end;if A(h)<a6+256 then error("Not enough free space on the System Disk.",0)end;fs.delete(c)fs.makeDir(c)for m,a9 in ipairs(a5)do write(trU("Downloading "..a9.name.." ("..m.."/"..#a5 ..")... "))local q=R(S,a9.name)if#q~=a9.info.size or i(q)~=a9.info.sum then error(a9.name.." arrived damaged or the server is still updating. Try again later.",0)end;r(c.."/"..a9.name,q)if not u(c.."/"..a9.name,a9.info.size,a9.info.sum)then error("Cannot save "..a9.name.." on the computer's drive.",0)end;print("ok")end;y("Installing...")fs.delete(d)fs.makeDir(d)local aa={}for E,a9 in ipairs(a5)do aa[#aa+1]=a9.name.." "..(a9.had and"1"or"0")end;r(e,table.concat(aa,"\n").."\n")local P,t=pcall(function()for E,a9 in ipairs(a5)do if a9.had then local ab=d.."/"..a9.name..".tmp"fs.copy(a9.target,ab)if fs.getSize(ab)~=fs.getSize(a9.target)then error("Cannot back up "..a9.name,0)end;fs.move(ab,d.."/"..a9.name)end end;for E,a9 in ipairs(a5)do local td=fs.getDir(a9.target)if td~=""and not fs.exists(td)then fs.makeDir(td)end;if fs.exists(a9.target)then fs.delete(a9.target)end;fs.copy(c.."/"..a9.name,a9.target)if not u(a9.target,a9.info.size,a9.info.sum)then error("Verification failed: "..a9.name,0)end end end)if not P then y("Update failed: "..tostring(t))local ac,M=L()if ac then y("The previous System software was put back.")else y("Could not put back everything:")for E,B in ipairs(M)do y(" "..B)end;y("Copies of the old files are in /"..d)end;return G()end;if fs.exists("/SlimeOS_Boot.lua")and not fs.isDir("/SlimeOS_Boot.lua")and not(n("/SlimeOS_Boot.lua")or""):find("/SlimeOS/SlimeOS.lua",1,true)then pcall(r,"/SlimeOS_Boot.lua",[===[local function a(b,c,d)do local p="/.slimeos/prefs.tbl"local f=fs.exists(p)and not fs.isDir(p)and fs.open(p,"r")if f then local s=f.readAll()or""f.close()if s:match('language%s*=%s*"ru"')then local t={["SlimeOS has stopped."]="SlimeOS \238\241\242\224\237\238\226\235\229\237.",["Press a key to restart it."]="\205\224\230\236\232\242\229 \234\235\224\226\232\248\243 \228\235\255 \231\224\239\243\241\234\224.",["Ctrl+T returns to the shell."]="Ctrl+T - \226\251\245\238\228 \226 shell."};b,c,d=t[b]or b,c and(t[c]or c),d and(t[d]or d)end end end;term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])end;fs.delete(d)for _,ob in ipairs({".slimeos/System.pack.lua",".slimeos/Finder.pack.lua",".slimeos/lib"})do local op=fs.combine(h,ob)if fs.exists(op)then pcall(fs.delete,op)end end;local usp=fs.combine(h,"System Folder/Update Server")if not fs.exists(usp)or(n(usp)or""):find("YOUR_USER",1,true)then pcall(r,usp,S.."\n")end;fs.delete(e)fs.delete(c)y("")y("System updated to "..W.version.." (build "..W.build..").")y("The computer will restart now.")G()os.reboot()end;local P,t=pcall(_)if not P then print("")print(tostring(t))G()end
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
