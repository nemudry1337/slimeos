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
{".slimeos/lib/apps/slimepaint.lua", 43167, 1947473318, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20347, 56058741, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 1970, 120039330, [==[hVVNbxshEP0raM9WpDRqqx72kNppFVVJrTqJqhwqYRjL1BgQsN5so/z3zsIusM1W8cHiDe/x8WaGlZpRSWj9/Cx4XVFjJFQLSbcg64oQUi2e6neLtr5YCA9HhzTKPPK2uvHVwsMTgssekLu9cGSpj6bxYKuXxbMDU3vbAA6Dxu3BSs0Oo2wz4kTwgh0EuEQY8UhgpXw50eIlWJrBcSOp1zZNHxsn0vxND8ha0g4yg2nlrZZpjQjJmiqQicThJFg+4CrCs7OzfIfONYZTD+kSnUPjyH0IlkylPRjKR94tQtyN55WYpWardfYrBWbMteA8tSklPyKcnGzfeK5ble3HpK0wEEgvSOsLYCfK/H9BFErgPZbAh2kJaANpre9hrAC4GybGXYGLdKirMB5YrrBVQRv3HayANuycuDjfbz3ha8kxe6ViiPxH4+gp5ySMD9DV1a9NUvRHLUqGN0YKVmRylQNRukpS5CYdlYKmCrmhByCXMTLDFWqnR+pX8OQ64Lj69byh2F5bmrtgjUn8HPBA9pa6/VyFYPM4KJrHZX9boaoJjUo5YeIV5CzbWKFSftcRDLQ4NXMQ+A0s10QE8cpXORchnKoyVtFYlX0dhao8P39dlo3iydL7MI5rPxaVcZp/oFh+0pZNOtTPJGTadMV7gSA9Fv040pfzdENdrqR1BFHwkAVS5NLA/kALikRsQiBmIiov519Z3YaFUpvrliwxsNXU8mzpSUCbLX1AFC39+NrSSO3/sWLxnRyX3nbkOsDh/DuhePGiljJFj1DIbgN8W1Y+pChbBfi2zIk/pWwT4NuyA04Vsm8B/iMb7XMGmKAyO7iJgfjBvEATP01NZBKoakxuK4T4VcgP5dH4Ljbv2Bp9hNzFfsafBd9YRehf]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 2175, 1037301614, [==[lVZdb+o2GP4rEdIkZzMe0IOOpmKkFko7adtNz7SLqkNO7BALY0eOIeQg+tvnj4QEul3soiTv9/M+72unQqVERAQmGCEkvJDtZWq4klEKKGQwi3kW0RmLTM5kpJnZaxmxiEl67wzz7MqQeUMjUC+ErOtE4NM5UzpaczyC42lEVdSYDnjy95rfW5e39eEdp0ooXSKjHgU3YH2IuywXbBuQx00VF5a/Kz0YDTpHiU+UGGJ/1T4RbCF4un0tGKN4hKawVHtJf2MHJvAUpsQmsqXkFk9gRYQoSME0Hvv3hcPSIkprIs/nCwaJfOiSCVKDBg04jaGrMEKT6Tl+k8ihQF0JizOydk9ML5FQhII4QFc4QZoR+o1Y4IA4+lXg2LFXQBpxGRWE6xKo2JJo7QXGg9tGB87Z6rteW02HptVcuu4rfOt9xYoL1spsV5h6pQRl+ndCL+q9Fr/K0lhnpl8tCAvDIw88vBXv2O9E+3dvKcxZuv2rrQ9iiUpyYCC+IejWLVDFKW4YvnTgltLUBQOcxh94IPe7JLTF6Wwc+ef8l/D8YfyBR1EPH+pNv11wn6tn9qz0Mt+Gf1qYS6+9bkKLzf4mqNLcsGbcMOS67X/DzGtdGrbz+cs2+ERZuX3ctPUE3+R2snsGnX616eOAFZedZ5Xbkk7VOSWCpFuYEH2T71mT2qlvPQ03gv1bbW/oe1sdSVMmzZVKZVnntHFFUqHKXqBmFAq1UZ2m2OtCsHN3zCt82pEj/gozQcr8T2m4sJeLF77xnZ2j5AKWxbZ9Phg8HI+6I1wh4U5Gu08UGxXm2o68Oz2x3Zlpe7OlYEdMjjKhlAb0J3uiYziCFbJgridXoZIZHw9o/Ckn/j95Cka2bvXdfWBHahFvQTx0BtvWfBIWuRFx5xE6O8IaF/ZFALvdvMiZJgJlXFI4aBIPYh+LjxGxC1uHX1TYu+0PZVijtBxYJvt3vA+KbrAmjBXge1P6Ad+wXOOH+cgn7HUVMrsTJ5WxlZpuenPtWrI8Te4bWxiztdlbRxsvAXf5tqer25VHfPfjw8+e20ZzbCjp2oSDhJsBfITfXavjSdzgOQY8jfQ5Kie66IddzcJu3NWl1yOqIJKJsB4LuIRPcNVw9Axf8AJVwwlcoHw4aQD7G+l5dvfFlXmZ2Y9oC2vl+ARPH9iblvPxXXz1WSaiDN9sipdD+/lxYhvmegLLGZ564WmOJ+Flhl+G4/9M83UInoZf/Jb2ltz9z9AucDsCo/esvzIp3EB3HiWs/gE=]==]},
{".slimeos/lib/vfs.lua", 9256, 709054239, [==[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]==]},
{".slimeos/lib/wm.lua", 7494, 4147966913, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 6787, 4257482476, [==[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]==]},
{".slimeos/lib/apps/about.lua", 6144, 417171510, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4890, 3511426605, [==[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]==]},
{"SlimeOS.lua", 71869, 2833739981, [==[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]==]},
{".slimeos/lib/startmenu.lua", 802, 2004353906, [==[jZE9b4MwEIZ3fsUpEygGlaRTpcxdK3XtYuDAVoyNbFPCv+/ZoYQ0GSohBPf1vvecMjVX4PHiGbRSKThBURRJnsOnkj1Cj3oEqcELhA/FvdRjD87PChOLfrQa2lHXXhqdXhjMDCYGgoH02Dv6Mt9oGaDmlcImS4DmrlOUMec36CzOV5VJegEclOyEB28GwKZD4LqhYMPtGSrjveljOIlm7yRro4x1RaV4fV7/JkFOSDcsuFQ7b6XuCotDuvsqj+WOBmRrQ1R/t3x+GNEaC5KFxQIPOXBpXRr3zKAxCdA+AaU1EzGc95Iiso0gCodDAKgptDjZlyxU/nXz+hLc5If/+AFUDsPEq67RJLuAjrayW04YT0mqCDDjTU4neUtXHWVDTUivGEcE2ngreuton3TEktCSLkLbg2xGrRtFg79njDDoIS5tx8hStoF1WPIRZoi9ubFKy4DqmG0bUDfJ9bUefC/y8gHz8f7o0Tp7YjCM+gE=]==]},
{".slimeos/lib/apps/installer.lua", 17589, 2195708306, [==[3Vxtc9tGkv7OX4GDozNgQxBJWbKjtZzyWvHL7ibrsp31pmTZBZIQiRMIsABQJOP1/fZ7untmMABBWU72qq6uKokATE9PT79P9zBpPo5SZ5JEaT4tA+dF4JTjIo6zwFnNnVMnDMNeyiBvfnx69uunn96+wFf3TRxNNs6+s4jKKnYiJ02yKycvnBdJ9XI5cop4kbtq3uUyG1dJngG2KONfitRLssWy8tVwCXRVXlZFkk1lhPC4rn8yLZcjz/24V953A+sD3r+TDz2aW8rnux/P3Q93L+5akHf5y3d3t2Ddj6tpXAFPscwM9k6AP7rODbQnl06WVwCdR9V4BthZVS3KH04ODlzfqWZxBiZWyyJzsiR14mzSU69lj166WCu8fwPWe8si1fwdp3GUgSZ8Mkt55x9/uHNx38dK4DVGehqK/ypiDwytgilfZXERsGwDZ1RE2XhmZmxtYppUs+VoLxzn8wMsd4DVzN8K+qVfak4wet55z1rpd63wHbASlxqYsVN6YaTd/OXV6I+WVog1LHkJnlOov0vYZAK/3SCvz3qa09xVi43q4UuXdC+TNP45msfPi3xO9vPN0hXYDCja7KwZxla3KPJpEc3DdBm5zD2eUm9RoWjAORanafzkMskmnhuCb4PAqYpl7Dcm858wdNx6tuYcRrr2nyZldVYk13HpGV2Emzh1Pn/pXYLsT/BZySR2ksxJFlFSlN4iLpLFLC6iNIQhE+8w1XcmuZ5+9Q6kLYBigde0Bf9us4gFpYj96p0TZROGx94nRInww2A7C5xZVBp0k6S8CvHhLKqiBqIzRkSgjek/Bc580ZwNMn7Kl1n1OqpmDRQ/CS0g0ZsvfKZInKfLA8Dz3ywverksw6Q8SwqGFMtaVud3iHn3ncEFcVA4d8p/QAUtiTdMhFmNkiz2XJeI85Vm2v9W0SiNwzIvKg8YAyMvD3se+docopBXeOyM5AEzfS1wTOvU95h0E4oLriLOxEVpnARZf9vaYJ8v37177Tx9/cpJSoSykgibhKJbmsfPZvH4KnDG9OfHguyRcIX8/subv4lRaYch0B0LAdIZAeVVPDlxXFJjE7s0Zt9atogRUuN6NUi1e18A7FjtDC4jzSMIMoIL2Foxbi42zlmSQEXrvInLRZ6V8TP6SsrQ8d1jqx/2+wrDBPqqMBQg8CmUkWQFZUjzEtBELa8CFcMs7VJ52g6hgEZyLE1OAYVvGz4h2BnW/lJCpYpopU3/kvxdFa+rZZWkJW/NM6/hElsrkMwkmPj27z8TiR2Dv/Eg74ct6TLz2Wz0ym7HdhgdUwSnmkXXEAnpWVPLApaktuRLZFFMudErpodWBJgsWQmS7fVeZdegdOLwupdw/Sq5arhMoNlpQQL+DsHWm8409yTOMI3TWaiiDvHws/X+hcj87LjzKMko/M0pyytc+ABBMpsU7DvO3V/Ajf2n0zirXHIn7ts0mcd/f7uvNdeelQKLWJ5LSUqZVHmxYb5cwu1MXO3LR4XlyTW9lvOOFglweC5nAkgE8B5KMsC5AAXW8mCP/8Fnzjbo5YciHi+LEs77dICEDIshBoIzoYrLeNIxWTMLstPmKz4JSwW0e5YoRm03Xo0gtf8S6JbikpqN0tpx4yUkssR9Wxqg5QhrLxvxLaniucWVGgG4Auw0HBJqRggHNXLr1XhwgTiyHS3MkAoaTAOvfn5HiFBxwgAa77+V3tScVBmOxVCT5ARmb/IXUSUtY+yAGScsMGpC32Q9gekAMRBWFkHWoyC6bKOMrmMKzN6CQyv5Hi3vSVJI8IOfpLDJTCP+0kAdVlllyzBeIy8pEa4LleDg2zy6imkmf6wXnxk1KsN8EWdqbXdVp7+zhgu4jLBlADyLMhpcFRCAeFGWFqVPO6PBLGRwT3Y2M85boaaMzOLLaPosgoH9Nd4E+vlZnKZlm20TaPLbcZwl4z9H46tJkS+854HzPnBeau5dxRvs8L0Qx7S9pM3RZ/CuXkdkaL2fEkzPXlx0X9AuYIOLGWO+5wyxHv4c6rG1DTnLi+S3nMIDLHsWXqZ5DhnOAN8Pj/vGA8ZY5tdOoEdHdV6dLydMRu+zQ4v0w8GDwNnIUx86Lh/73+NRvvYfOF8CA/3wkYE+NNA8sQv60OAeHtW4H9XQh0c2+HHfgFukPLTAbeiBgX4w/Dr0I0P4g/4NpHzZjtUJZavp3BuvoUlRGf8akN7TacNnN0ZeGyhntSev1k0xjNfwN17iHDjwVfd4Kj70QyOWimhg3Kg9JBK+nSdAq7wd0syFhDOgrr+v6bty1ov1ebW5OK/W5NbGeZoXJcIePBdjIwIGNbRjoLUj1DNSGIFjZ8OKwHzxz4D++2vHzqz9BGYXM+bNhDa2D00ZEnf4C/FmH9pwVPMLqS1l5x7G7gHAB6OGR8QyTMeHDX34XvwVAB+fYiucHmH4MTEDaJmmaAS3heng0NC3A08K0aUbrsgs/gnEk7XaDB43hDi12J1a7E4tdqctdqdgYMrs9ryU+QBC97BTRKO+z1MUV6dUeCIq1TslE1vHDvqXGLQRdQIB+9gneISlNhd11Fyr8ZUe11lyaosRvhDbop1o7yExUMLuOLWCrvgEKxFhEXlr4B+nIYlksSIJADAs1KuGJGK9jUCSrBYzA6leWWwiV+Y2C1RkyBQJ3STKJ+QwjhqMS5PprPozNmMxbzVDEOiNkMhf1byTQErbVW7QTmA0jYoTRCGryzxaezjKqxn1uM0Go1fEDvD8Hqs57ZFfPPKf2FfFA8MHvt7vY4I7srfY3pImmoEH4eBIdNojXh0CJXHqiBTqUCnUNq7xJspaaA5rNIJiSCge7ETRJKe3rUWavYopK2QZmi1lkjG1xAPya1hdlO6J5ul9gbcFLYQRUcfbhrJBkMxXlrBzpFjTm2nDv2wh59rztVzXaEB+e7BpRUYR5bAPl7UdMA+HvjaV3LKUz0gL9xFr+ogU9DgwjzDIgTzV3wTQ+WJZ1ohIYV8/IDbk54MLoY2ehxfEvZHliUaWJxpZnmi0brryEXY/sh0/24jT5EOJtctuLgyOwQXtJ+47Q8tRD5XrBmWlRU3JxmyRpD806CpBlxrYGWNMlADjDuuV9umjjb2FmAEIeyfiHThMDKR38ULDLpytoNjkZp0QPAhqPR8EtU951KVSw0c+mAy9quezCz/egeT7Tr3sE5L9Q/YymI7NPeyrgNRES9mZwTu08B53Eid4h74RyViFoZfNKIOEQiKRndWejzeaYxiX6SpKvW9OXyD0ZFLhDHQ8U+mTlQ5c00lzTVjFE1r0Ug419C/Ox+R3hhhLKOJe9BbniSbhuoclzq85LqsnrAI/g3H73ASDRnGvjMe52nIiSnjcIuQ8udBnGZ7D3knwPuEH/nohUgDgNZ0KBJJVS1Zw1Lc/qSHQ6ViRy5rE7ptbKDKxvZx8vlDO3GC/biQR9l5IVbCJ5gr6i5ovRkDfNFDLiU5xwsW/o6TiMtD5MRyX/LdvL3jUWnA0VUfIqWLlnzQK/gPVdD5SZgwt8c2SUKLz8doq5fJBECXNqPAGw0cYoMm+omjaKuEa7R2Q9rY0t6W2F7WyDkhZ62wKAKLOoOSi9/yEim18AhjjPEmj7Lr5YagfDi/83nbqbE4S46iYvInHlQe1W5oD2Up75DmiKR1NjKUewmwr8hC+AZ7ZwIOWu1gC9rCGNdkLDQ8bVu8R2jEndUO2CzNpc8MkbyliwtSZPVWdvw1zVlSNtisXpoDObms1Dy/z8bL0XFSMPyVZWaGkiHpasztY82+VZO+pkM/d23BVf31p0zoY6gZvyImzacOyt+mhzkeNCFrSDXr4L73giSpnecEeqHepu0D4fmkPqPIxFWB60xkVHvUb9YteTcTX8cu7HLupX5+jGKQw8iuXuxVSbvzg2e4CBWg+FCjSGJxgTrUkKNOl1t+e2dkQmlabjrNrGVdvGdiblzAVAKOPW4UGqamxYFh1p+txs4CVjtE6Xaod4c91/I5shGXMSGLpKxHLG6LFIPcK8FdxmZygNcqC4HEthh0Whf09rVeu1jAsTPBJqrZuGKOC0dwxUDcQuk0heKXmCbGdVNpA3QRTsekV3QWgGhPsBeYCa9GzAsVHH/4GZcTUMxCwdNdxg0aiEzRS+BeQjNb566R8b+8feQqlBMO6HFguhFht9qgsk6yXBfFEiOAo8SKE04qrfyRlglquRJx69gl1kwfCTa6O/Usqd2qE+MAOokbfisEw2Jz9bJ87MAT2RKgXMehhHtmXEWv2DNUNjBJBvKCC5zzKPNMkXzvwtQyCqTz56wztUjqYaKX7AKZxKy7FXAURDTJFUBpV4VpbpOmDUOvNy2L4BSr8o+5P9qZ7AH4t9CI2DUaLrOlML9u+JoGlp7OtVZ9TvR8mb99ocajkjgsxtoKhu92DpyaFlXaZOksDstE6aDVj1H4JrL00TSIfoxbm2aoBuHuTwHeHqVPldUrm21uymi7Uge5LCX43TsjGeHHCTR9qF9/Tpq1Gudbfa1j5HQ3CM7v8OA00PHnPOBrHlUtE9QYgFOoTOXsT1Tzw9kq/7uRY+w+EIuk7+EGjvNTcYs0dramUQd1KxBNu7tvdIVuTTU+0Q7Kttu7tJKBYrgTAHVNLAp1XRP6dwoikL9rFMVgk+7M7TBv5NxzIK1uzFOM7nARuYL2L5wuvvg+lttid41R8TcI9CEsqDeblJ0qN8FEurNRNWJGK6fQAItCY7WasOndY8mmIwl7/RQhS/7aMKFMhfIymbgJV+oaF7vyW4SRO4wpOgId2BWZQ+Fru0niII2+W2W0ZUSTzOadIWqy3uHKm++faaAVF3dfSXzpvAtGxjtdB4SkuPF/fINojkO90Vmr0seOWjzKbuKTeGolRK1DpqhSj1r4nuhihdfXcHlaHyBqVdV9lx4yQr7YE9qJNhUxTumrTxKUWCGQ7/m4F09P/DVoWX6KnP3v+luyxtrW3WAn3Pw7Y0OrVmvZFOQkrkSzZUFk9Z6cqThRfODDaYUx0TPzQVtza1szLPJ1wP/j2iqk+nB98+HDBMJ+kLapR1ffPDHITcf7Paxb1ebZQ1YrFG/JtT8uWF5cgHR/ts5IV4PSQ5aib5ybzRR+sdoQ6zmskKfha1OPqBTX3xVCsywiGLK7gNkhLWoSo2V3xFK+/cHJY3+zAJ3WzY4l7JijAVLhowpc89krzT50BMCHqDoJRkEYuYMj3mzeeJH4LBdKZMOFb23zD3GtJKvHWiPWNgrb9tyTUfKeCq2kgfBXUFE6a7kI03QJ9sp0EkvCzGFUBSBB5FN/O8iC3/SdOg5UNRIFW4jqVkn6Drwhuof+POkXbgZdVugOtlSg0NER9QN0iquL3uF+ar7zPvauEK3qt+ghqA0klWk9HhgOdwVtXkoKeVLJ6VMYZBj2qLVH5JOjN5Oll0JtLOUU+z6WKIiNgePIb3dkhxeF7GlxqEEcZ9PLsjG4GndblHBxMn5Opo5hDCZ5yrVSIOnWen6ySSTVDSQOPs5hOVNhv92WLSmpXdRWqUUmi81+zcqZOx2N1mpPqswZvnpS5MGK/WLPtRW46X3P5X9OWYFpCXDCr89F6Zy1BnzyTdU2o+5p/XcCuA6IMnLt0LZ9yxrv1bw1Omk6rTU2jkmCQD4m4YLt+YUmpTc8Duo1TFen9f6gfPTj/cpwf4ZEKEzp3sFNR0kZ4TLw0RwG3Cd5yxGYuMWZoI3iGSwXFbUoeVDiYUSNk0O9mOLoxnvvj+sScqa07deR++WIdLFkVM5KVf+N2raK9LXB1jiD52Z8Zt+1wk/KN3CLbgurSFAVNcR2HRM4ROPXgdVxWIE5IPcpG/T+oMlsFrZu1xqaN0jhVSsgVcfyJ3m6kSUWhrC8csY5pFOzbq+LWiEewvKZ3z3dkKc/Bk1SgnuVzbBBs8g5M2kI1FD3LIsUqa95g76ifndlF9zsmW2LftO888u3+B4PX1/Gzjm0l+k7KiJMCqp7u3M4Zrszr7LhO0xKVmzHIgZUTbvGLGmQBrdTQbrXkN/DCSvsotDBy3j07PqUJbesbbRqeABHvW7zBsUZAkeI2joBD9tbydGr4Ga2fb1i5r+eyCu+aSHcvWhMf2hP/k1beNVnlA/bs4aNv3nC3JzJ5tu12uExYH3dUqFb5xFR6+ubOsOgVK5266yrVD09/Uhdf6aP6NY5VhOt0ZLxUl4vd7RQW46pOEuWsoM84dlfKSssPGtB8I6XfZ/K2XckhRYXXilUnSOz29lB3mxzsTazSG0gInHqBoIn/NukCpRqc7No9bL441Lmxm3ajm9h8bVAlMQ1//A19AjqECmU6l3Y6MArIFtYOA+IkvyMR8DhGqRu91onp1tG2zv1fyW2TBtvUebfJx84kQJxVh3V1eQN9DFEsAZlLTlIHt8gS1cJDnmN6aXq7FbdhrAE02Tp8LSXbz9JkfNXKtqkf1MqzV+FKdrYKxR/fLoXWyaxJZHcnsHyj61Q5/WPmOUsCk+X5MT/fd75Xh7JWf8TczevGQYlfC9Hgkca03Yajn2317UM/J4pxK0f9appmucauiFYTe2RIaZaQza6eNHbFd4pM7L0pa+jES1eQPJneZNxoY4TRzXzFsrrurGZbbO632az3ZhVr+dzXNflha/LweHsy/yZyey5ubDTnHh6azdt9eUuqdbe7Q6rdkt3KtP9/yHWgeNUqY24L6LgtoMH/ApNbucXv8M7CzNOGZG7wKUd/eBPKm+LuUMuZjmdbNwCa2+voTuj2/mnzxsPWPYR2Z1ySpXZjPFAt8TtEiiJUfjdi04nfkNySUDbeW5Crfrxyyr9PQRxDGCsX0Tg2QqU5JjG4aXNyIWjn1sytrsZPdEStbAqkpdRY/rFDNzW+TkHH6kNfjdxi5TS+rEwtseMuiZSlvoKkoMTqRiz3b4Flls/jnUj6X5t+7mK37sVOBMTNr5IQc9nHMu3OuzGd4b3bFTsdbsvZChnbgqoNV0plTYugDOubbVf/HwXMnSfC0vxfcpx/KD5kF/cbXcXfb/K83o1WLz8h4o1+EY/1Pw==]==]},
{".slimeos/lib/pixelbox.lua", 11820, 2997099701, [==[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]==]},
{".slimeos/lib/apps/music.lua", 29888, 3284257849, [==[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]==]},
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
