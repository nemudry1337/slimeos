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
-- SlimeOS System 3.0 build 1
return {
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8921, 1408218779, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20828, 77450897, [==[1Tz7c+I40r/zV1BwqbJBYTCEPCZRqiavzU5md2dn9i5fio+dMmDAE8CMbR6eqczfft0tyZaMSfb2vsdtdse4pVar1Wq1Wq2GaTBwp2WX9dmADXmj0ZhSgce/rfmQTfiADZZhyL89sUXoreDzSSCMlvNB7Afz8siyvcaaeY0Jj71w1hh78Uf/q4elsqXXkE1HQVgecwdxy8OgLBC6456smlDV2qjqTqB2MOGVcoWNxnwQTIMwaqwnfuyxfgr3p+7g8cmbD8vy32mOSd+yRcln9phj0x9Bb+vv/HMZWADOvvPHcjzx5mU1Kmhymg4BaeeGIQhPecpzEG6NR+DM+BTGg9WzhhjTrJEb1OmskRvWKbbhs7LqeQIdresOq06JMFbO/SlVZwKdljNGgU1EF5Wm3GXDIonNrQkbs4At2Bd7wmduPGmMpkEQWhN7rINjFODkzEHpTc5xuNipgMfnKCISZujFy3CudTTj+hwDjXkQl2cCeUZKo2mAGD0JLSi782E1OG/iZzl4HS37lsMcOwiVOBfYtSFBkukXrZhEXTTqkEYd0aiBp08/ND6++/Gn618+fvrtg+At4kahFdlIRvIfQR/ViPPm1qBxKmLQh2qEMwDCrcf7DnZFA4hZbFOfOyZjSWyt2BqRWICsrc6gFyC6PtvR24aP2bi+3newQyxI+IRN6itRMLcStmFBmcSmd611/5V/i5bhiH+rgFloVOmv0aiwioDEg8BqQ4JVAVJtI62VyA0NJARBqiFxFWXZl0KWfRNYVWwQSGQMrjImwVz5A5AH2LFKVfvDZo30T4DV6nNgDlm+Z6CUgwTF2KopKclQIWhS1pl8YqNgOvTClHmBp1q9AO4e6f8aaDI/DAYa5xqbRa86p5mYGv9OacaJu1gUKUD63xbzhephTqLSgD8EPjfjz8vQjx4LdVeJVYGmOpL6aqCJ/OyM/mvjNJBN1uPQjSaa1WgYS30H+MIsmLWNjJ3UAMnHnwCrmtUg3j+NltMpDaBqGpgtQsLu/ScNIJr6M2/h+vOYBnAn/wTq3b38u0MwhQAm8MMHfL+4KAZzyA8P+H59LUnlwHxHigvBxl0qG6kIKfjEZsvIH0jt2cISVDLwAv7ungEvDWQlBgVqlO908E4QkiCSEbACLzSwkQn4iQ2mwXJYzLscvmp0CX9phwQBfCelcyn/SNCXl1sgMKSByIwEqRdgTRfSxUWhoLfkvgyn/jxCrbnT/rCPi/RvF4hasgsUepDVCmhnW43yu3fvruEPPopAnUl1KHnDLvghO5D+ixvCaLpfG+jE9OSs6KuB5hIEdPcgp6GBc3538fCgJhpn6OEhm3eCJIhtEUonGGWdUn5oSAIEEl5DgQ8NNU8IQt3dha5vkskLmhVgX7gCvW21UiqlwIeHdLXvUJz/E9CYGBwAbmU9U6+IwYt39If6WgxeXLzLdCMHPq+TyvwoUNTd76g1wC32aUvQ9Udf1aCMjdSq6aPDKvF3V1RLLUXr/3FQt0iKf9rSenJLEANR6Gic0VD/Rw8CXMpMhRrpHnOnbzd3+Vea8z9cWkQhezVUAtzK3suGMleb30DVoikGc8j3P9Df/Y7a58Athc5chN5f1EeAQZCb0PuL+gnAP7kKvb+orwD8S3eh99f0F3AEMkBQNII/tN89PDwHZsjX1zqILOVAKLgW4HX6VwSaHo90cqIkIj9n23SnbSV4ByXwb0ct1t1d76h9flOQQLopGOYkrS4w7HII/hxOuvdmbPcXBQahOx977EHBiTedBmt2qeCpP57EF9Olx94ZRT+EbsJ+UEVjhN4raLEMF1MPfMU0SgjNf06hMFjP2XXW1PPm7IMCQ2/I7sy4s5qJiTv0/vxABok7/38fw+Mc2vHIi2de7MZuf+pZEPn/9unTLICxVR4rT3Y+Njny50PrSobXV5wodK8worviFGCm4OSKg5ZCMUSMiWxjEMwHbgwNOa80srNxejCWwQEVZWjIiI06cau4YB5HbysxsqChDEumKPrR2bBwGFoWCwviyuWRO428UzUwvqIQqYy2rrR46cKdenHs3XobWI43TfwPVP6mddFqt+HlunN0c3UMLycnF62bFrxcXV85Tgdejm4uL50TiXx5CS8Hl/gfIeMflWA7eLloHR5eY6t2+/CQkI9uDg8JuXP05vDgGl4uVXOH/ipPJcEiuOKxOx94USl/QTL34ytVadklmL4UNx9elm3DcR/i9CUMLfts4m2ARtkHtyKMrEwSNgSbJT7cDwXz5azvhZYF6K/HGPnG6HOlYtvMObQVXQh1940bh1eHnU770N5rdQ6ZUQ4FonSCT2Ra3e28Fxxcoo4T/5J48Ahh74R95QuAplYROmv9bvn7jk1CCB7pnmFDz4SeX6U8iM1NrdXpsISeX/FJAsJ/IJ6upARbDGE/UUUqVyW9AVui7ITooBnJLMXqopcjEB/Z6nnELpyzmo12s2Ytu05vfwUP+/dWvdnonGBRC4tasshxsKiNRW0sKinGsxkmH/HSHUy8501CXpmonbVib9kdi7wp64OFGYfBcj60S9k7z17zVzOS4IC6zrjornoledNCVWIiBNa3p1MDkQuMbDCPXsLfwtp+TSd98RkHURz687EFXNqyLONKNozclTcU5LpAhFigsu+ZeVNFnJOxMFaMup2TIOHBxDDx0lIv7Z7G7AwEPiVto10F5QO7pJoWf+NNIwg2eW7IBoDkD93Yi0DU3hwvatX/at250SWhwsuPsNUSh4ye+Ylzh0NrYKvLLCAHOiWvvQTA43DpnWZ9dqvZe90BoasrJGEWeJN1MgMAC4+/rbXq/l4LLiTvau26tpj9Vy277iiRJ7N+MOWrbtKj+7EN2ygl82aLOOESAbaOCsomBSslkkrXR2YIFWeLXsQ4lDDEQIQkBbY27x5OoZTWFt6sK3rrFd0n0uKR8hMENB0l7RHiPzV1Q0rLYYd4N4ezoHrs2VSfN89CFn0vitlgEkTe/I38vBCGc7IEV0ObJlA3A0o71OZP3RN+5n6uWHYHSQJco+IbND/3tHGTiFE+Ls+t8r5RoBnmASxF3hRmTgpC1XApjMds9dMkP0rdpKb4EPo08+eWYRTdHjPgvhSqnCtseYaiFNQKhYo4DMZf1oyktlzdKPLHc1j+aj/cMQKfRiBVVHKv2kJBXgf1TRgZl1z1znhB8UUBPdlAKPR2xUXZtPdwS54iHfaUcRhzKFekyCap1rgAZA+SgB9HchJRBLj20TRqPX8HYlLOiIuPutwly6ZM4a5fGGe49XdDy2kd1xHbLmlrCTJDICsEEkGeSnJBqYJSwS36JXibwM1VI1jGkT80rXRWmrXEjJjqFatewYoRJdcww+LtJn1L6f+At/QiHaIpsiCaIiuCD0U2BJjH4mSIWz6uDesTTCO47t6Ck1y+6o7B2JDxw+wN+IeOcrWSb4/owkbddKs3aJ9utUyRJhuK635krWnjcwCSznJDmggLhCbw/oM1xKwEQgCbNvWqN5Bokeav3HLhu4feLFh51o10+mHU/HZvqLtmt6+G2FvdIaKTffkJCQmO+JRcpFLn18okXhclQPxoXZE3gYkK0pPl2rS848NXrdO3/O2+xoP1Zv+dDbsKCPWtmIm35/xd4dYsdx1vyhfcOL6RultfuHFYQlJ60dIzS9IjqY0Tir4F1i9MIjbxoU5N8hCFhyaDwbwnlc8Q+YlfpmevVFg/W7+w97bS6y5utO+VMuH++wtMi/wUSpXR+1VuT6gd70E7WmpT+AUARy5ntMA/dS2ia4PeEq0esf0r6WJZzyWRDX59RvAfuPUz6F/TRmlT5lDTrkORI4taWRFwQUUHOpYoOtaxWoLWoSgDHhCvZes85K1L29n/YEN6zcLw1nJIHyhPp0hFP1KOzhVl6Pxmo8zuQGYXWf7NWwDfCFA0/Tv/gtL5raypQpZGVr+Tyv0PLjxBSPWqv8Vz9T8I/EdDWdK/c3o3NSNg9+y/eLZu/o5CCEQDTD96C2vxjhGWnvpDFErpzkUribl9cC79OYu+hDGs8g2DLVY7oImFj0j0gpjiRaDjloxt5N4sKc/dGZ6AKrf+dBrBGfBnXDTlSz9OAPiIEWr8DKb+UDhZAP0y8Nw5li7ncBzB03IQwmat8JHKT0n5vQjrpUde7YiLhsbC499gwwYJC9UasTb7gw2eiqxkf5DAyxkPa6G2F6U0Jsgtkbhnt3RATM5va1azcXQMR6rmUQ0Gb21e3dc69QPbNlReD8VopCcJJwKHeCZrnqQEjup4AhU48YZv9pw2nW83Z0c0/cLGbV45bXuv/Z07ui8V82TfmiT7R8RhfM5Fslx8xo/pBabKijf7bfuMx7Vm46BjMApdtMU2r3Os5dRhbEl3oJLzSWJQsLCkLohYGzATSa1j7zlHkBhn65RFCEwjjdNYllS16boHJo9b7BY+Wi1UQEsAjlMsY0lXC1VwbOQ0OtSsCXJRLkpL89JQKfh9zfI5iBPZhO6EnWl0OjY0NWqEUWq0D+wct0q5xKFNK94Pa06jDZX1EKXO8Hm0jVY30NqEdizGWTLHKc7Kpg835NamnkBUhKeOWJO1s1HOYCXSKEEOx3Ufe6Ch4UjqFhzNbBSs0rxhAqo0o0PUMFF6hOqz2Z9tQH2GCfB6IHgjnDMh4KJZyQ5J6bI7n4nAytA2Fc5NDKWQodCSrnPUkUPTYwkAZkTSKuicdmmt7/xWXSpY7AMwRtlalx7umlTpgIn1d//KaaXL1OdqUfbX6dINFrJUmol9y/JhccOq7aCkmye2NCMQHVvoi3i6YdME1n1/zZJ9qEOs6UbmvU43Z31M7RTvONnyPdlrq3fop1Of4vKbJrUje+/gu8wULRWtltK2cMhP0QRDqsNCTstRrEZ9MebXgUQXU4sugFG3j2oN4bxkX9PyzkvLGf0pGNERWJQTp76pgfqBJE+O8im3Wyons7/lXMASaduvjpTkaWo6MDOf0U4d0LzkWLGyVSVCgXsHZy1Da0VAXtNbUuPURKKIDlrSJKakCniWdIqmw1DTYegvYAP9hsuNwaMNDhSE/iDwA/PiYAnYSlwiVNI+JBx8HhxSSadFONiqJVodHmZ0RKvjZkanRSUnbcI5QDrNp609lq6Wt9ZMAGZEs/AqkjMce8YFhUJ3I4+TGTmp026Iiia0KznjWGuIDamnMZRPbKiFoUlEegR6LfeBQ9hSMPSWmjnYYPexyKEDOhq4IZq3ydrYVv0FdV+/rWG4TjIEpfuTdR2dHWuyrk3W+8NNDVpnRnFzDgio7cI+bc4EKJQhOSeSEjgT1J7XZUGTaJg7N0pUVxwUTUFYd+qt4KRDSn98gF5Hu6bk7BzZWNBKCw6c1D5Rs3RUyRnBdedFXnMbuSNMByiSmAthPZptO78TIvLBkUDuCGSB2moV4h5J3BYzNvv2cc5J2CmlvKMmd5ycigfoheZVfO1II0JeXCcVX6uT7g7rlkA5IpTDTOQn9ZaS8bqV86P2OsrgoNGoga1znLMDw+6kW5jxtYell5metVNkyra8MTFpGRG8kNwxh0fHBc7Yi77Yv7D1RuTi56U801xlJ9NR58A2Rdpu23ZmdY+OjV3PEu4LDqNjn5FGSrOckE22DaGIW9ucaDPHd/aCBd8WndBKusjaWG0huWP7D+x76RZSgCm5NDDb5qSb29eu0cHNcMFUQWnRJI3o+JWfpDHc7GhHooNsLahJGcvI7wsnIzr1HGt+lPBSj+uWpfysYxuXhNiwj3Q/Sj/l4DRzi3woRGy3THXA4w6gmEtqZm7kuDkZwu10ikaQrpiXNZ02yt8gwsa/lbT7b8iRKGmp41UBqm/TFIM55AJQfgNgq9bst3gzp9NudhBlcPkCq+cADNExA6GiReqoU1aw5um4unFSF7spFJNw4VN82WkD8Sd8iOBTkSAzm/aiGxQNvDkGEuhkztBlFynwDEJMjGw1E8aECXUVtdHWYKeBO5ShA7i+jifi6JwsJPSdV0QoiO6b0JsdRQ1vA2H4SCBgMRT50ZUfypKCgJfqlQNqsPDmhMkqYcVWVxujZ5qBBCO29ofxBK/5miUK0ZYp4pb6OJCV5fERLFl3+A5erZQwViCT+Jl+aw5m4LucgT40eRTyhm66VXxiPBnxS6JTNFn0Bl8+hFKbpmGEqWyR7Ejg5RxbNQgJZqMotPw4nzd4IThkNONppMWHC9cTg7CY+64/7BULSZ9TtwH3VG5jDbf+NyC1VCyI/hy3ijF9GaCik5CEHUpqJKxXtzZqfO4sWCNWXt1nl5urLA9CLQmf+SIDIs0qobDn76vUCuVcuOwLi1DmacJas4niEuTG17UWm9Ta+lrhOyQsgyCw52SJCQlESCaZbuG4VdUGqvCrrUqORFVa1mDdHWwwrw6SO/SzpACe6DpK3WVD2RK/q0IX1gWXxivBr2VB/MSxxe0xswYJAu16dncsBrEQd7SrU6KKaQCWepPRYUeXIhwSwCB4kIs0LLq3W/GFvLKjlYnYYkIExXPxQuW91DFefecCU96bI3FRckpPkT+k7vdSbPJAxLU7tijoR1T0bIPwKg3EGVfIQHlBt20ZcQFL6kQCSySCefXWH9MlGl7QLeAikNFj+1pvYdzn4TdvoeB0971eqheF93rqIk+NhzSxO4BbvjAXncAKbRbpPpDR885LSunS8BrD0F1fedEj7PzpnblSeq4ZhIW78CDKnRVQHpBaNLE7W2BmgcqJAcOSMybCOnGwThRmTTcNnm0aFLLN7Rja0dKfjwLcE9wY8PtLuFCXm5DoHd/zKSvYpAE5OP7I94biOJQWQGYdSEBltFBFBF92L5nZMEYi3jf5dXeWdTC0M4BkZjNi54kBWTKgQOU7V5LXs3HyZgmJ4+7RxC4wt+pUteJAIz2+J7wlv1WvVmgYzIAJmX0Di77H5P2IyMPBeiF0cbVREt98Vt+7V1PIYo6Y3U0PiMGzFONXyTER4jTGr4xHEAuAtz6+wcFePzLTv0xLfqZrC7q80DXN2yyCML5XWH9e29BoQ3e1liGuf8WC41akrHQCtvSWrpy2LfgG6u71OmlpRdYR2Vzl2We7kLy74cr3aP0+P1vR98n5HEIBapVv0AjLVQ59wdWPVdnbVNhcuAy0d6J7aKogFNt6gAvks4UQscp/zzVvKV1SlVT4UUWaSKicuY8eOmRmrXTloR5S/27Au/+4cAeeiXRWxf7rHaeV9w7gripAixksxxPMz3gsR9i8ohtQDGFlFkG/liL3EdUH3RbNprA51/p/RYlokQcruDEfLSrMkQLP2xAl+lOyS8UUyvA6V5Se8ULXz3ihkFLqzrFmHWKUYAS8CFKjBpVYKC1bcwbTC2zp5mmLZQr8S3FkuUxD2IcY1oDbABd52lSknsEnhoLT4nujiGhZmECqXBHAeA36NphYld9xcvaGtb9VbGV/hXuOSNL8YrfdKj5RHbEiVwSNBsGsj6401hqc2SV984XYox/q0Ud4KLbSrqHQzizVzhEhmha4hDAA8fYaXsi64F0A+I5yoHs4szhKdO/NYvdvajUg3W4Vn7lhQV9MSCRv9+QcYhttXcYTcF6FiTG32t+wwrqhBFvwQxlsIDt3G7BciJLuL3lzaDNtQ003Ibln0EArFbkP6Y6r4C1N06RcMayQexPhZHtTvlPynk81Glw0VjMcSneYrvMHygGWllngdkPIx+qVbl7H3gZCI3VIr2FwkQdPSsKLKN8TE27TDDLTsf80WP30G4fsWkgIwTxyJMPTM4g7Yu6YuZNdv1CiblpcOAC663/rB0tkYpvPgdanxKm7sA9hK9c/EyWU3uefE9Da1dxl7oC5HhHZOIw+WvTRH+d+E0W2+Mxdt+6O4edRWtTd53MoEPGcz2fcHagMBvczc33j51PyP/vC6BdfXC+fp6mnOzAwZNMC+bqPzJ3KX79BLh7lr62407PdsoLB9mm8w9yQE2PkiSGADcfuJnV3qqeGoNz79Y0SOcigL2Tggwyk+y42eOR3XHcfjdYkxES2fl6C6U/A/BnxpWIED37mLgoEeaWlbGkCek46p7ncGV0iqIX1uxeEspVoo5QK2r59RiTFiTNfjMQZKbSitJlUGCL4oMlC5ZmoXBjw68SI94UY6pQMB9+hwLDXH2iYiIaJbKi+/Q62I5enD7RhfQEiPjcteqdn3/zVqSdGdiefSOaeWKZS24BG80afifyEmROw/MQ0UqOZSqaCWn29zBgE59wgTVnP976Q+ZRVd1Zkoei7GzDey2UYBeH7ICJ0Ku1P/dj8npE7g8OMUTDPFwS2LSwS9MccJhTInXVj+p2sU3eevgXybddvZ7lfLPulHwlTP1HAxU+LZSURp9RpJQ43pj4Lf0/MXdIPikkAvmIVZRA4DLgRUATJXcJx5zt3V/Ah4dGY4NFYwn0Bg1HC9bFOv9VARGQsA1iZ0HBBKCAjdCOIMoqm6s4pid4i2jaIqOoGaUkfUkoxBRlpK2ILy41hvsT49GxBV6ZAEruqB2SVE+1TYpMT1bJMbFa/EkfITGEyhfakU8/1v/Wzai7tRoJm9sNqco5AxEW/rIa14pfVFN5z2rGx4It87lfmvmHuBXMvaYd5A3aIsl7cC3j7umOPWXP3zb6Llt29lFSMYErHgUO/UdJ27Neht7DWNtO/KbiVqor03mzROzi2t1B1OrZk48JsBneuOTYO2oqNPH/tF3oQona/gqRduSOITsc5Vk/+0Ah3tyruXk2imgo2Yj6bs5At2VcGvzfCfmQfmRFqYu4Jc78wd1P6Jw==]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 2036, 3766927851, [==[hVVNb9QwEP0rVs5RpVIB4pBD2S2oQltWbFshDkhOMmXNOnHkj01Dtf+diSexEzaoPVR+k/dmxvPhlargkvHs5UWUWWKkqCBJJc9BZgljLEmfszdpm12lwkJlkMYLmyU8V84mqYVnBNc9YPd7YdhKVY2zoJNT+mKgyax2gEfibbX6pXllktS4fPSE0YvR0QrPTnKrvN5/NnvQUhWHkbIb8ekU/G6ctJh2KfjMc+WMCK43PWBbybs+uai9UxbmCdVoaXg5CnsC2yIOGVlRHEQvGjIacSAUmje5UjHnYJgE3nUGCzovhaqtVjJUgyAGr0EG7yUcRRGjrwleXFzE+J1xTckthPg+FHvwRs88zdvjZRqM5To09RvBmeO9s6Vq69gLbPsaDcFnP0JPQk4m6BMiP0RvcYjezYdINRB8ffXnGqA0w4cxKvY1JHXjzwPLTKpSQ0txh6ZB6yMHLn7vQ8/4SpY4C1PFYPmPxvBjLKk/H6DLkp+7oOhTncxu6Ropikkj1tFA0nWQIjfouBQ8NHjDD8CuybLAFfWTGqmfwbJbj8n77XJBcUFzHjdqi0386PFAtpqbfbIwIYVUJtxlRWDQtCL69zQu5YyJV5CL7EaLOvR3S2Cg0aeFROA3FHEmCNCVb2IvvDlMJU3ROJX9HPmpvLw8H0tXl6GkD/5Mvn9MJuN49sTR1eOjuHIhqe9BWKimi3XqQdj1/kz01TK94SZO0pYACR6jQIo4GrgfWIJJI3beQJ0g5fXSJcxetd5RWHPVshUacsV1GUt6FNDGkj4iopK+Py8pUfv/OLH4zI2u847dejjk/yTqEuICTWU1r2Aiu/Pwddn0HUTZ2sPXZUb8mcp2Hr4uO+CnieyLh//IxvKZBgrBZazgjgz0k3uFRfwwL2IhgdeuiWuFEB/1+FBWje1oecfV6C3snvYZ/zRYp2vG/wI=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 44422, 3217527401, [==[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]==]},
{".slimeos/lib/vfs.lua", 9272, 2363905064, [==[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]==]},
{".slimeos/lib/wm.lua", 7755, 2941537447, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4863, 3159037357, [==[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]==]},
{"SlimeOS.lua", 81556, 1832401713, [==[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]==]},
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
