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
-- SlimeOS System 3.0 build 5
return {
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8921, 1408218779, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 21180, 3793821019, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 2036, 3766927851, [==[hVVNb9QwEP0rVs5RpVIB4pBD2S2oQltWbFshDkhOMmXNOnHkj01Dtf+diSexEzaoPVR+k/dmxvPhlargkvHs5UWUWWKkqCBJJc9BZgljLEmfszdpm12lwkJlkMYLmyU8V84mqYVnBNc9YPd7YdhKVY2zoJNT+mKgyax2gEfibbX6pXllktS4fPSE0YvR0QrPTnKrvN5/NnvQUhWHkbIb8ekU/G6ctJh2KfjMc+WMCK43PWBbybs+uai9UxbmCdVoaXg5CnsC2yIOGVlRHEQvGjIacSAUmje5UjHnYJgE3nUGCzovhaqtVjJUgyAGr0EG7yUcRRGjrwleXFzE+J1xTckthPg+FHvwRs88zdvjZRqM5To09RvBmeO9s6Vq69gLbPsaDcFnP0JPQk4m6BMiP0RvcYjezYdINRB8ffXnGqA0w4cxKvY1JHXjzwPLTKpSQ0txh6ZB6yMHLn7vQ8/4SpY4C1PFYPmPxvBjLKk/H6DLkp+7oOhTncxu6Ropikkj1tFA0nWQIjfouBQ8NHjDD8CuybLAFfWTGqmfwbJbj8n77XJBcUFzHjdqi0386PFAtpqbfbIwIYVUJtxlRWDQtCL69zQu5YyJV5CL7EaLOvR3S2Cg0aeFROA3FHEmCNCVb2IvvDlMJU3ROJX9HPmpvLw8H0tXl6GkD/5Mvn9MJuN49sTR1eOjuHIhqe9BWKimi3XqQdj1/kz01TK94SZO0pYACR6jQIo4GrgfWIJJI3beQJ0g5fXSJcxetd5RWHPVshUacsV1GUt6FNDGkj4iopK+Py8pUfv/OLH4zI2u847dejjk/yTqEuICTWU1r2Aiu/Pwddn0HUTZ2sPXZUb8mcp2Hr4uO+CnieyLh//IxvKZBgrBZazgjgz0k3uFRfwwL2IhgdeuiWuFEB/1+FBWje1oecfV6C3snvYZ/zRYp2vG/wI=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 44422, 3217527401, [==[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]==]},
{".slimeos/lib/vfs.lua", 9272, 2363905064, [==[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]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4863, 3159037357, [==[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]==]},
{"SlimeOS.lua", 81556, 2484353816, [==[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]==]},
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
