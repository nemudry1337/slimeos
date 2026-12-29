-- SlimeOS Floppy Edition Installer
-- Installs the compressed System/Finder image on a floppy and a tiny boot loader
-- on the computer. Existing startup files are preserved as backups.

local SYSTEM_LOADER = [====[
local a,b,c=string.byte,string.char,math.floor;local d=table.concat;local e={}do local f="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"for g=1,64 do e[a(f,g)]=g-1 end end;local function h(i)i=i:gsub("[^%w%+/]","")local j,k,l={},{},0;for g=1,#i,4 do local f,m,n,o=a(i,g,g+3)local p=e[f]*262144+e[m]*4096+(n and e[n]*64 or 0)+(o and e[o]or 0)l=l+1;if o then k[l]=b(c(p/65536),c(p/256)%256,p%256)elseif n then k[l]=b(c(p/65536),c(p/256)%256)else k[l]=b(c(p/65536))end;if l==1024 then j[#j+1]=d(k,"",1,l)l=0 end end;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local q={}for g=0,32 do q[g]=2^g end;local r={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}local s={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}local t={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}local u={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}local v={16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}local w={}for g=0,255 do w[g]=b(g)end;local function x(y,l,z)z=z or 0;local A,B,C={},{},{}for D=0,15 do A[D]=0 end;for E=0,l-1 do local F=y[z+E]A[F]=A[F]+1 end;C[1]=0;for D=1,14 do C[D+1]=C[D]+A[D]end;for E=0,l-1 do local F=y[z+E]if F~=0 then B[C[F]]=E;C[F]=C[F]+1 end end;return{count=A,symbol=B}end;local G,H;local function I()if not G then local F={}for g=0,143 do F[g]=8 end;for g=144,255 do F[g]=9 end;for g=256,279 do F[g]=7 end;for g=280,287 do F[g]=8 end;G=x(F,288)local o={}for g=0,29 do o[g]=5 end;H=x(o,30)end;return G,H end;local function J(K)local L,M,N=1,0,0;local k,l={},0;local j,O,P={},"",0;local Q=8192;local function R()local S=d(k,"",1,l)j[#j+1]=S;O=O..S;P=P+l;l=0 end;local function T(U)local V=M;while N<U do local m=a(K,L)if not m then error("unexpected end of compressed data",0)end;L=L+1;V=V+m*q[N]N=N+8 end;M=c(V/q[U])N=N-U;return V%q[U]end;local function W(X)local A,B=X.count,X.symbol;local Y,Z,_=0,0,0;for D=1,15 do Y=Y+T(1)local n=A[D]if Y-n<Z then return B[_+Y-Z]end;_=_+n;Z=(Z+n)*2;Y=Y*2 end;error("invalid Huffman code",0)end;local function a0(a1,a2)while true do local E=W(a1)if E<256 then l=l+1;k[l]=w[E]if l==Q then R()end elseif E==256 then return else E=E-256;if not r[E]then error("invalid length symbol",0)end;local D=r[E]+T(s[E])local a3=W(a2)+1;if not t[a3]then error("invalid distance symbol",0)end;local a4=t[a3]+T(u[a3])if a4>P+l then error("distance too far back",0)end;for a5=1,D do l=l+1;local a6=l-a4;if a6>0 then k[l]=k[a6]else k[l]=w[a(O,P+a6)]end;if l==Q then R()end end end end end;local function a7()local a8,a9,aa=T(5)+257,T(5)+1,T(4)+4;local y={}for g=0,18 do y[g]=0 end;for g=1,aa do y[v[g]]=T(3)end;local ab=x(y,19)local ac=0;while ac<a8+a9 do local E=W(ab)if E<16 then y[ac]=E;ac=ac+1 else local ad,ae=0,0;if E==16 then ad=y[ac-1]ae=3+T(2)elseif E==17 then ae=3+T(3)else ae=11+T(7)end;for a5=1,ae do y[ac]=ad;ac=ac+1 end end end;return x(y,a8,0),x(y,a9,a8)end;local af;repeat af=T(1)local ag=T(2)if ag==0 then M,N=0,0;local D=a(K,L)+a(K,L+1)*256;L=L+4;for g=0,D-1 do l=l+1;k[l]=w[a(K,L+g)]if l==Q then R()end end;L=L+D elseif ag==1 then a0(I())elseif ag==2 then a0(a7())else error("invalid block type",0)end until af==1;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local function ah(S)local f,m=1,0;for g=1,#S do f=(f+a(S,g))%65521;m=(m+f)%65521 end;return m*65536+f end;local ai=_ENV or getfenv()local function aj(ak,al,am)local an,ao;if type(loadstring)=="function"and type(setfenv)=="function"then an,ao=loadstring(ak,"@"..al)if an then setfenv(an,am or ai)end else an,ao=load(ak,"@"..al,"t",am or ai)end;return an,ao end
local bootUI = {}
do
local logo = {
"LLLLLLLLLLLL",
"LLLLLLLLLLLL",
"LLGGGGGGGGLL",
"LLGKKGGKKGLL",
"LLGKKGGKKGLL",
"LLGGGGKKGGLL",
"LLGGGGGGGGLL",
"LLLLLLLLLLLL",
"LLLLLLLLLLLL",
}
local palette = {
["L"] = colors.lime,
["G"] = colors.green,
["K"] = colors.black,
}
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
local vol = math.max(0.4, math.min(1.5, (lv / 7) * 1.4))
for _, name in ipairs(peripheral.getNames()) do
local ok, ptype = pcall(peripheral.getType, name)
if ok and ptype == "speaker" then
pcall(peripheral.call, name, "playNote", "bass", vol, 0)
pcall(peripheral.call, name, "playNote", "harp", vol, 12)
pcall(peripheral.call, name, "playNote", "pling", vol, 16)
pcall(peripheral.call, name, "playNote", "pling", vol, 19)
pcall(peripheral.call, name, "playNote", "chime", vol * 0.85, 24)
end
end
end
local function drawLogo(ox, oy)
for cy = 0, 2 do
for cx = 0, 5 do
local fg, bg = nil, nil
local bits = {}
for py = 0, 2 do
for px = 0, 1 do
local ch = logo[cy * 3 + py + 1]:sub(cx * 2 + px + 1, cx * 2 + px + 1)
local col = palette[ch] or colors.white
if not bg then bg = col elseif col ~= bg and not fg then fg = col end
bits[#bits + 1] = col
end
end
if not fg then fg = bg end
local br = bits[6]
local z = 0
for i = 1, 5 do
if bits[i] ~= br then z = z + q[i - 1] end
end
local chOut = b(128 + z)
local other = bg == br and fg or bg
term.setCursorPos(ox + cx, oy + cy)
term.setTextColor(other)
term.setBackgroundColor(br)
term.write(chOut)
end
end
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
cardW = math.min(termW - 4, 38)
cardH = math.min(termH - 3, 12)
cardX = math.max(2, c((termW - cardW) / 2) + 1)
cardY = math.max(2, c((termH - cardH) / 2))
drawnBg = true
fillRect(1, 1, termW, termH, colors.lightGray, colors.gray, " ")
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
if cardH >= 10 then
drawLogo(cardX + c((cardW - 6) / 2), cardY + 2)
end
local title = "Welcome to SlimeOS"
local ty = cardY + (cardH >= 10 and 6 or 3)
term.setCursorPos(cardX + math.max(1, c((cardW - #title) / 2)), ty)
term.setTextColor(colors.black)
term.setBackgroundColor(colors.white)
term.write(title)
end
local barW = math.max(10, cardW - 6)
local barX = cardX + c((cardW - barW) / 2)
local barY = cardY + cardH - 3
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
local stPad = st .. string.rep(" ", math.max(0, (cardW - 2) - #st))
term.setCursorPos(cardX + 1, barY + 1)
term.setBackgroundColor(colors.white)
term.setTextColor(colors.gray)
local leftPad = c(((cardW - 2) - #st) / 2)
term.write(string.rep(" ", leftPad) .. st .. string.rep(" ", math.max(0, (cardW - 2) - leftPad - #st)))
if extCount and extCount > 0 and termH >= cardY + cardH + 2 then
local shown = math.min(#exts, extCount)
for i = 1, shown do
local ex = 2 + (i - 1) * 3
if ex + 1 < termW then
term.setCursorPos(ex, termH - 1)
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
local totalLibs=aF
local function aG(aD)if not aD or type(aD[4])~="string"then return nil,"Missing packed system component"end;local aH=aD[4]aD[4]=nil;local ak=J(h(aH))aH=nil;if#ak~=aD[2]or ah(ak)~=aD[3]then return nil,"Checksum mismatch: "..aD[1]end;return ak end
local aI=ai.loadfile or as;local aJ
aJ=function(aK,aL,am)
local aM=tostring(aK):gsub("^/+","")
local aN=aM:find("%.slimeos/lib/")
local aO=aN and aM:sub(aN)or nil
local aD=aO and aE[aO]
if aD and aD[4]then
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
ai.loadfile=aI;ax=nil;aE=nil;aJ=nil
if type(collectgarbage)=="function"then collectgarbage("collect")end
end
return an
end
return as(aK,aL,am)
end
local aQ=aE["SlimeOS.lua"]local aR,aS=aG(aQ)if not aR then error(aS,0)end;local aT,aU=aj(aR,aq,ai)aR=nil;aE["SlimeOS.lua"]=nil;if not aT then error(aU,0)end;ai.loadfile=aJ;local aV,aW=xpcall(aT,debug.traceback)ai.loadfile=aI;if not aV then error(aW,0)end
]====]

local SYSTEM_PACK = [====[
-- SlimeOS System Release 2.0 build 48
return {
{".slimeos/lib/apps/calculator.lua", 6828, 235843958, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 924, 1106785695, [==[fVLNkpwgEH4VirlgTcvG2ZtT7CV7ywPsIckBFQcigiLqJKm8e1CY7NRWdqu0RD66v59G25prxKGCGhoQ0DJKqd4329nUXlmDLiRTLWppre0kvijTEFxrNVSWuwZnXgqDnPCzM0iY5hyLJeu5l7RXhjR0zU/weMoiou4RmT9C8SkLvZ3gXryE5nYlv7vwZXck4JXXguHPrzvX2KbV1jqyc8js4ZQdC/j5BpG5SsjKJEimwIlJ/eJV6NhyPQmw5tnxld0Mkx/QJbGaCfpPxjmkYKxHGv3fcw+GdeWqGi9JBl0phbpIv4enqR0Yw15cPd6LY4Vl3k7eKXMhmm4gsi6cNbwXYYVxUjHAyAoozm1AXVgdLGpsajExW05zRRy4jWgKLN9M5NjKhmC7QCK4RAEdn3r0FjK7r+HJRKQKg+j23a7cFJERBpigttq6iVaa193tZ5XKi2xk43FvE9+NKSrzadD8Sgq4H0mf13Egyd783kGTV/kpHe3KSvmeD8TDDPyrpmp6Vg5x0+DW6kY4HAJrbI2/f6A18i33qb9mrdrDcstnYcueatKTpAUxGaU4PHf5vGvysCTpMB+rkPXygbAU359tcU4X6/IX]==]},
{".slimeos/lib/apps/clock.lua", 5228, 2599855881, [==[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]==]},
{".slimeos/lib/apps/notepad.lua", 5522, 825117381, [==[nVgLb9rKEv4rllEl+3rtG9O06gksEk2a9PSZ3vSRU4qiDSyxwdjEayAQ5b+f2Yft9SPpuUcqhX3Nzjc7881MomRCIoOgazRBU0TRDHueF4nJG3y/ovE0jG+GGY7DCKnRBdlQMU7pJNnQdHdObijjMw+zdTzJwiQ2brxtSlZWgEJbCpujBYrw/QMyTeT3ZklqLLGPOoExTQy5I8bBEVtfW0u0tMMZDLH5KzaTtLMY4NDIAhob81Fn7vhjfM9whDJ6l+HFQ7lVbFlg04zw0vENGjEKw7gHQwM0zycWnhfLcTzttUlMabZO4TKxQUMUkV2yzqxEIVrhxGMZyWhPjm/xkmSBtyR3lo8SL3APc+hYWWPlrbilRvJ7nKRgi+LMIZzZus9tdSjVpXXm7q3j27liaAaismRlgBVT5KPURrcobagbxvTzzJojZnNzZ7gzh72uzy0ORmMDPB9lY49J0yrZWWEZNeHXxU4IrFgrpeYad9pg2Y6fC+C6ijNc2zVosLZrElO6oSQq7DpHG3SLG+bOsAYpV0O9gM0dJutvJJQNzsRb87nBxrkFyPk8N6MApA5yK+JNHeIqYUOQjbbo7mmddmDCmbVx7tznsEE+WBhbYGhxrW2PlRF2HnNm1tb10QHq7DzuaHUrMBoVVt2jIV7xmSESX6973MuTzNhzI/IfQ/5jj/Gw8noQggIL7N4P1BKXNUR7Mf/bN+ObZ9ZevBJ42VD84NIeu0kN4VzdiFMa0YxecFTotYYrR1rBJ+gEPiVO/bIZ4ZFbAghwi/q1KUUmPtrDO3ieHA1t5Yt4n9/0Wt4EagCrWbaGKUvXtA4qjBlNuWscN0igipgftp/QVi6d4DKeHtP/ROh/nEM4KSCcOJ3jXq63FkU1lZdA0aDwm0dYa9706icUZrhOAPqTtgQq0yIlG8vfp5i5EBBKgTPM+Fu8wXhBd8yL6CyTT3KGhbdrNMjAFCqw8+1peBMU+4flfh6FgQNHnMaRIFnS/ASoYVSXRybYzxyX646K19o+b72SQgTL+LlAQOn6QKpOocYpsLeclFHPXfkM+0VG0kROk21cCu135ppUp02qU5PKIZeprhE9ueec9dqDT3OiJ2Jgm6RToMegeNu32Bw921798ruv3F/dFy/GZukaDLHeNggjCoTkGwRUk24MUSki8wgQTQLrrQ1JaY9hRtwmT6iYRcPKLmAzxeGPc88sWrPgXFYr1p+2CnUg9ryceYRe1MY/haIJ8yYAZGHZrnay7z9JTe9wsZeXST3tJJYmrhVR/M53UuS7dvqRggt07y2Oh3qzZLJmlgn60hWZmrauVXnsA+aPqpVpECL3UHa0/Xso7FQ9ISRLcR/xFBbJ9Cu5jqhFuCYf5Xpe0b3i5cWH0XKMP8J/nDlUQdGG5ZOlXOgzOgfJ2zTMqBKNPnDhn6XwmkZYZB9u+PrCB90xQGjbpV84W5avUj5z9W0+tZ39nyBqEUVIlGCoNZLyjxBBvQmYLKM/whgC3LpfwDcu3g1lYRZRbH6CsXHOJ+7wS7TDh2iLnx+iAPtQ31EW7rlZMHcKJOgbanNADAZfSeCI5wH85QEl8UlKtjhXGaj/An1tkP/FEecN4FSgyCwFzOBPKUSZZY76Y4Mb03g2/e8rYzQYm0imARtNkihJmXcdkckiH0ScgM9SsrOVyG4XZJqj4yiFk//ohI+6yDJd0z5K6cq6ONqG0yywbLtxIJ8Aesj+QXZ9pGhrZqxvjaz2Xc9h3+zcuW/LbuUH3jhL1++V6e3HGBx2Jx22ROYskcwfrbaQSHiBpUfZpZ53ijv+wpecLCQrXkJug4+tdT6wrohR7v+JrsoeYg9aMLssUYfAv3/xi3/28ZV+NzlQlcfPcvMVuhQV9tXgUm6FTeTA8DzT4NGdO9NPntUdiZkcVCBWwNta6vsqqHYizf89ZCF4uZj6gfF3Xa9T/E2K7+XdojSP0PUUneYto7RFjKuqnQql4t/pVH4gjI6jcLLQ4wjaAUT8RijBxXcY+0Xi3g6wzHTbPn6e81clI4niULorVpW427WfvQJwnGCUabicw1yQ//K3kuRXi5RuN5fSfZlXu9Va0zQlsRU1cP48dwOAwA8Tv4BYVoLNPol0NT59IkBB9ArikmXCyOcYM3lL17W0+a+QrFyf/mH3sXXtTUlGoERag4eI1YsVpVNe8R14L2wFqzwqcqse8FrZArcPB/ui8C/5GxXtARryqoKnmPYNUNcgVpZaOhhUUYMh0u39RgakCO6l0DnQCSQkzQeBym9qLtjmfzxryzuM9jKA8P70FqU6G/Ln7cvX3eQF7Eo2xK5fOkDXuZV7+mllT4Vr6t7QRKoAXUzSJIp0SCT/M4nQEf6rKKn36bzTJof/6Yq/eOQxmjBaSuOY6iUB1ARCbag1VMnQjKDS4O/pTleu2TVp5fo18AZbkQktQl9WT40+UAsbveODAyeDSlD9X43tCXBGS1fo+kW11dIcVorLWvch1P6XWJ6O9ZM+tCbt1FNtcxUa3rT9Kww0zmjKOSGfiNdLKKreiGlFoEUPzzNno9FRY61vhtkHm3pbUb6xEbRc4HcBSXU/iW1NbtwQ2nRLqcwXq8CZ34ve/w0=]==]},
{".slimeos/lib/apps/scrapbook.lua", 3175, 224274134, [==[pVZtb5s6FP4rFtEkuDgsJNpWtXWmNn1bu63T3a72ocmVSDDBC7GpcUqyqvvt99gGQtq9aTcfCJjnPM/xeTOZmEUZivAUz3CMKQmCIDNLCeEsO6juV3ymmOBo7nosQXGQiNmqcJ1iJqN8KsTC8VRKOZJUrSRHlMeVYUqcj6O/jz4cX19fjfmYX3OKZhnLc8bnKKcS5dGc4jFf0FyhKVUlBZaCFgWIFYG2uDmcoJvhBCHDrOEFLPofokLRCeK0NGsokWI55qj+jUBjKiIZA3Yk8g1wjFYKric0mxgLePF6YsEqZQWar1hMteBpzBRaUr5CpZCLAikhwJHPKaXZ83/y5yei5PsINi6yLHDsLhlJkJBoGkgaxZ+iaUbdyBPyPn14FL4vrmdXFjgj06CUTNEKj5mO7AKZOJrYI5oVsDHCTDyr0IKheQRsYrHAuY13o7R0ORaVWE7uHxLw7xYx7vIgcMbc8fbny0jNUtdxb/4d88lfnl6MBWJJ5/aQCMud33RyP5yQW+uLpZPEcTRdAXTotuF59tE3BBakSHFQpiyjHTUUyPAi+Q0sd3jlgSbT7tcrar9YTd0QfFfVvfBDr9qxJDWBJMq4BN5KP/Q7qnFZEgk7RE4QWMSOltKxQ2092axUAc5b1bsi9yxekw4b9lAEsFBnuYdFkpAehtQtC8JwEd1R8gWnNMtJEoHiQ5OEVRDFsXtXpaEkEKk0WEZr2N8qAGZP6dwHjBdUKpfhEitRKAm9AUaegQAQ5OBq+Evcw0bDONnSiWlmOpPdGKuJCYVll3Qp7iiwW0lz3W6JulYmxB3m6d0dGEHSa+LSUpkLdw0qxtgoWDJL4a+7ofesw/zQmO343fb6UaFuXK+KvMVqr5xz3YwOuGOYIZ/PIZ8d2whxMIM2U/Qz47Eo3fsF/JPWJMKKqYzC3NmurMke3pABLsngJU5J2MdLxj+TQU//X8DLQgEhWWHBT2RUkto59ys+qpJ3jEfkaL9ksUpdDx/tp5TNU1W38wmBbRztJyzLILchBjSGGsQzkQlZBNMsmi3qB+gKRXfB4Q/BmVY5l9EGDBRdK2PgwEz8TfgLgJ/8HvSl3zkx5MPfJT/u9o3B618a2CjdkW2KUap7qSn3um6FdD6lFDW5QzCZ6TJXG3MW6EmOCrGkSOtjW4NwnMwW2yMhcCq1U7J07/AxFKV9PiOj7qCqbl31ujyhAOqW7OHOaffM8/RkOychPkPNLLsgpzfnvrGYQI9dWN1tQvxzfPGTVNeNBKaGo26eOoq4j53xoPezammb+2eHndNHDKF/pjnCX3E0Po+6IXadLhwDkubusfckZbu2Ng5vCBeq1abNtPlmPhW25FATVTbAoWBOVXMcf9IIT9u2HdWlUD3PW9pPi79nuM2B7uA36I95Xlke+CL4PzT9gaHRnxR/RAMZgYkz0vXbHjmX+Ko1dL4GJbTZ1yDt9nUJXBES2uRbyFvS2ZjJfzkk0I/1WDZTd5ut7VA3Zya6PCSDGgpDHXqkfjEkL/23ZiuA2YPbLSq0lWyB4Meo7ce7H9UGBEEXhxXda5tw8r3aACCvRfXpyT37gVMLv7PODUnYq90MX1STICge073znpi9qs364U/MqiNVaz8i6A8agle1ow3Wtjqymf1oPhLbqX3v2US0po7t6fdVMVzRTRuvT1u0JmRBN1A4NFHfTVoNkLqydhO2C1jl9dvvOfGUEM5X3rawvob2u6o6tbcHe7Wg5Mo8P3itxfl/]==]},
{".slimeos/lib/apps/settings.lua", 7729, 2572775241, [==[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]==]},
{".slimeos/lib/apps/slimepaint.lua", 25471, 1471977652, [==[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]==]},
{".slimeos/lib/document.lua", 11567, 2337690180, [==[rRqLctNI8ldUdl2VhcciDs8lmdyFGEhIYgJ5wQYu1bblWLEs2ZIcJ7Dw7dc9D2lGlgPs3lVxsWZ6evr9mg3jPoQOsB7rswHz2ZBdcc/zQrE8nEf9LIgjZ9QI2LV7zSeQjbwJ3Dba7NqJE6ftSsAx//Zd/grZhLdZe0N+ReaJeuCFQeSnbuD150kaJwf4xYeNLI7mk56fNMx1l7CzNovUDTHP4jRLguiqodBcmOBf4qRWyxHvxGEVXlzWaOtxs+0O8WOK1EbOIHbkNbPla6YSt9xPeH3cbG8EQ4TktVo28iNnfEFrX/g3gudTlmaQZIg2828zhPnuh6nv0F0pLtZnKDm8rvpQKg/NXqTzXiNlafO61Xa/+9HAwX9065Rzk21HECBJy6Ssh2EcJw2TZ0Tx8Nptap3MLZ2MWwlKIiNxoVjmbsiTZtZqb0xwxcTRwEX3wTXCXLuansTP5gnyz1DpYqFkNTeNhRJbwBcecpj5CuTWpGHhLVrrCvDO3hjlG1/NjduWNrxtc/lOWyMRxMlmv6qVlwXYGvG8rdZ3+LqiqGNC3OXXvuIdBfCa75ACOltrUujBsD7e2nYAZbGt116h0AwldB5sP6yPXZRZxy3E88a8qdN65SLWl4iBML3RmPC2poEp8NJ+Eofhw5cP3jTXvCclFXybxkl2zm8Z/d3ld8KKzvlXdhP4i12+zZJ4kfIxk+r8EC94qH5/5BOGlBwL7PwlyxLoj4+FLe7IjwM/uspGvMOyEXqT3HotP9TWq+8Fc7v8W+L34xs/ucOQ8D03hV2PSGoErrKZDHqh7/XjqA+Z9jQMKN/QXVjtc1QT8jJOE8C74TD1EZpNlXL2eHuD/Oot+tW01Sa32uN7zXruum+l6zbbprnuOSXcqR/64jeSJxHv85xeVE6gILbDUCpHIULv2Veo5bEDdsiNoIOntl1mL7wkhFGcOQcUPunHoYUzCkLt6gdbaovQHrIDsX5gW9gBGRdR4R7aG4f5BmI63OQHlbeoT7xgWSbZjjCQbRJ4d1kuXfu+nMsuRlhxr76/pCo2cwJ0nikESar15Obh9x2pb0bcdzf5O0foluu8ofzOTB5vN+yQ323tNUV4n+HNijvibI+/U5oyjzPzMB6rEMKJ4Jbtu/tFYth3hFW9uKIgXfucoLlKm81X1Lfk6QgdgVgnxhv7nqdAUXj9UaPWuPjv5+jLA5cWUQxHF/UjSgszZQX1I85VSEA8lEwED0Ie/KhMcOJPQ+j7SDCqlL1f1tr7gov3v8fFB74vklKbHWDw9bz3nicXDl1TUB9cw1v4EDD1bUhPYNL+Odoew38bZRs7aNbfl71+Gqe4t2DH7GRFIjnlRZI5W2GSJyLpk0GeeiIgKvhzfupRYLzIwysZ3JrbPPuinPTc9Jp6LkXL6T8uVwzn4q9ZNnxaQdqxQZqI2bnD/Iknzj1RFTQ/tYRNfyxsuhQQ5YVu88/Wkg0v4mTwAaIrv9qN0cL2cwtTyLusa/B3aZPelY6tMMEar138a3H5ub3+vPV5/cmTLzUlOmkcl+zSfSEtHdZcynCXW22R6dQ+cob/DBhByCW/VJzcg201ydBmsM4RemMxCkIfv61LoY230v8ZyND1oM1pUeBR59Y36/vmwfUmYW6WD65zWjQjKki4qqIIHqFBw2OdBxZkcwtvHESDH7w2iPvziR9ll/4gyNB+TB6FM5lcPjFsH55qxzBNecNeW2GESIywe7bG4ImXVwPa1mwcPzg8rWTrGdLy2zwViMqObXF3xpGwvHjREM+55bdkK2ebHJ5LY8btM9ImCo02tuB5E5EI/zcA8iUZV3M5wfOyNKp4/qMB4ALwYYqlzKSHPtio1RiADK0U9KHHoG9kvKmfBNORn0DoXflZFyZ+2nCL/AcDBtgN4M+wBHpyN/URFYkYBsImERCFmwQ3fs3oAmDI4EphGATp2BtB2oEM9NmhPHtldg4wYhCYZ/C+w3geZUdoLfrgSBzMkIwGBC5eLYNeTaALfuhmCBGVpCFqKACVPeoQoP9wDgFmwocW5deUG0iL4hJNyF6HLtMytw6M0Y9KZO91NL1jpeVrDo+dUscCAYNrUoxaL/9bUnT4d4xbOCyrdWNHQzkBFrlTP/JqVYYvSs0Jyd1SDtHK0dQCb4rqELyhuDUkEhN4xP0ekkN1ndDHNQHIVaeCpNdhPJ3e4eIEK/UB4VCVw8Bz9qLUTwQFTorm6RAWJ4vx48YXdJshaMKrCnmzboCIQcyvvEUSZP5rjKqKDwYTLVGIKmiEmJzoBKnIhdeP5+FAnOj5ghykdmfk98fOYuQjhkQQLehFOQ/nMi4kPgxacRTeSaGTWJLsTpcmJHLdsOz7d5KQ3Xzpwtr9wnXhvPCyIAt9FPIQWSI31qaVJXO/0oSmFPZn/zzsF/YCxrACZr9XzkHCIOV270OWlRQS0KWkABWkK9ERi7kEag+cmucZchCJoFoYU2t2oW0o40YZrhfn3B6/qOUbBgsOcxVLgGYSTH1Cplm7VQU33FHFDbOlkttr6XIbbi/qcEsFNwKrihtuN3lb9xqaBg43ntdA8LYs6zwPFlbvUYcbbDwLgKZMPWUUAkD2rOsYC29l1yqdKBCelzvRtPmW6pRb7GKN5EPFhiD6y4pDAilWHw6RaI/a1GaJ7vW8M/qH6i1s/WsDtl3YLmeCbWmjygVw078N0iwlYJQIfgdpJ0joU4ZuD0LirdZR7oEWTAFB2izGrTwyRJQ/scZNHInRq7lLBQa85L43xBNpY8nfmCa9ATv6JOyouoeiFearbcIlfOSlFa7w0wqIua12iH2K9sgQqyWCb+iorDTh0PEoNGGb1HBJLPjdD+PUb7jCbqqYP41I5RSM6SRiwjCnWali2eo8YVLVeiay+Uz+/Qv9J1oucmcw+4o4VGUMaU0tv2bwhhJWsbKL4sPb/4OmVESsN2QNQZT5SQRhHpf2uBF9YZc6MdjTDTDsGdwtUJ99FETmn2MUjReNbxRNl4Mpk5bcwMOYG8mgtQe/Yrf8Cbvjj9hCzeRQTo/X2cBbtB67bFQsth/j4ogW8euct5/T313+nCV+GnwlrQi3YcJi+DdhMqh1kaI5CkSmYg5vmJFOOOwy7VcciVFNPVNF6BozXLfNzEmFdFTYExn/O4ujToJxsTDitwz2GRzkPTO8XWqa4a1rlLtWIY2V76lR+K5OGGRbZzxvq4spet5Za7yypT4365oZPxdNqIrlqv8VTnIgihhRGiTiZ9/rA1r3WZAG5AC0VGDmeFneG1iV02Fphq37adFNy9uxFp3xxkwnlEMx26j9hYYq1+DQdUsUkgXC/gvRQLfZGZuxfhzGSer1MGGO9Qd2kJlvplRFU5ev6N0VcS09pod3HLpNRaZeO2Lwvhgfk06wH8+tlNL0O3Hn0Sa8t64VHTEctRAl/nyPf3MegJgwdCFgXYsPi0MjGf3S7AM+cC14xU2rvcXrHzVPx6skgiBkNOJrMx8Civr2g/yTYLt3LH+mW/jL5PiE5yomNHCyyZUGVQjW7J8g+zWndj/DSx2CPn7qidk7WlTtv7VKSwiDq1H2JoE74S97nLzLmKzLCkARfcrVnpizN/e0jLABPt2ivXwGL7k+3TTXmupDIl4iEU4ZnIkYWKcQ+NfPyFXzF3l8d4uv24LTaNU+q938AkKSHcarnTDoj62AdcxOGEj3P/+h66+KKcGKUDZ0jikOCIr0+4xzwjUieER3lOZ86OtqOnCiz+7eA94swLcsNQlVnGxamrNUXBBUocOTe1QoD/oeoJhufPVI820RRJxCPJY6Rra7q7GrBHr8pGXiMx90TAKttx2LWOtpx6LGeCgy8oN83lR2+tF8jlNpAcVcLc+GzTpJowUfaRM+uuVHRmWMx1tcjvKOC3cWUtTrws2NKY8kjKKuHCZLU9Oh6ROPUyq7+uPGTwfXXdaV/WIIaSYM+ChOOe9KT/zUahg7JwF2znHSavt/uJu80fMGkIE3iOeYvgTA8dSXjTc95ulewzwtZiHFs1J5kEuvOlsHuksxyUTopdn6oZSm6kcM8ln51i6DT0vHuzLnPSNP84XQj4Wk0AqdwqexBrkqu/TPKhB0ic1fdNEtS60rPTQPFUsqX6FfVGw1w8iSsnarsPpTW7NmySYB9+VZKvCsg5ciuF1yPvbvMCr6w2wnS8SxfDGhULm0SqDHo2CYLcMuLxPwdlgBSov3zxVKOvr1bn1W2az31pSY1WdbdpY/mz+gNzVyynsYltIp9H2LnwEewuJqxaQCC4+yPiFxp8wgvfz4t1HmAGmXza00vjJZPnUtFknRfHIEg1dL69ikq2Z2Ko2gWBeZ2MH/UTKm9svqqvOLde5YeoUuW5N17yie+HqUY8si9yjbPMzTF9Tk1b5UHjdfwfIY/atvfr+nBBXye6r/LJMteM4lkW3lM5uiU6IBkT43LQPIkUh5HHLPf10k5yRLdEjxFYRs8vqsipRmQcrmPU/a06ZNUfWl82l+468xVjQJGbufSbfqPuyvo+LG36H/H15cGHJJKDacabKWPmfNJVhvClf+6dSsD3rrZuEicpN6KrZ4M2Cmrd66+3f5rKCnkwv4b1CEt9aLCeD/j7Ai/Fb5WT7YnBXz2HU375wzt+yKG6WwmluuYvlREQBacox6v6/2HglbK47w3iMH79+Qo1H5vFGMRt38+ioDFzllhRtXcdo2OEXRlVlbcpECh+cV/21hU42Lqyk28VbQfH8aMiX72KZcrT7hhqpy+nqPN1aMltus96Q8US4Fq7KKrYT3E2nKZLjSfpqPLeRUUBQ1jJEnrDk21jTVg+z8lC4/ZXVbNBy9tu5VR5BYlVzv6XJZ23tajEJ6T/M5Ny7rh9HyzBx37fLHGipP1UV/5/GknEdXSxwpXS3ueu/pxq/JUrUGJQ5Fmx+nvik7UePpulmgtsz0Gb0VQqgAxUvfs6Unufy89TKXrwpeN/Lx+THc+M6rJBGD4Hz2HLvmUOe7a75qLMy2c5fBIwZIV8gAq5ev/wM=]==]},
{".slimeos/lib/gfx.lua", 16723, 2000598442, [==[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]==]},
{".slimeos/lib/menudata.lua", 1744, 1474516779, [==[hVVda9swFP0rws8m0JVt7MEPWdKOMOgCbsvYw0C2b4gWRRKWHNcL+e+7lqyPrC7NQ9C59xx9HN0rc1lTTmhxPrOmyKhSHLKc0wp4kRFCsvyl+JD3xW3ODBw10mhtkFfJzmS5gRcEyxGQxz2QeyYaaBeLRXbJzxpUYdoOcGg1NZf1wWtWFoQU5XXI4Ljj1Mg2pqUwreSB4SDZUgE8kBo4sRq0J60dnPZiGXrQnWqoAc8pB42HIk82mDKFNKBo43kPCHG1Js5Ut1RVUobjlCFwuSBptHLHUifvEVkzP6KZn67NlAqEn+iHHQuARk8JvyY0LDh+Z8cTSycmCOjdutPGobcrBy7mx6Wv+JLjnV0ppsgbGk1P0UE7PsBQZL/LoBi3mlxf0ynO6sT3dQw46TpIkRt0TOykl3wDQzYWO8Vm3iTVmYrGKttiXX61eCKblur9G8WpISlOHT3rWZzf0ijnV0yyHAMzbNUyEe5s68BEc6mZjcAfqOM9O+COfBf9teFQaa4yfKWNtWEr7ebmdal1ogmWPtmxm/tXctsnaGcdig2/6sKmfgZhLdWQdCyC0K7j2NFX83RFdayOrQNO8BwFnMXSwJpHC5KLKG3A3YRTLucOofeytxN5GWKywkAladtES08M+mjpMyJn6efXljrq+I8Viy+Vn7oayMbCaf87+zaGE6QyQY+QyB4sfF+WPmUoW1v4vkyzv6mstPB92QFTiey7hf/JvH1aQc0ojw6WLuA+J7do4pdrE2sOVHQqthVCfJfj43dUZnDN61tjjJBH18/4a8F0rSD0Hw==]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEGK+OvPiC8+i/XOTjpbS3slmeu1EGnhk2z4yuxN1RlQ66aRGCnHfegO2sSCPrtRu1draxd5Yp6OtaBuXZGHLd8T0sbIt+xyY2cy8n31vJyx5G0gDQZvhwGd/YP5vYiYUiHK3VRnXLAA+kaHTL0FbDcWjnC4Vq//J/wU=]==]},
{".slimeos/lib/system.lua", 2159, 1185149454, [==[lVbbbuM2EP0VwUABaktzbWeNLRDTQGLnUqDbl2zRhyA1KJGyCNOkQNG3NZxv3yElWbLTPvQhljjXM2dmqCiTMhUxnFBCiAqHbKNTJ42OUsSxwFkss4hPRORyoSMr3MbqSERC81uvmGYXiiwo6gMPhyrqIlH0eMqMjRaSDvBwHHET1aotHf2zkLdg8rrYvtHUKGNL4sy9kg4ttnEb5YxtifK4zuLd8jdje4Nea6jpkTPH4NdsEiVmSqarl0IITgdkjEuz0fwPsRWKjnHKIBCk0is6wjumVMEKYekwvM88lgZRemD6dDpj0CS4zoViB1SjQcch9hkGZDQ+xa+aeBSkTQE4I9AHYjqBlGEcxRV0QxNiBePfGQBHzNNvKo49ewXmkdRRwaQtkYmBRNAXlPauC+15Y5C3tTaSFk0jOVfdFYTSG4FYF+7waBQX9hvjohFvrPpdlw6shX2BpJA2IK3qfi3eaJiB5u8WKMtFuvq7yYdiTUq2FSi+IuTarKJGclozekbsh9AdCoEkj99pT2/WSVWG5JNhFJ7T36rnL8N3Oog6+Ein281Ah1gddWChE/na/cOAnGvtVFOVWM9rQnZWOlG3F1exrutfCvdyKJ1Yh/hl43zkolzdL5t8Si5z6ORGYC9/XHZx4J3UreUuh5Re1BoliqUrnDB7Fe/JsoMXX1s66ZT4t9xB0bUGGUtTod2FyGRZa7T0SVJlyo6jFRwrszStpNjYQolTu9Y7elyzPf2KM8XK/C/tpILLJBy+yzX0UUuFy2LVPO8c7Q8H7cruiPKb0MwTp85UfW1a3m5LDDMzbm6yFK2Zy0mmjLGI/wobHOMB3hEAc9m5HSmFC/6Ixx9i0v8TpxBs5Uff7z+0FBCvUNz3CihrOqoGuT7S1qKqbI8PtIAXhWC6ZZELyxTJpOa4VwfuxcGX7iMGA3uofkkBd9mfxolaCBwAk907PThFV1gTIQr0o059R69YPtC76SAE7FRVRfYbp42DTHU1nb62JQFPo9taV7UZdHDrWBdOyF+2zXa1s3JPbz7dfQ7c1pJ9TUlbJu4l0vXwPf7hSx2O4hrPvsJTnz565cwWXbeLXsDEXVx6HaIKpoWqxmOG5/gBP9YcPeFnOiO7/gjPSN4f1YDDjfQ0ufni0zxP4KPZwHr0fKKHdxpU8+nwJr74DDNVVt9oTud9+Nz4Y+Pma0LzCR2Hw8OUjqqXCX3uD/8zzNc+euh/CVPaGXL/P0IzwE0LnN2I7sikeIn9PsKV9BM=]==]},
{".slimeos/lib/vfs.lua", 7769, 1978947670, [==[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]==]},
{".slimeos/lib/wm.lua", 6263, 462243492, [==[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]==]},
{".slimeos/lib/drivers.lua", 5074, 1193424777, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 7980, 3092037198, [==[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]==]},
{"SlimeOS.lua", 51092, 3130076245, [==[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]==]},
{".slimeos/lib/apps/installer.lua", 9923, 2254416502, [==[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]==]}
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 12322, 1467620655, [==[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]==]},
{".slimeos/lib/finderutil.lua", 3871, 2700211355, [==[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]==]}
}
]====]

local IMAGEWRITER = [====[
--builtin:imagewriter
local a={}function a.text(b,c,d)if not b.newPage()then return false,"The printer is out of paper or ink."end;b.setPageTitle(c)local e,f=b.getPageSize()local g,h=1,1;for i in(d.."\n"):gmatch("([^\r\n]*)\r?\n")do local j={}if i==""then j[1]=""end;for k=1,#i,e do j[#j+1]=i:sub(k,k+e-1)end;for l,m in ipairs(j)do if g>f then b.endPage()if not b.newPage()then return false,"Out of paper or ink after "..h.." page(s)."end;h=h+1;b.setPageTitle(c.." ("..h..")")g=1 end;b.setCursorPos(1,g)b.write(m)g=g+1 end end;b.endPage()return true end;function a.image(b,c,n,o,p)if not b.newPage()then return false,"Printer needs paper and ink"end;local e,f=b.getPageSize()local u=string.char(127)b.setPageTitle(c)local sc=math.max(1,o/e,p/f)local dw=math.max(1,math.min(e,math.floor(o/sc)))local dh=math.max(1,math.min(f,math.floor(p/sc)))local ox=math.floor((e-dw)/2)local oy=math.floor((f-dh)/2)for gy=1,dh do local y0=math.floor((gy-1)*sc)+1;local y1=math.min(p,math.max(y0,math.floor(gy*sc)))local z={}for gx=1,dw do local x0=math.floor((gx-1)*sc)+1;local x1=math.min(o,math.max(x0,math.floor(gx*sc)))local hit=false;for py=y0,y1 do local row=n[py]if row then for px=x0,x1 do local v=row[px]if v and v~=colors.white then hit=true;break end end end;if hit then break end end;z[gx]=hit and u or" "end;b.setCursorPos(ox+1,oy+gy)b.write(table.concat(z))end;if not b.endPage()then return false,"Could not finish print page 1"end;return true,"Printed 1 page(s)"end;return a
]====]

local UPDATER = [====[
local a="https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/"local b=".slimeos/update"local c,d,e=b.."/new",b.."/previous",b.."/journal"local f={{"Finder","System Folder/Finder"},{"Imagewriter","System Folder/Imagewriter"},{"Updater","System Folder/System Update"},{"System","System Folder/System"},{"Loader","SlimeOS.lua"}}local g=...local h=fs.combine("",type(g)=="string"and g or fs.getDir(fs.getDir(shell.getRunningProgram())))if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))then for _,sn in ipairs(peripheral.getNames())do local okT,tp=pcall(peripheral.getType,sn)if okT and tp=="drive"then local okD,hd=pcall(disk.hasData,sn)if okD and hd then local okM,mp=pcall(disk.getMountPath,sn)if okM and type(mp)=="string"and mp~=""then if fs.exists(fs.combine(mp,"SlimeOS.lua"))or fs.exists(fs.combine(mp,"System Folder/System"))or fs.exists(fs.combine(mp,".slimeos/System.pack.lua"))then h=fs.combine("",mp)break end end end end end end;if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))and(fs.exists("SlimeOS.lua")or fs.exists("System Folder/System"))then h=""end;local function i(j)local k,l=1,0;for m=1,#j do k=(k+j:byte(m))%65521;l=(l+k)%65521 end;return l*65536+k end;local function n(o)if not fs.exists(o)or fs.isDir(o)then return nil end;local p=fs.open(o,"rb")if not p then return nil end;local q=p.readAll()p.close()return q end;local function r(o,q)local s=fs.getDir(o)if s~=""and not fs.exists(s)then fs.makeDir(s)end;local p,t=fs.open(o,"wb")if not p then error("Cannot write "..o..": "..tostring(t),0)end;p.write(q)p.close()end;local function u(o,v,w)local x=n(o)return x~=nil and#x==v and i(x)==w end;local function y(z)print(z)end;local function A(o)local B=fs.getFreeSpace(o)return type(B)=="number"and B or math.huge end;local function C(D)write(D.." (y/n) ")while true do local E,F=os.pullEvent("char")F=F:lower()if F=="y"or F=="n"then print(F)return F=="y"end end end;local function G()print("")print("Press any key...")os.pullEvent("key")end;local function H()local p=fs.open(fs.combine(h,"System Folder/System"),"r")if not p then return 0,"unknown"end;local I=p.readLine()or""p.close()local J,K=I:match("^%-%- SlimeOS System (.-) build (%d+)$")if K then return tonumber(K),J end;return 0,"earlier version"end;local function L()local z=n(e)if not z then return true end;local M={}for E,B in ipairs(f)do local N=z:match("\n"..B[1].." (%d)")or z:match("^"..B[1].." (%d)")local O=fs.combine(h,B[2])local P,t=pcall(function()if N=="1"then local Q=d.."/"..B[1]if fs.exists(Q)then if fs.exists(O)then fs.delete(O)end;fs.copy(Q,O)if fs.getSize(O)~=fs.getSize(Q)then error("copy is incomplete",0)end elseif not fs.exists(O)then error("file and its backup copy are missing",0)end elseif N=="0"and fs.exists(O)then fs.delete(O)end end)if not P then M[#M+1]=B[2].." ("..tostring(t)..")"end end;if#M==0 then fs.delete(e)end;return#M==0,M end;local function R(S,T)local p,t=http.get(S..T.."?t="..os.epoch("utc"),nil,true)if not p then error("Cannot download "..T..": "..tostring(t),0)end;local U=p.getResponseCode and p.getResponseCode()or 200;local q=p.readAll()p.close()if U~=200 or not q then error("Cannot download "..T.." (HTTP "..tostring(U)..")",0)end;return q end;local function V(z)local W={files={}}for I in z:gmatch("[^\r\n]+")do local X,Y=I:match("^(%S+)%s*(.*)$")if X=="slimeos-update"then W.format=tonumber(Y)elseif X=="build"then W.build=tonumber(Y)elseif X=="version"then W.version=Y elseif X=="file"then local T,v,w=Y:match("^(%S+) (%d+) (%d+)$")if T then W.files[T]={size=tonumber(v),sum=tonumber(w)}end end end;if W.format~=1 or not W.build or not W.version or W.version==""then error("The update server sent an unreadable manifest.",0)end;for E,B in ipairs(f)do local Z=W.files[B[1]]if not Z or Z.size<1 or Z.size>200000 then error("The update manifest is incomplete ("..B[1]..").",0)end end;return W end;local function _()y("SlimeOS System Update")y("---------------------")if fs.exists(e)then y("A previous update did not finish.")if C("Put the previous System files back?")then local P,M=L()if P then y("Previous files restored.")else y("Could not restore:")for E,B in ipairs(M)do y(" "..B)end;y("Copies are in /"..d)end;G()return else fs.delete(e)end end;local K,a0=H()y("Installed: "..a0 ..(K>0 and" (build "..K..")"or""))local S=a;local a1=n(fs.combine(h,"System Folder/Update Server"))if a1 and a1:match("^https?://")and not a1:find("YOUR_USER",1,true)then S=a1:match("^(%S+)")end;if not S:match("/$")then S=S.."/"end;if not http then y("HTTP is turned off on this server or computer.")return G()end;y("Server: "..S)local a2,a3=http.checkURL(S.."manifest")if not a2 then y("This address is not allowed: "..tostring(a3))return G()end;y("Checking for updates...")local W=V(R(S,"manifest"))if W.build<=K then y("Your System software is up to date.")return G()end;local a4,a5,a6,a7=0,{},0,0;for E,B in ipairs(f)do local Z=W.files[B[1]]local O=fs.combine(h,B[2])local a8=fs.exists(O)and not fs.isDir(O)and fs.getSize(O)or 0;a4=a4+Z.size;a7=a7+Z.size-a8;if a7>a6 then a6=a7 end;a5[#a5+1]={name=B[1],target=O,info=Z,had=fs.exists(O)}end;y("")y("New: "..W.version.." (build "..W.build.."), "..math.ceil(a4/1024).." KB")if not C("Download and install it?")then return end;if A("")<a4*2+8192 then error("Not enough free space on the computer's drive.",0)end;if A(h)<a6+1024 then error("Not enough free space on the System Disk.",0)end;fs.delete(c)fs.makeDir(c)for m,a9 in ipairs(a5)do write("Downloading "..a9.name.." ("..m.."/"..#a5 ..")... ")local q=R(S,a9.name)if#q~=a9.info.size or i(q)~=a9.info.sum then error(a9.name.." arrived damaged or the server is still updating. Try again later.",0)end;r(c.."/"..a9.name,q)if not u(c.."/"..a9.name,a9.info.size,a9.info.sum)then error("Cannot save "..a9.name.." on the computer's drive.",0)end;print("ok")end;y("Installing...")fs.delete(d)fs.makeDir(d)local aa={}for E,a9 in ipairs(a5)do aa[#aa+1]=a9.name.." "..(a9.had and"1"or"0")end;r(e,table.concat(aa,"\n").."\n")local P,t=pcall(function()for E,a9 in ipairs(a5)do if a9.had then local ab=d.."/"..a9.name..".tmp"fs.copy(a9.target,ab)if fs.getSize(ab)~=fs.getSize(a9.target)then error("Cannot back up "..a9.name,0)end;fs.move(ab,d.."/"..a9.name)end end;for E,a9 in ipairs(a5)do local td=fs.getDir(a9.target)if td~=""and not fs.exists(td)then fs.makeDir(td)end;if fs.exists(a9.target)then fs.delete(a9.target)end;fs.copy(c.."/"..a9.name,a9.target)if not u(a9.target,a9.info.size,a9.info.sum)then error("Verification failed: "..a9.name,0)end end end)if not P then y("Update failed: "..tostring(t))local ac,M=L()if ac then y("The previous System software was put back.")else y("Could not put back everything:")for E,B in ipairs(M)do y(" "..B)end;y("Copies of the old files are in /"..d)end;return G()end;if fs.exists("/SlimeOS_Boot.lua")and not fs.isDir("/SlimeOS_Boot.lua")then pcall(r,"/SlimeOS_Boot.lua",[===[local function a(b,c,d)term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])end;fs.delete(d)for _,ob in ipairs({".slimeos/System.pack.lua",".slimeos/Finder.pack.lua",".slimeos/lib"})do local op=fs.combine(h,ob)if fs.exists(op)then pcall(fs.delete,op)end end;local usp=fs.combine(h,"System Folder/Update Server")if not fs.exists(usp)or(n(usp)or""):find("YOUR_USER",1,true)then pcall(r,usp,S.."\n")end;fs.delete(e)fs.delete(c)y("")y("System updated to "..W.version.." (build "..W.build..").")y("The computer will restart now.")G()os.reboot()end;local P,t=pcall(_)if not P then print("")print(tostring(t))G()end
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
