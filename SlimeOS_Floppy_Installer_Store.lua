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
-- SlimeOS System 3.0 build 7
return {
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8921, 1408218779, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 21180, 3793821019, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 2036, 3766927851, [==[hVVNb9QwEP0rVs5RpVIB4pBD2S2oQltWbFshDkhOMmXNOnHkj01Dtf+diSexEzaoPVR+k/dmxvPhlargkvHs5UWUWWKkqCBJJc9BZgljLEmfszdpm12lwkJlkMYLmyU8V84mqYVnBNc9YPd7YdhKVY2zoJNT+mKgyax2gEfibbX6pXllktS4fPSE0YvR0QrPTnKrvN5/NnvQUhWHkbIb8ekU/G6ctJh2KfjMc+WMCK43PWBbybs+uai9UxbmCdVoaXg5CnsC2yIOGVlRHEQvGjIacSAUmje5UjHnYJgE3nUGCzovhaqtVjJUgyAGr0EG7yUcRRGjrwleXFzE+J1xTckthPg+FHvwRs88zdvjZRqM5To09RvBmeO9s6Vq69gLbPsaDcFnP0JPQk4m6BMiP0RvcYjezYdINRB8ffXnGqA0w4cxKvY1JHXjzwPLTKpSQ0txh6ZB6yMHLn7vQ8/4SpY4C1PFYPmPxvBjLKk/H6DLkp+7oOhTncxu6Ropikkj1tFA0nWQIjfouBQ8NHjDD8CuybLAFfWTGqmfwbJbj8n77XJBcUFzHjdqi0386PFAtpqbfbIwIYVUJtxlRWDQtCL69zQu5YyJV5CL7EaLOvR3S2Cg0aeFROA3FHEmCNCVb2IvvDlMJU3ROJX9HPmpvLw8H0tXl6GkD/5Mvn9MJuN49sTR1eOjuHIhqe9BWKimi3XqQdj1/kz01TK94SZO0pYACR6jQIo4GrgfWIJJI3beQJ0g5fXSJcxetd5RWHPVshUacsV1GUt6FNDGkj4iopK+Py8pUfv/OLH4zI2u847dejjk/yTqEuICTWU1r2Aiu/Pwddn0HUTZ2sPXZUb8mcp2Hr4uO+CnieyLh//IxvKZBgrBZazgjgz0k3uFRfwwL2IhgdeuiWuFEB/1+FBWje1oecfV6C3snvYZ/zRYp2vG/wI=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 44651, 263180092, [==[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]==]},
{".slimeos/lib/vfs.lua", 9377, 1015314032, [==[zRlrV9s49nt/hVadnIlb1W0KLR1YzRwepWVKIafAgQ5DOYrtJAbHTv0gPIb57XuvJNuS49Dtdj7sB4gtXd33U44ST0REsAHzmM8C7rpuJJeG/M4f8LswDyYZv7tnszD2kxk+3t8Pi9jLwyQmQwAWftfx3SDOijTYCtPuwHrzHIVuxH03DYR/KAZR0BVOOCQjko8DxOEPXEVmpH5Jkt7dy+WS6Kh8kltB7BP4WzPYyMRV0HXSIC/SmPjuLAVEmhRDTI6EdwdFGOVhvD6dgiCn9CAKJwHpizDO6RmnGb5O5Rs7pXtJjns+2Q6jALdjWJgKH/c2o3A6SERab3rlCm4feKmAt+Sy2s7KFdzemYhRIFlMcS80XmH36NMu2YmzXESR2i/SKKzemeZ6M0oKv2Lak2+4V6RDuYq/pp1qyXf87lgbJeTDzB0F+Z6YBLA4GwO3JFzNikG3x944nNPNZHpDkiGhfgLQausXqUyF4YJbSj0Nz8CwoChyAZaSD0AhuA6zPAMCsASvYYaOMXak9bXJ4jAiNdZL5CuZBnF3zGhKHY3zkiw+EvFL6V+7YQyOcOmCRjJ4gJMRiPHsmWZylbruhYXmQiJp4DQUJ6JQZIciBTUBz5qT8f+HdBoW4hciIlqdiNwbd+mXzrPOM8n2atd96vxEpb0eGTJJZ1tHCGAhl7I5LbzNFvA2FFEWGNwll3wKv1H3UmFmoG9FH7St0ZsWQYyJRgnk/CAKcvQ/wxCw3WTaByAvP7yZAiibsFhiAtsepiIbU1D+mHPP5JMefjp4Txk92N35SBEbHJhYANv7u1sAsL239aEEaBrcBF/f3Tlo4JsLLAu+399F+P7eITW0xePVKJkFqdRFIkPq2WsMNtcfTmcTaqI42N97Byi2tvvHNACt1yeW5YmoEDb85qc+wO8erZ+0wufXOapKry3JtYkvl+BxFkReMgn+ZaE8fHtyCCjfbu0oKfTy1v7mkakMw1KjNPT7Sdadsq/OVw5eOXYn4hpSylcMm6XSbV8+7U6f9ZzO1ye/sKWnEmwYJUnalcvPvzpPXjWDcSyyj0EuQM+lK1bF4xQ8CZgfYIRQysbO2d+8JZzBqgoDuhBLnTFvnlNWyljOW3xObRbcoDsuU16hfEuBXLEZrzWRouA9tuQU/G6YAzqeMQ8COk9SnrNrfsVu+OzeQsoLggYkhasPrBVudURKVShX5RlYTrom5qQwKkOomKuRQY68jNk1u1koN4pW68jIZ8wqFU7hXvNrYOGG36yV5bdBb5JcBRLPLVt3bhv0bp31xso6hsMt5+tWrqnirFLN7VmjbThdP+PWvvVSOUGJRXcSFp5yrcRUwzReuZ2XN/it69LndAiq32QjEsYkhAYizbp3NRPMxHHvQCVVh7egl8KDb/GYOjXCXWD0ra7BjzcgQjeUQrZO357xdUnOdRXA442nPafqhgDVNntXI9tCZKPTd2d8dLp9hn8l9zq3woEpRB0r6jM115oT7WSma2NgmEkScTiPADbHOtTNOb9Fd88tGRytbKP0SNogkAJ8fAuylMIogdrdCkgeS10e5ALKxnsrFZSWeg8cUHo2HwHWUbbDfmcf2C776LSd5nfXfAci83eI5Q9szHfZVRjM+Md7kzOlkz1+V3WAqOV73USXtPe7/ZLP/uoI5aWnnW7H6bidTucpFOwnnd86p50vnZ/OIKnCWo8a2M8HfU6/gNn3obuWHqDXg0/sPDjAvz78O8K/Pjp6oOwF+40gC3SYn/u69cPgBjAHUJig5z6jrmwtk4ziZsUAPCsWgFbzxMFNBq5DtpPIh1bVQW7qY0fqmGWSPUgv/TTBJBv4jfYKyjnVZR2OmTkhTwvVfswnMUBgnkuTSfkIDXSaF1NZMfWSbKT3D843kiQ31+0O3ARWXbe5oqYH8tJ9sWD5uTlkKJCBFK9q14DJ59QxlsDcTqu8IB3YStlWSYqvCinYpXo6Mgmg8SzsYJVW9GYjXLd4lq1kr9WHuDVt1d4azttGg8g2TfKj84MHgQ9r7d4hKe6AV/0Ixb+BIrbITRFwTWIsbdFxJ1CwdMds8FHE4dcikLXvmJ04jeDOxSU0zNMqEVUzwRT03rWZOkZRJTMGGIguCVPHCPrPpjhIVYuvqH22TPjZqEl/sHN+wqhOEeIFP6k8DceBbsc9/dJxz+RgACjFC6VOeWwxZI1f9HhvTY2K0nOqeiZe8ixPw3jkQmUBRKDOjHgwQHayTkbZH0z0fu2h6JRAShA9mWTZudamWLLlFS9tgcWSJbFYkiIDM6L3tEfmrgTQ1AdBNNxPt4LMgy0R512xDPpX5PoNZxHLkp2SmVeN7WO1Cxz1Mb20RmfJ2SvO++jg4lXp4X3p4f02D8cmCd37MMFMLBkUywt4O17IFBxRSc+eScWyMxcqjH4MswysRLDMl3PMsQ7K47agNHEojg8TGUZIwHCM10ZNgR3k6zXnx6SpLRRI07ULABwqQ9KO/XZBqoMkU4XHlGixA7Rg2hQxEkXRiCBDWb+gKcqhBcozQGKMb2KFN/KB0RgDn6UHvWHiFz0WAwBiBrGZWCm9WryZT2MsT1QEdYW6ZNFyWIqwcweoss4eEmFFU83VzIJQfVXVmSuOLNOskBYPre3NhFjsoG0G/S+dsrYlHJgoDzW0fsJtLbfbwqty8z+j/jlNaeQDJjxu3zKu1Epmd0kajrDEcDilrOCv5zwBFUwTTK9F7lEHdrLLEy6ErAZCuNdy5bOxcnPP0CgVzwOzDRc+E0FTxBWmA88vL1drCeReq99jN0ukhcHpVfIG26/JeCIz6P7TIIO5M/BXMXPXWvKcZsvwDZQuQS8GdBNohzIiclkJpO7mUMPaWkkYkEO9aZIPTPJVGjZcd1rkG8K77IphabkRF8PKUFqthmuO2lxzLyFo0DAGBDizEDzsC0BgZIWxfb89qmxWXRWKsVv6BWlLQUmaFlOodlJnbSRCM73WyKzrdhGWkl5wA0YOv7WYF0pMgLHCR4RWLrswu5HWgBoyAPqegJrLTSPH9FCJz8pGFwwU2LBqMJnmNyofOXMm9JRo9ieIOReR43psjOuAIILzAItzb5NNI9t5LDbVsqFLpFbSJZdyr33nfQCCj+dvAXJ57+TI4QW1SDEtjO2rgbJemhfRUgMjvEPC6yBgyuzwy8orygtYY5Z9IJQm0ISpsR1L0AMFYHErAmt2A95eCcpaDARBOiJvGmQYPNLXD/LWoXEHodCL5QVF2upLGgUb7KeJyEuMRgFbqQqYeXUBuVTfay8WQGZA2DYkqK/WAIGCNnlZcZzGlyyzJD8yrOEX0yj0RB6UTcEPVF7NboVyYcopq+6J8VnIdRfUZcM/IK1UZTniL/XsYLC1gv4+fwYNg+UhcuCYiFSX356OcMpor+9zGWfFeTBDPdwLpUEMgmqlMzGRDj9R5XqyOoSQ7v582vmt82T137/+Rc9+btP3Uabc4u0eicRNUuQEUMNvSvqbEpPafP7piAyKPE9i2uwEHwiew3FZdT1l1kFAFNM+XdRyf3eHZrbZUtcTOe5MdODLB7d+0o9KPZArWU91Nebqn39Wyy2kd+IrCCJIdCDHN91zzpG0mVY4tGNk0b2K5Y5tTQCQBvfFEn9DFCT9RnX88XbzgXycBXn1EfowuIYMGMNkwGuUscrIe259L3mXTDnNAZgy/M9FzFCj+JulnmxYKb1vEBo1CZVqTriBW1aURAVC4gIdTchSd8Vb4uKmdJrERRYUrw99iIVmTsCMV7HSPf6f+TBCpf6OP4aZLyMIy5TByBA/3Ztensx/9AUaWnOtmbXCLluWElnJmFfkVA9zpQ/X6Hj7rC+pmDY1PvionFWhIA/MrOrqRSvfMXmCRErL+8X2EboiYPHUWlMQ2zfn6bZMXtP45zO6+ipqGsGU18iMtTEWXEo8bHzjSqF5PfFA0nhI8u+8KrD5b3Pab90ctAA285TF74OOuULmh8Wj+DJOZjGpjpFkSk0wtvcf]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4863, 3159037357, [==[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]==]},
{"SlimeOS.lua", 84289, 3349723470, [==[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]==]},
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
