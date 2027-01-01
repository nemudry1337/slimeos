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
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/notepad.lua", 6646, 57519331, [==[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]==]},
{".slimeos/lib/apps/settings.lua", 8237, 1865802982, [==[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]==]},
{".slimeos/lib/document.lua", 11609, 4107165918, [==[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]==]},
{".slimeos/lib/gfx.lua", 20725, 3679433701, [==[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]==]},
{".slimeos/lib/apps/slimecloud.lua", 10094, 66477483, [==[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]==]},
{".slimeos/lib/menudata.lua", 1970, 120039330, [==[hVVNbxshEP0raM9WpDRqqx72kNppFVVJrTqJqhwqYRjL1BgQsN5so/z3zsIusM1W8cHiDe/x8WaGlZpRSWj9/Cx4XVFjJFQLSbcg64oQUi2e6neLtr5YCA9HhzTKPPK2uvHVwsMTgssekLu9cGSpj6bxYKuXxbMDU3vbAA6Dxu3BSs0Oo2wz4kTwgh0EuEQY8UhgpXw50eIlWJrBcSOp1zZNHxsn0vxND8ha0g4yg2nlrZZpjQjJmiqQicThJFg+4CrCs7OzfIfONYZTD+kSnUPjyH0IlkylPRjKR94tQtyN55WYpWardfYrBWbMteA8tSklPyKcnGzfeK5ble3HpK0wEEgvSOsLYCfK/H9BFErgPZbAh2kJaANpre9hrAC4GybGXYGLdKirMB5YrrBVQRv3HayANuycuDjfbz3ha8kxe6ViiPxH4+gp5ySMD9DV1a9NUvRHLUqGN0YKVmRylQNRukpS5CYdlYKmCrmhByCXMTLDFWqnR+pX8OQ64Lj69byh2F5bmrtgjUn8HPBA9pa6/VyFYPM4KJrHZX9boaoJjUo5YeIV5CzbWKFSftcRDLQ4NXMQ+A0s10QE8cpXORchnKoyVtFYlX0dhao8P39dlo3iydL7MI5rPxaVcZp/oFh+0pZNOtTPJGTadMV7gSA9Fv040pfzdENdrqR1BFHwkAVS5NLA/kALikRsQiBmIiov519Z3YaFUpvrliwxsNXU8mzpSUCbLX1AFC39+NrSSO3/sWLxnRyX3nbkOsDh/DuhePGiljJFj1DIbgN8W1Y+pChbBfi2zIk/pWwT4NuyA04Vsm8B/iMb7XMGmKAyO7iJgfjBvEATP01NZBKoakxuK4T4VcgP5dH4Ljbv2Bp9hNzFfsafBd9YRehf]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEIIsrJ9feBbtn5t0tJT2TjbTayfSwCPb9pHZnagzotJJJzVSiPvWG7CNBXl0pXar1tYu9sY6HW1F27gkC1u+I6aPlW3Z58DMZub97Hs7YcnbQBoI2gwHPvsD838TM6FAlLutyrhmAfCJDJ1+CdpqKB7ldKlY/U/+Lw==]==]},
{".slimeos/lib/system.lua", 2175, 1037301614, [==[lVZdb+o2GP4rEdIkZzMe0IOOpmKkFko7adtNz7SLqkNO7BALY0eOIeQg+tvnj4QEul3soiTv9/M+72unQqVERAQmGCEkvJDtZWq4klEKKGQwi3kW0RmLTM5kpJnZaxmxiEl67wzz7MqQeUMjUC+ErOtE4NM5UzpaczyC42lEVdSYDnjy95rfW5e39eEdp0ooXSKjHgU3YH2IuywXbBuQx00VF5a/Kz0YDTpHiU+UGGJ/1T4RbCF4un0tGKN4hKawVHtJf2MHJvAUpsQmsqXkFk9gRYQoSME0Hvv3hcPSIkprIs/nCwaJfOiSCVKDBg04jaGrMEKT6Tl+k8ihQF0JizOydk9ML5FQhII4QFc4QZoR+o1Y4IA4+lXg2LFXQBpxGRWE6xKo2JJo7QXGg9tGB87Z6rteW02HptVcuu4rfOt9xYoL1spsV5h6pQRl+ndCL+q9Fr/K0lhnpl8tCAvDIw88vBXv2O9E+3dvKcxZuv2rrQ9iiUpyYCC+IejWLVDFKW4YvnTgltLUBQOcxh94IPe7JLTF6Wwc+ef8l/D8YfyBR1EPH+pNv11wn6tn9qz0Mt+Gf1qYS6+9bkKLzf4mqNLcsGbcMOS67X/DzGtdGrbz+cs2+ERZuX3ctPUE3+R2snsGnX616eOAFZedZ5Xbkk7VOSWCpFuYEH2T71mT2qlvPQ03gv1bbW/oe1sdSVMmzZVKZVnntHFFUqHKXqBmFAq1UZ2m2OtCsHN3zCt82pEj/gozQcr8T2m4sJeLF77xnZ2j5AKWxbZ9Phg8HI+6I1wh4U5Gu08UGxXm2o68Oz2x3Zlpe7OlYEdMjjKhlAb0J3uiYziCFbJgridXoZIZHw9o/Ckn/j95Cka2bvXdfWBHahFvQTx0BtvWfBIWuRFx5xE6O8IaF/ZFALvdvMiZJgJlXFI4aBIPYh+LjxGxC1uHX1TYu+0PZVijtBxYJvt3vA+KbrAmjBXge1P6Ad+wXOOH+cgn7HUVMrsTJ5WxlZpuenPtWrI8Te4bWxiztdlbRxsvAXf5tqer25VHfPfjw8+e20ZzbCjp2oSDhJsBfITfXavjSdzgOQY8jfQ5Kie66IddzcJu3NWl1yOqIJKJsB4LuIRPcNVw9Axf8AJVwwlcoHw4aQD7G+l5dvfFlXmZ2Y9oC2vl+ARPH9iblvPxXXz1WSaiDN9sipdD+/lxYhvmegLLGZ564WmOJ+Flhl+G4/9M83UInoZf/Jb2ltz9z9AucDsCo/esvzIp3EB3HiWs/gE=]==]},
{".slimeos/lib/vfs.lua", 9272, 2363905064, [==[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]==]},
{".slimeos/lib/wm.lua", 7575, 2180189481, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/sounds.lua", 4890, 3511426605, [==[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]==]},
{"SlimeOS.lua", 75011, 3480715894, [==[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]==]},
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
