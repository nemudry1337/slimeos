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
-- SlimeOS System 3.0 build 8
return {
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8921, 1408218779, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 21180, 3793821019, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10121, 1189111363, [==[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]==]},
{".slimeos/lib/menudata.lua", 2036, 3766927851, [==[hVVNb9QwEP0rVs5RpVIB4pBD2S2oQltWbFshDkhOMmXNOnHkj01Dtf+diSexEzaoPVR+k/dmxvPhlargkvHs5UWUWWKkqCBJJc9BZgljLEmfszdpm12lwkJlkMYLmyU8V84mqYVnBNc9YPd7YdhKVY2zoJNT+mKgyax2gEfibbX6pXllktS4fPSE0YvR0QrPTnKrvN5/NnvQUhWHkbIb8ekU/G6ctJh2KfjMc+WMCK43PWBbybs+uai9UxbmCdVoaXg5CnsC2yIOGVlRHEQvGjIacSAUmje5UjHnYJgE3nUGCzovhaqtVjJUgyAGr0EG7yUcRRGjrwleXFzE+J1xTckthPg+FHvwRs88zdvjZRqM5To09RvBmeO9s6Vq69gLbPsaDcFnP0JPQk4m6BMiP0RvcYjezYdINRB8ffXnGqA0w4cxKvY1JHXjzwPLTKpSQ0txh6ZB6yMHLn7vQ8/4SpY4C1PFYPmPxvBjLKk/H6DLkp+7oOhTncxu6Ropikkj1tFA0nWQIjfouBQ8NHjDD8CuybLAFfWTGqmfwbJbj8n77XJBcUFzHjdqi0386PFAtpqbfbIwIYVUJtxlRWDQtCL69zQu5YyJV5CL7EaLOvR3S2Cg0aeFROA3FHEmCNCVb2IvvDlMJU3ROJX9HPmpvLw8H0tXl6GkD/5Mvn9MJuN49sTR1eOjuHIhqe9BWKimi3XqQdj1/kz01TK94SZO0pYACR6jQIo4GrgfWIJJI3beQJ0g5fXSJcxetd5RWHPVshUacsV1GUt6FNDGkj4iopK+Py8pUfv/OLH4zI2u847dejjk/yTqEuICTWU1r2Aiu/Pwddn0HUTZ2sPXZUb8mcp2Hr4uO+CnieyLh//IxvKZBgrBZazgjgz0k3uFRfwwL2IhgdeuiWuFEB/1+FBWje1oecfV6C3snvYZ/zRYp2vG/wI=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 44651, 263180092, [==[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]==]},
{".slimeos/lib/vfs.lua", 9377, 1015314032, [==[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]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4863, 3159037357, [==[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]==]},
{"SlimeOS.lua", 84520, 1559104051, [==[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]==]},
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
