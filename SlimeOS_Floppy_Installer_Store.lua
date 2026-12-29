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
-- SlimeOS System Release 2.0 build 47
return {
{".slimeos/lib/apps/calculator.lua", 6828, 235843958, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 924, 1106785695, [==[fVLNkpwgEH4VirlgTcvG2ZtT7CV7ywPsIckBFQcigiLqJKm8e1CY7NRWdqu0RD66v59G25prxKGCGhoQ0DJKqd4329nUXlmDLiRTLWppre0kvijTEFxrNVSWuwZnXgqDnPCzM0iY5hyLJeu5l7RXhjR0zU/weMoiou4RmT9C8SkLvZ3gXryE5nYlv7vwZXck4JXXguHPrzvX2KbV1jqyc8js4ZQdC/j5BpG5SsjKJEimwIlJ/eJV6NhyPQmw5tnxld0Mkx/QJbGaCfpPxjmkYKxHGv3fcw+GdeWqGi9JBl0phbpIv4enqR0Yw15cPd6LY4Vl3k7eKXMhmm4gsi6cNbwXYYVxUjHAyAoozm1AXVgdLGpsajExW05zRRy4jWgKLN9M5NjKhmC7QCK4RAEdn3r0FjK7r+HJRKQKg+j23a7cFJERBpigttq6iVaa193tZ5XKi2xk43FvE9+NKSrzadD8Sgq4H0mf13Egyd783kGTV/kpHe3KSvmeD8TDDPyrpmp6Vg5x0+DW6kY4HAJrbI2/f6A18i33qb9mrdrDcstnYcueatKTpAUxGaU4PHf5vGvysCTpMB+rkPXygbAU359tcU4X6/IX]==]},
{".slimeos/lib/apps/clock.lua", 5228, 2599855881, [==[jVj/b5tGFP89f8XJVSVICTMkdrKkidSlWj1N3aqtUjRZroTPYFAwWMc5wKrsb9979w58h+OoUhLg7n2/z/tyyUse5aziIo4Lj9Ubdst83z85ydU6h8fjfcTT+Pe49YzP+zjPK02U7Aous7JgIi5WsficFTEXUSLvkdrhHisb+EX2Gn5Tj0n3hDHifYxb0MhrUMpG1yN88NT42EQy9ZO8LIUj2SkLx8iaJcR3a9vHomI1NJHJNC6AhbGkFIy3uAgKx2gIO2MBW5Vqt7NHlDW7HQqZa753LFhoaiWtMaTVtrROHicKEDvX5IYQxvi1jBvplA0s0z5GCj9a+kD+ebDQL2H3cr5wtQwI+Yn5FLHcCfSYFuwA3WLcrFUK0i37/twfyYPHZnQmEG8Vp1N23u9um44aQ9CS9zPT+W0zbxcdEZE1RPagyYhk3iAVL/NSVH6erVP5SUStthv/9jo54IejKkdJcNlPaJgz6z96SgGUAikfwOixf3GJttHbXlxWfYyQRrK7WzZVqJHsPQuuDIqvdaZMQqWKbuJPesqpP3EZuEU7waWxFVzBXi+nemzvSzx/Uqnwafj7S76LUY5eW+YRf+x5l+XqGHMLhwY43XPWaSZjdPDsjH0R5VrEVQVO+wGLuCjhne8EJKdkaZQnZyuQ5uRxItnZHZPlFh8C7dkbvgUhlmYHfD1jU4x2EJLz2vsr2sft4KoLyzsg1bS9zEhwEKkkn1Jeb7O9twgR3oAQtcPLygF6Fygd0dAJGnFdqqKBeTL2rzqeKiv2PK3imYD6V5D6AjStYlAAmgqFOzSMN+gRIsxp8bNVn63FsQLiAu0tMKMLtKLoKKBqrdh7iJg/3lelfgNCOfYvQ3uHmZnidDLvgDIEBBqIKEVUrE0sEUR6QXFexYZUbeyyc20Jrn1jIYhXri1b9WkwoIlLNP7CPzDRMlKj1thG1cBupBTa3bvxqjTLu0OZRSktiDbYEigXVXe4IDiqZTzg6X5rYmwZPQbPuKc5Bwj/gHV96RoYeIyNioJJrEu3/W4Xdl0PX29idKzlTv6lupguwK80MyAi6n2HfKWn6dIAG4VU4r1OBfFmxDY57IJPmPhNpxnaCWg3op5hDXcXXYc8VUjM2FsW7jvldp51Jj/t22ch508qN/QbWDF2kW4QxM6QJBOV9FgV87Lf6UwPPADIy6bPs4WZrYg7JUklHGm+Uy9qdTFEDbA8sf9uNQ9uaguYXrvRW+CbjQbCucGsgI76tYChAbS8OABur+/pFagdjwUYgUGw7ehWtGzll1rriF7SoAv42mMJ/C4zWakAT2Gyob/jQ1MmR0xZrklpstaHdNMJVI93gKNvDNClxoTjxvD0zx3GvpIiK9Y+TyPhBOEV8KMY90bniDnAIfyJT/uxZs83PzDNmRzuIL1Vig8m6nIbFzRG67m33vhJyXeVM1JpPaKD1lOfFkYysAKoHNtAXwynnv6IGieEJKWB38cMD919Y01NpiAwmH7uedKeB4yBpUjGD1mxKmvnu/LoMVNA0wZ6ak1mMo9x8d5YbHplaJRlk6o8LpFhAw7pFX2q6RUtTT098lbZv9FSKUgiSBlariRYpg5qU67iIOx22TPtlxDZjD/isg63U2dwB4IGD3eV5U7KsuimbIg8LWBfCCjmQOwrHX4vHxPzYNko5J3ijyKqD/Ry10JlN4Zf19lKpo4LBNdpjL3GsQkRumXly2wTD3bS8IJZ7U26WFQvLKKNTaIGOYsFB6rpGDmnYzuJ86x4tLnBDk5wVZowWjZPFW8xPRUn1hC85kGij9joRNPx6yTLcwewBz8YBA93PWtI9g56r3tiqVllUf5gYXlsYHmq5z1Csc01M7kmBtMFDY/nPc+x226ofpQF9JipG699zUTsY5cjQ/cNS2/XjCYW0ewBCIswJF7alV1HC6dSUCrqXuPxmKnLgttL6Fyvtuh62qOjP7FdkmRo7ii8mI3MMnyA9GHP6TgRh3hVCOnIv3ymM//weWRQGxYAdILh9Em7ACdKvo7ayC+dYwPzMS3+lmJf3qGvwJk6o7fjcPW2wr8jj8ThXADTzcY1oqsKusCCHqgIa3HX1W6JEBW6UO0jvYuHgR4Y1N0+dVBoJsUPfQO1MixarWPrHjZiHz/8wyh+f/z2afZ1NGT5xb64HbsyoqVD1l9fZFXoObhsGmdDwHxDxmLTHeBgEEVIJEXqoUIPDXZfPL8BG+QiAaqP7xry/mVU62nZgHfUEgggfuCd+teSLAkRWLRg31E3gsCuCAhsYnQO0K6OYx6EswUdxxzyYzFyD8rYTJWx4IdTUvtNnGR4BzcsCW86mwbAOyoPTugBpsOe7+CEtEJTuNLdv78CbvvY6Pns0iyjh5J+hjn5Hw==]==]},
{".slimeos/lib/apps/notepad.lua", 5522, 825117381, [==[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]==]},
{".slimeos/lib/apps/scrapbook.lua", 3175, 224274134, [==[pVZtb5s6FP4rFtEkuDgsJNpWtXWmNn1bu63T3a72ocmVSDDBC7GpcUqyqvvt99gGQtq9aTcfCJjnPM/xeTOZmEUZivAUz3CMKQmCIDNLCeEsO6juV3ymmOBo7nosQXGQiNmqcJ1iJqN8KsTC8VRKOZJUrSRHlMeVYUqcj6O/jz4cX19fjfmYX3OKZhnLc8bnKKcS5dGc4jFf0FyhKVUlBZaCFgWIFYG2uDmcoJvhBCHDrOEFLPofokLRCeK0NGsokWI55qj+jUBjKiIZA3Yk8g1wjFYKric0mxgLePF6YsEqZQWar1hMteBpzBRaUr5CpZCLAikhwJHPKaXZ83/y5yei5PsINi6yLHDsLhlJkJBoGkgaxZ+iaUbdyBPyPn14FL4vrmdXFjgj06CUTNEKj5mO7AKZOJrYI5oVsDHCTDyr0IKheQRsYrHAuY13o7R0ORaVWE7uHxLw7xYx7vIgcMbc8fbny0jNUtdxb/4d88lfnl6MBWJJ5/aQCMud33RyP5yQW+uLpZPEcTRdAXTotuF59tE3BBakSHFQpiyjHTUUyPAi+Q0sd3jlgSbT7tcrar9YTd0QfFfVvfBDr9qxJDWBJMq4BN5KP/Q7qnFZEgk7RE4QWMSOltKxQ2092axUAc5b1bsi9yxekw4b9lAEsFBnuYdFkpAehtQtC8JwEd1R8gWnNMtJEoHiQ5OEVRDFsXtXpaEkEKk0WEZr2N8qAGZP6dwHjBdUKpfhEitRKAm9AUaegQAQ5OBq+Evcw0bDONnSiWlmOpPdGKuJCYVll3Qp7iiwW0lz3W6JulYmxB3m6d0dGEHSa+LSUpkLdw0qxtgoWDJL4a+7ofesw/zQmO343fb6UaFuXK+KvMVqr5xz3YwOuGOYIZ/PIZ8d2whxMIM2U/Qz47Eo3fsF/JPWJMKKqYzC3NmurMke3pABLsngJU5J2MdLxj+TQU//X8DLQgEhWWHBT2RUkto59ys+qpJ3jEfkaL9ksUpdDx/tp5TNU1W38wmBbRztJyzLILchBjSGGsQzkQlZBNMsmi3qB+gKRXfB4Q/BmVY5l9EGDBRdK2PgwEz8TfgLgJ/8HvSl3zkx5MPfJT/u9o3B618a2CjdkW2KUap7qSn3um6FdD6lFDW5QzCZ6TJXG3MW6EmOCrGkSOtjW4NwnMwW2yMhcCq1U7J07/AxFKV9PiOj7qCqbl31ujyhAOqW7OHOaffM8/RkOychPkPNLLsgpzfnvrGYQI9dWN1tQvxzfPGTVNeNBKaGo26eOoq4j53xoPezammb+2eHndNHDKF/pjnCX3E0Po+6IXadLhwDkubusfckZbu2Ng5vCBeq1abNtPlmPhW25FATVTbAoWBOVXMcf9IIT9u2HdWlUD3PW9pPi79nuM2B7uA36I95Xlke+CL4PzT9gaHRnxR/RAMZgYkz0vXbHjmX+Ko1dL4GJbTZ1yDt9nUJXBES2uRbyFvS2ZjJfzkk0I/1WDZTd5ut7VA3Zya6PCSDGgpDHXqkfjEkL/23ZiuA2YPbLSq0lWyB4Meo7ce7H9UGBEEXhxXda5tw8r3aACCvRfXpyT37gVMLv7PODUnYq90MX1STICge073znpi9qs364U/MqiNVaz8i6A8agle1ow3Wtjqymf1oPhLbqX3v2US0po7t6fdVMVzRTRuvT1u0JmRBN1A4NFHfTVoNkLqydhO2C1jl9dvvOfGUEM5X3rawvob2u6o6tbcHe7Wg5Mo8P3itxfl/]==]},
{".slimeos/lib/apps/settings.lua", 7729, 2572775241, [==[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]==]},
{".slimeos/lib/apps/slimepaint.lua", 25471, 1471977652, [==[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]==]},
{".slimeos/lib/document.lua", 11567, 2337690180, [==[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]==]},
{".slimeos/lib/gfx.lua", 16339, 2160545830, [==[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]==]},
{".slimeos/lib/menudata.lua", 1744, 1474516779, [==[hVVda9swFP0rws8m0JVt7MEPWdKOMOgCbsvYw0C2b4gWRRKWHNcL+e+7lqyPrC7NQ9C59xx9HN0rc1lTTmhxPrOmyKhSHLKc0wp4kRFCsvyl+JD3xW3ODBw10mhtkFfJzmS5gRcEyxGQxz2QeyYaaBeLRXbJzxpUYdoOcGg1NZf1wWtWFoQU5XXI4Ljj1Mg2pqUwreSB4SDZUgE8kBo4sRq0J60dnPZiGXrQnWqoAc8pB42HIk82mDKFNKBo43kPCHG1Js5Ut1RVUobjlCFwuSBptHLHUifvEVkzP6KZn67NlAqEn+iHHQuARk8JvyY0LDh+Z8cTSycmCOjdutPGobcrBy7mx6Wv+JLjnV0ppsgbGk1P0UE7PsBQZL/LoBi3mlxf0ynO6sT3dQw46TpIkRt0TOykl3wDQzYWO8Vm3iTVmYrGKttiXX61eCKblur9G8WpISlOHT3rWZzf0ijnV0yyHAMzbNUyEe5s68BEc6mZjcAfqOM9O+COfBf9teFQaa4yfKWNtWEr7ebmdal1ogmWPtmxm/tXctsnaGcdig2/6sKmfgZhLdWQdCyC0K7j2NFX83RFdayOrQNO8BwFnMXSwJpHC5KLKG3A3YRTLucOofeytxN5GWKywkAladtES08M+mjpMyJn6efXljrq+I8Viy+Vn7oayMbCaf87+zaGE6QyQY+QyB4sfF+WPmUoW1v4vkyzv6mstPB92QFTiey7hf/JvH1aQc0ojw6WLuA+J7do4pdrE2sOVHQqthVCfJfj43dUZnDN61tjjJBH18/4a8F0rSD0Hw==]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEGK+OvPiC8+i/XOTjpbS3slmeu1EGnhk2z4yuxN1RlQ66aRGCnHfegO2sSCPrtRu1draxd5Yp6OtaBuXZGHLd8T0sbIt+xyY2cy8n31vJyx5G0gDQZvhwGd/YP5vYiYUiHK3VRnXLAA+kaHTL0FbDcWjnC4Vq//J/wU=]==]},
{".slimeos/lib/system.lua", 2159, 1185149454, [==[lVbbbuM2EP0VwUABaktzbWeNLRDTQGLnUqDbl2zRhyA1KJGyCNOkQNG3NZxv3yElWbLTPvQhljjXM2dmqCiTMhUxnFBCiAqHbKNTJ42OUsSxwFkss4hPRORyoSMr3MbqSERC81uvmGYXiiwo6gMPhyrqIlH0eMqMjRaSDvBwHHET1aotHf2zkLdg8rrYvtHUKGNL4sy9kg4ttnEb5YxtifK4zuLd8jdje4Nea6jpkTPH4NdsEiVmSqarl0IITgdkjEuz0fwPsRWKjnHKIBCk0is6wjumVMEKYekwvM88lgZRemD6dDpj0CS4zoViB1SjQcch9hkGZDQ+xa+aeBSkTQE4I9AHYjqBlGEcxRV0QxNiBePfGQBHzNNvKo49ewXmkdRRwaQtkYmBRNAXlPauC+15Y5C3tTaSFk0jOVfdFYTSG4FYF+7waBQX9hvjohFvrPpdlw6shX2BpJA2IK3qfi3eaJiB5u8WKMtFuvq7yYdiTUq2FSi+IuTarKJGclozekbsh9AdCoEkj99pT2/WSVWG5JNhFJ7T36rnL8N3Oog6+Ein281Ah1gddWChE/na/cOAnGvtVFOVWM9rQnZWOlG3F1exrutfCvdyKJ1Yh/hl43zkolzdL5t8Si5z6ORGYC9/XHZx4J3UreUuh5Re1BoliqUrnDB7Fe/JsoMXX1s66ZT4t9xB0bUGGUtTod2FyGRZa7T0SVJlyo6jFRwrszStpNjYQolTu9Y7elyzPf2KM8XK/C/tpILLJBy+yzX0UUuFy2LVPO8c7Q8H7cruiPKb0MwTp85UfW1a3m5LDDMzbm6yFK2Zy0mmjLGI/wobHOMB3hEAc9m5HSmFC/6Ixx9i0v8TpxBs5Uff7z+0FBCvUNz3CihrOqoGuT7S1qKqbI8PtIAXhWC6ZZELyxTJpOa4VwfuxcGX7iMGA3uofkkBd9mfxolaCBwAk907PThFV1gTIQr0o059R69YPtC76SAE7FRVRfYbp42DTHU1nb62JQFPo9taV7UZdHDrWBdOyF+2zXa1s3JPbz7dfQ7c1pJ9TUlbJu4l0vXwPf7hSx2O4hrPvsJTnz565cwWXbeLXsDEXVx6HaIKpoWqxmOG5/gBP9YcPeFnOiO7/gjPSN4f1YDDjfQ0ufni0zxP4KPZwHr0fKKHdxpU8+nwJr74DDNVVt9oTud9+Nz4Y+Pma0LzCR2Hw8OUjqqXCX3uD/8zzNc+euh/CVPaGXL/P0IzwE0LnN2I7sikeIn9PsKV9BM=]==]},
{".slimeos/lib/vfs.lua", 7769, 1978947670, [==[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]==]},
{".slimeos/lib/wm.lua", 6263, 462243492, [==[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]==]},
{".slimeos/lib/drivers.lua", 5074, 1193424777, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 7980, 3092037198, [==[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]==]},
{"SlimeOS.lua", 51049, 679419321, [==[5X1rVxu7kuj3+yt6nHXmdm+Eg01CIESZFSAQ8oLwCCHsDKsf6sZg3KZtA05W8ttvVenRUncbSPaZ+XLPOpu49SyVSqWqUqnUz+Ow78V5Py887o1FcdnujdbpE/5vfU+K/9NLvUE+VoXh/+bDD7zxmRh4oijgo7Xf712KnX2vEFeTXiFGXqjqxPnlcAJtevS7rzroDcJ+u8W8hcATg+T/9AmikLf2RF+EI+F12wstmRjzVnfF2xCx111SSQlv+XHQXegueR/F5SQppt72IG6rXMHTURt6jXoD4bdarPW4PULg8lErkCVSPuj1V5Pck58ZO+ND+NH308kgHvfygR8UYjwpBt7oTPQBrkEif7UzMd6bDAa9QbZb5FkRXvoBgB8AkjIqNZ4OhX8WcN4ajQso1SIUpRWIzrASjntVAtDjKdWGUtDBRq/w0wBRDUDKAufsgvURaKb+U+kaXu/SHwRqpgZ6lqA1cdsbjUeQB0nw2Rth24OAgFIjhMYsSHKENB+KgT9graKl28y92VUyNlTYy9uFCJNX/X6gv+N+PhK6kYyICxE0DH65CGps+IpFvMMWVlOoVsCvR0MPpuyK+1dzsm47mo6hMVYEwb+Wnj7tdlYj7kdzV+qLmlItj3NZxX80DNrt1vNWu22Sor+g+OIS1MMKAGyPJqMHMEro+vwSJgTBGLGx1xt4vWHYK0b+UBS94ZkoQqKLj+GlGPlBYMhqwq4VYtyCB4ACNkasTKija6CWpOhdC9UbVb5ht6py0htdYLUP+WQw3g3HZ7LuDdW91XRjUdctkF9PTtg5H+OACOm6ne0NJE9NOXafU/a90uf2huxsKpu74N89TbkRzPWF/vJcen7FBSD58bgIR2dqUa7JpESMLsb58DSJ2uOor/LWZR7QiBiGiZWxITOGhYARlsmvZfIoLsJhlOcXVtYmyznxLwB+v/dd+GrFb/EfP+WvN/ZatBYcEGerFbCW5hWP+73I8Au9zLb9t6zdbmvuEI5Gohj7/TxM0l6fmtMtv2FvAcZ2fxJio+MWO3398TMuAOgvFYNrIJTAx6ZKrL3j2z6sirwQut/37AP7yHbYLuVMR2Nx2WIb7J3K/sT22D47YIfsMztiX9gx+8pOWbjAwg4LuyxcxGpZetuCJj6wnG2qeuETFj7FvOt01GJrTLBX7B1Lde4SC5+xcBkL3Fxi3S32ie2y99DLIbXbYQe67AoLQ0At+/HzXXskxq9xL3gDJNkXRclMByyMVIW33Cw75FMtRJsebRizMNGMeKSXFHuLBBjGkgLf8tAmtFDw1no+6SfEYEbhtfBgZSPmn3v2Eg8j7GwyuBjkN2rHMr2mPBS6uYznI2Ra8YVPvYYnYfoNV1iYzcuPF08dVoigyAweZrDUHoUrL5ZliXDlBL7mOpAj9PrQfZ7xNOyPTLc9xHU4HI4ex/0ekHRYJC2Y0WOY008wVSxc0hXPrZIAZQvzl4ItYtkb4roXi5EpkchvWYZBKjGZAhJEoNu7YGHfVFALsMXWadLfYbX3uuRl2XPYjyf9EAhVdS9LnE6K/vZgNDblevABcylKVOcmD2hlDBMzKsmrHOOwLKVXeIu9RnCeSohMNq5UYMUDWF7hshzme1gdW+2kCLMM2t/sDRJRbMO6oR1/q51SwhpMKS930fCKhQULRywcs3DCwmsW3rDwFsGQ5SfjXr/FUgYLB9aKhnPKwu8sfMXCNRaus3ADyyd5PLkUCiA5NAWUqvSahZss3GLhGxZus/AtC2Fc78uu9LwDTDvY35amAGgkXFTgfbXgvanyqPAD7vDIAwHJa2F8kRWwcyQk3vkkgI3aUR/STaEDcTt2sm/OemMhs2MQx0DU00XXJ8UoL3bzkd9hHT2mj5LlxpOigKFrlhvu8NZjWITu5jTQubs8zgEwoALRjmEvgZ28lL5UmU9cSl0JMOhA/hwpdm0Yd7ijiTljKDFUBTlYxrKmuBUxyKHO8nVysClLZJB5xWTgK2kDBIDLcOy3/nUFswu94np2gAo/6Y2BQLEX/B6Xe7CIJhluv+MwAsZnJEZKx2bOgNid7VnV3+etV8NhvxeHNMewSwyHInnu9cbeZCSglTz3LsPB1MNFV0yo7si76UGDk7E37Yl+AkMA+XswLnIQvJG57XnW3h8e6K3fBoWFu6xEpZT0w322gGNnMJvdBfxfAMMLD2y2DPvEZxYecQBFVETW8AutPCCxvvBKEgBWMZ6M/HAXRcMExMiWkaPCY5Rhwi+KrR7zH2U1UDRgvUE1RhhtTwZDoGw//BIEP2VPngBGO6tW8FOJfLh9hMcnnW+yj0PFn2EIkNr9poQdSIKyTUBzBbSqroZPdRn8XaS/T74RLGpUX2W2+joFshvCKoBf/AdsQsNJv//6GpbTXnjjBz9B9OthKYAQqUcqUGPRAoECGqJx4k+ZH35dhbGHp0Yqs2a7eZKJ7mUWLeVCwJITMbCXj/8WVqIxfKiAgPUEC8mmaKKt561AZpUbN8lM4VHwfDSJgOcsArUFah7Cz1xO08xGgaX2YIUmtBBAUpa9tEmtCY/samWHla5KDNIA9py+/h4chQUqg8+99d1D7yYcx2dJnnm9kTcZhNdhr49E6QEk4zNI05owAED41o3sAj2Cvgyr90KApJ17RmnxlFYNgmIrsKnCb0HRVrBH6ueq4f1SENjtxVBfwDYw4FXuGy5Jpewd7DZ+ayhLtspFvqlZ2CZRt2gPQeMAArOYWbTA35Gmt4kyr9E7owW1QJfbYR/F4taubr11OCBE0NBAgCNsqL5hYJYspXrosKiLYqVU/qJFYGs+tA9Y+HvQCp5nl4hpv+Wf/Pffxd+Db38Ffxf/hTnAM6LOyaOog2JXtLgKrUDRs/ZleOtHXfYoWiR8EfOBUi8XSH2SVXBhtUwD37hWRmF40AxfAEKEdPwxc5gH1riQCMTlcDxtHOATBReM61P7Zr7LDJidJRj7XFdvatFTu+SZXXKZ4UAXA5pT2kGPYFLzG//HBfzLy8kd98Z9MoookRrmDLRLaift57BWCYboSfC4G8x12JR32Q2PnrAzHj1l0PER73Tx3zd8iQGp9r7jZEreTjTCfxCRDFiR34w4TF7vMjviUfcnywcbRXjDDXVFMLhnemTLPFqSRKaxssKikEfPnt/0kvGZH0DZ52eil50ZmSKK+KNouY396DpxOcNANctt7PsxthQ9jkJdLWGRsAdsysUBs5MjTFF1UhZlDpKilfkoQRwxJzWcjwSmEqWecQBCeGbvinpcwXviVDqb7wR/QV9Ap6h3Ut1zrJuUdQu393NTRQ/9ApSpweQyAl0r6hHXKlgRsM4SLsnoQtIp4BCUrL4fpXPROQxpLjpjILuxltdiNgtn3f+OLoKKPv/TUk8Nk4n6trGpqg0p2C55+KQdTXp92CiBJW8nvpb8ooFLitCS9V0KdoMAd9V90nq9zbyPwjGsVh/q62Tc/uhTyvnmc/syzMRNATtPmaYaOhwmat+k1I+g8ni7wJKQl5nUda2Fucn7Wh2RyUGFD7zCf4ALvIJEaxOKw8H/Be4ovBT3TuSByKMlD0T1F3cDuaEB0njLUmpk+0vE02kj2MVk3ykOSlepZ1GFLZRZD6UuRsmmwoBoZP5J8Lyf32A61G8P0qGu5+4dd1VCs4aE7oMq6YUb+Ettl5UNSU7Pa5A9p36Umw0jrxEPjiqXZkrFZd9DBdqDmPqX81fItFsHZFySVlIJAdClKlMxr5aUO/Tfaiq8KvnGEnv0VvNo5ITL887Cu5pfwvVtEXfBf/zoAYdFMxlsqkC3hr42KOmWQ1dOUgBsdZFJxkzVfjJqQtrIVBtyTKq2/MB6JYN7ynAPeBqohmTln8qyFY14g2U4KpnnBLZUacWMri0zZlTgvomovwYRrg9iHyoUxDsmsBVOaC+9NsKkQlQ0acQwCKu/1YVurda+awsuO4CNfDq7C6t9gJnzaOrNooXvfgCNNTK4V350HRjI2oRs0MkkD0JuYNJoKp0UoJrhcNpqanbNj9ZZtMGi1ywycpbZ3THvtdpb6HsDS5XbvZOP35Tf1M+WH71h0TaL3rLoHYves+gDiz6yaMeM6c0LHn2Uss/blzx6L39uQ+qO/PkOUj80om0XFoRup2OJLYxkiKu5TsAsGaVLBHvcCOYnHzckWNhXmkD3WLTPogMWHXKnn/dUEnMDBr/PZJnGRj/D1LHoiEVfmEFxdASjuW5LW3l09AJ/z/mbqFkYQL+AMHXdxmUI8hQW+0J1prLOlxf0MXfciJLjciCKML820v6WLnc+F13Bj7ljKNm+xT9T+jXngPNVgkPZc8fOoY1UeyorBgWyRvhO/XiBxR0WdxWi48VVCWj8xAI07gTWkVgY8bjrx0/K0xvEBJ3+LcqlGy/yMLJ1TJ1htkTsdtG2qUAVPmNhx09x0UkWgTy8wh5kmt4jyvWXx/YJUuvxkeiDviP+o3U/K4mXNGeMn93PGUuY4mcnj+JnyBWl3KsykW0DYQG/RlL5qfGy0waBI2yrgw8UHEY8fgbJaK1uZD/xsj9gRCkN+ttDoKwfCamcABU5ydkRUoSTU0er8LMX54O13vgyHPJQLhWgw4E+h6zzabVmrzntYyjJ4KnaQG5lrrKh1AOaM+sYErdxw1RpKtmdQCCGzxG/Zz+jAnamQu5MLmw1bK406cHytEfNfqisPfKgEdoF8Xi+Ywnx1xz6K779HoqlQaoQlznMc4SSOXSk16hZMqGiqSV/ltASR/4/BNQ9DNaA/nuBjPW+HycWaTYQP2D+x09FsGT7jJMGg2icaGzqc2KFcTUInS/hWtbfzChEkHCLZNN1kqaYtGgGgahtGgz0n7I4YzOFRZk8YiNnt1KFz3mcwk4431VGzuj8JadJUhoiNBwdsiVPLVpr93BYHiaaWVBVoTeo/XtVAR7QHREee7PossXGeTzzNcNXczexNIl9IRItuKlS5ZS0Hh/uvfe2y0MfKvauTXoYmYqqJVhrfl6piM9tPebvgVMOfUG8eRjzBEhkPgbF6gK1KFXcG0pHDFCmihz0u733bbQEWay3PgKicIcFw2hU6ZE1RkszedcWgxEoRsi5Wo9fo2FHK6WIMDeblDWPtDWv015QqLB2VhcrleL2t4OjUjX8e1Cp04CfpAhvCBVmA1cTUohhXsij2vs6D6PKgo97LD6vgG+2XNZSPy3LpWc59PzH34O/B0dn4RhtYwNx8/zvwbz3IYw9KLYCY9jtg8YMi9U73GbeDdmyRsy7FIPJyPtPD7eGEdaQECJRSHci0MjH3iguBIzuPz2Y6GI8GQIlQynqABg0KO7p2NsIp48/ojnJW8fDUyi87N0AWQzDoSio6c7SvGzTxsp/ep35YZgJzzIrSAswVtkDchn1sgHQjDqA9Xx50CohDqD+ujkxxRqb4QhbiPNCMG/H7wSgufawm8+b+14+HPcue9/JdECDHQPjC/v5QHgZOpg89/YH4QVU3ASyz0TBvAMBDHJkpjnuNc9zOUvxucX0QPSZxaTl3gDLjES5Z7DXSHnHbkuqquYbtdWVn8FMmcdaYfU1WGVFF4YVlUzmlcPoFmzK7PMFJdVGF9YWBHX7UBVqainpQlo0nuJJU/tSjJUpAxqI+3OdqlQdN8uOl0pabTprpk23KQOS8uFBWIBo9JAyRsgFPJ4iMbUeUqkXc1TXbTwZzQCHP5IqzagKjJPS3LVb5K6OqnpKDX/mkDfOOc70SzN5ddFWFRzyrfaeQPFyH43GCoNWirIPKQFH08UVj4dY9pFbdixuxzDb0OfCan2XL9VBFuuNPS64bb5Ad0aiApULJF4QTMaqCrjQPo/qIEzDNK6UpUyrMFlkdeEJd6Rzj4xS91sgSI09amO+59osQNBGQ6qWBKUsPMs2KFvRhxrQEDSZx4Hbo7HOQq788OgI0JNJZKc6TSf9vmyAvoPg1CdNvGJs+0ImdtRNWDxh8Zi5qOojA1/TuB0x4nmFnoRrNdleuEmGgCsFKM6kPsSTJbCrR/F18K8uB+lMcgCofd1utzzLehPfsPiWIxQjEoWHDWQnSeIVjE42I6vYtnVnmrHxw8ahIzx68HPHLL5m1FYwy4YVT80q+s6b+IIZ8nfjuvu9nU/Go14irBSA6hJ5/iP925xy1Qz78SuuC510vimRf822Iqhca+Gu83itfbswH7+Cv7qdDUycUuLUJL5m8SaPPmEjo1vMym/n4nWGn1P6nM7FG2xZD3qLh9DhGnUYmNUiFYgtV6uIt4j0TuKtb6d+/HquAz0BfRmCdqbIORjRDb/hqiciJnVIvAx7gL8ME/fGISQo+8YQ0iH2Z8+0LI8THW/iNL+5o/NZM7+NnAdtmOp8YKfowdTzH44Rgt3wL+yMH/90bSbIMbR1Hf2jHTu1PlyoshNjjr9uX6InKtPmsloFaZXW5V8xbcmutyzZhtWyNN4rY760CJFo4A7StefEbx1nuhJF74wXN1RP6bxb+Vg1ihvvzVr6wLEurvYPkvN8UGfhjaZrkysGIIiJ0Umt+DcWf6iYtnVKFYiPRo3esdYUwK/EYSXDxDsGh3JEkux2Kh3TeYBJvZyAFqGRN5Ol7PrxJ+n0S8zhE7HZT1z7Qlc3eshy7SDxJ123J6v+0s7INZkAyp1Lr/lf/Hx2mYtfBHTpLHWvI3M205FZWjG/yxbtHr9zflHBSbyn3PIvbcdewI59XBkEFQtZv4QWGuDN0uO+P9C0OcADLWxCcZRHr+Y6MK5X6OHcdIoQH/hjRaj3O5jjNBCPu/7l+Jg3GkbjQxZ/tvF2Fo42QGC3qOHQbBqf77gRcK/vOrZwY24D3Fq3ASDttkprFSiPWPyl9BKWegG71WsX2OnXMpcsjZCp4T8y8H8xv47Nr6+NY7rlVfd61dUpLa9/o3s9tPi9SoPX1plessCSTqWJ92Ek+rKVZMFaI52K6SzpmOsM0GZiX474gdIAHzNi6/yW9RIen7I+Nsz9+BrFQ7k1KArtdKXbXIUwk64hzGSRE5kqTCaLBFiy2KZGTYNNjTzxb1l8qs3cSzOZ4CwfkuQpS5ZIz1my5F3yyT0VSQ+dlkmTUU7aVBxdNNSetkzy8naiff3KVqxz+cYGlPfrB92O+t5QzSnla1mqWthNMZaHS8lTzsnU7cP8a08+aNP+CRhp4r4PUrWSZ7DCEJ/JMn9UIrFqOl7iZd5Jsqz8Ege8xIDaamgAS5Z3mFkCA5fm/AEOzGZtt8Tabom1Bdq7gdzRlOdStBTcsTclK0rpJu+Ba71uUSlDebZ5A7EpUpXUTQBdSu2AJl/TKH384iZZFQHiCbeTkrlDyV4ii8msqlvY63PYg5U/gPQMI1UMTV+I9EGGFiI8KwgBEmTNbW9PpIUY0TGTp4wnckkXQCoZ0F7pS+bskLBqNOCM4Kq6pjiwvPL0isCxGc1OuaQQkMD5vckATTOwi52FAOuo7e3j9Qra13DG0PU4EkBXAAW2jh7SDdBZRk+LcVENVpmO7C4MWlc5DB9aXgjqHVYFFKAw6g2b4clKjabC2S4hinQiPtsphNZVzBfYojbwj9D2XnKtHytskXWe/rR41jlPovkk/quzSCyBTgdoUT3EnO+YpgQ67rEV9rZJoE0SLdACd9fHm79xfU0zcaSvRdtVPElZkqnZjHeZoTxZNDVHToma0EScjL/xZLFB7PzNE60GjUS5T2ccelH0pFhXcsbJZZeuHYZZdV1rxtDjYXm0ncgDs6b1Di30rE+7CGXROjwjhq3kXWC8urNALlJbd1K1qysVydRbpyWXzFyrdNJxz2rdE9JyS8xkBJMry45zeU2qN1ZeyOq8T4E/41BQqmQGaDVipQHil9zYaXKVc3ZmjolUsV9luQpLpdaUCFSePtaaX9Xo43o2V6sgNZBYcq6In0hfUj7wHKCw5PzkUXKOZ8hjKi+HPcphGpLzhuuekGgvDiJr9XUx23jZRLmKgEju4mNFLRd4lO3cqqQ5udDZEhlaiFqFBIkMvf4oRSGDNgHPum1APIQDs9P1g/IEXZ7fE2R0L5Y5HSlXMwU5c2RFs/Sdfq1j+uphsmZcoT1BdAENT3nwdKB25TK5NGxsgCIKsKpNWBIjkZCKngzkbjyYIadBhpRUsn4ehf0PdJhkcQ7LKS4Z2pPdV5OXDGFI0C66dCrtqXSLgyr2CW21jYa+yUmtUr/iUqel5kbVMblSPjnxE1Dzh3cKPdEFh1IDIZKRNgRqr+Cmg4ELxJ7oO7oXWkV+Oa7wWAptMTOK4dK+aaqTTIY2x0bGfmMMNG79a8NmbTt3HlfM3Or01e5kIK61MaRJTlJlbtCK5wCTVSlLz0hmcfysQRCmHeYp6Jlk40IN14dypWzsQGfbav5px4g8XkNynLv7Yr19LJlVmq0qSFYDVzycKnMS+e+rsWkwr9x5rjasL5TSTJZogf3pxPkkH/jg1ywbU1PT5dVQR1TSrUoDdfmZ3H77VbEbPowCtSNNnaDpZuTvk/TsBulI+fdnTyPZwsMDkW3x4IIjvMjuCtcIgkJRoTyyZ+GuMjprwdrDIym8AV+0QVbq2hJes3djHTdGYa0iyF419tr0lOGuSX2VYTv+mcisVGC9STqasE4khVh/WHpxg6LfrOxr7FpGd2dK9WZSWGbJfR+mtMadQPe3EW6ZCl4uOF3VucRvsrEqv3FXVW/ozDtwV3Mpvlwz97i8JrD5jv9UbLB7T8b27o/CPSaoWVxCgqE6p3oMtXYbjE++bvS6J25MmwjDUMS9sN9qdvW9d8wTP7kOZooyDQ6/KNroozopUYTxGMjRPdOXEsedRKgQfXOXKPWg/vH+I5Eo/dR6PqL5v1sqHUB0lNFbDiVHJ1aNrjnDRrUxuVUC9M0JbAJctWANxx7BtOkGRfLdIqZXvLPQ5DyNc+iOBR0MVNevSsNC8oo9UplzT+b8csyP5M+5LrkklDdPTeXeACuDwq9BWePvsdtbJn3vEzw40HO2xroMu9JgzXUbSWbdyNYb3BK0X/MdCqBC54J0nXdk8jZZssWT1+0oLDYzJn+sYegLrwyd8WK3nfaBHx3SrWWJA1lviyWbBMlnnFiEG/5Snm7/DU1BExltaIkcKcd2qUu2OcwcJ0mdFuG26vONFrBVubc82da/3/PkrVyrr4EiYqVhJ1urzTL/IVIroloFAwA9u/A7i0sBazroR2YSrMo6c50/qtWt1nqyEtgFWfI+sBS85J0eT9WlJNlcNcDDP1KpS95R/foK+NDALOO32kDiJ/JENPnQwDedKcGYELdjDJwxUoETDqCgDzQyxn8DhmwsOKSbp4+Sj/JCYrsNvyz3GSQLzVjfOKt+jSU7SODJLsfl+Sb47CdrgOlkB/9gum4nK8Kp/ZtKmtqN8yDvrFvlOqzqfGJDqSn3U9M+80ni6xPh65erA0ANvZ+RHXGvwlLeVD0pkn0OA0z2Viv636Ea/D7zW/Ot4HkhhsAr5ruBA/eWhQk5RJt+DjhMACHa2pwk7JolYxIss09KhsJPtdCg8l+WOCkGXO4ahjbFwHWNAmxb7k44L+WBl2KPq9aW1Bqd5TelaACFWvuQ4pmLmhTQQp/yl0F0AlP8DZ4QlMU11VuYSw7a7fhaG5cl+mCZVOMYwFhxsBW8Q4pDuC6alRu95PVlTeijM6/4PjaiflVx5biRZfVJrGxliIkzZ7Ec8tbBmVA+rdI5iHmfRTHCPQAWXagX/2fe8uE7xmgDHi1HnXPk3ld/Ut7wepQcwjbzOZgzs/2ldrU8OZJXy3Vrx5USZ9KYDgVg0X1BjB7jnyO2dNcq/gLFnEINi/hQFfNbXK+Lo+Du1YxVgPsCCPDnUJPD0fyTZqZd9iMrLbLkc1Ol+sRRHSizjNWesNaJt/PO+9aa4Qw0ERVfoOSrNNyqr1PHC0YsWJKM6NgfXb5QlQPE4m+5yognWhoQTznWBZITT4loxdO7XGVMrnaVqRX/xqChiquMSqkCseQHeH/jz91lZEapD6JKXL8u4xRpPLSMdyQjNSXV6Hh449Zm5gtZZ/An7jqNmHhmpmPZdZHVVj+xXPPmc8ppRwaxrH22t+NcciE3yXXxwnMV1/YFpUs0ufe6IQu5Ojp3QD3zZfnSzKqsxrbCVQGdEDZH8hMgJ6nmTWCoMOIAaUEjRr9IKGTKzDp9lPihOxB1YCLr3GrERNxk9hexckgWKypSqkoQ4Sr8tG/NyRSyuyuw8NvQhTsJ0GCMO4JVYhUAqt7aEpFza0uDmty1UERyl9ME5NoxYcywnGQcik7A4X10BpW0ZTAS35QxjhCtv7wWmaYAHbK4GQ2udQW+uBN80bTOlWwV5VZVIdy1at9KM4EGhLr3ZgqbCQERzCSaddocErNxxaa+yO5Ys3q94s/sueTHj1sghpLQjFOvU//+2yTPMp0CMisOynrxQStyowpfB4I8VkZ5wR+pbNiN7aoq1JI83tNlXoSvbUlDnIFKalpCh2LTFkBZfgQGAvmvAkNgVBSY/cxQAGWIs6Ds8aXusbkJHAkSjBmNEVssUMTZ3CPA/2ybiug1iPLESMmnUfQq0rxMs8jh7mOZZa5Ll+bXaLncMpWLkN4kraxv2nOFoikT890t8jHlGaNenS1bOfATr7xIrUT+bqdo/oRFc7C3/wbHYhkIbVr7LQosB+3uND9gxcLw5ZVg1QtT1MgMBWYwSxXK+1mdqjLg4VKbTOei2KB7V2Y3PC/DKjcEfA2YG1zmsR01xkz4eT2asjivBlBmdsQZ7yYcyRoU74X8akD4Ln2s27amdIF7kwkgK85nxIrV4LjHd7Wu0SMgxO+kGv+0dN5bsES6jIm+8uQQF/U4zaKP5wTSif6B/bbti/ei8QgTtt8BKDlqls64ZVRHkqIpq6T5LTXDZmLOalG4Cnld8mPuqbIehVwbDGh1NEXhEiBb5rxOPhrZ/Rl9iLyhrSETVywUGpt9YjbszHYWHgSo2wFynfBptOfpLoczujQzKa7MTC6VofCo7tV9dUMRzLpPAMMWI71uxjOiIYz9oCkeghifPBLjSpSY6FRFsPHoAiIgbVwGmSujqwCjQi+Tg5zK6isATMhLasj8rr/B1uyGVlAh16HTl+qailAyjjq6oIymUU588dTguh7JtwZ0uOVrFSUowU+KGeBbxyqBBqkKwrWfXDOQ/jUUN4rBQLI+WUc2jR+9QZqbj2QiQ0oJkyLPC2dwXbRUmAalHLjtQ7eKYMr2jaBx03A/xJDSlhh721jcuS3ikTcfc1iNpPfNQoj9YRjj/eBWgCHXPQzWjpe0hQjMXZCyU+eWSUO3UBI3EWzIl2W9+/uGStL96iEAWJdRjPvEI317FMrRzN4LGrVCUEUXmEKuBu22j4db5OaH6k9rhFJuqwkME9BEc8f4KU6bWpnki662obOgfDKAQp3Tbr2weh+IWrJ3USduSxw1wVU7X0Tnkgu/ESFqDfkPRkLpNmYRNjGAOl5g95AocUi5XB14wOZWQ2mlOs3ujXwxRfXQtEEaoupkpm+q4mrToOZlJQnvFpE+tdk/lKUbW/Ey/FQBXkqVgmw5pKtZUTZmyjwNQd4kCPkFE0WhdiEdkts846DEh38W0rUQiQrT2nLjNMgYri5ZFYXer7oYT/WeOLGqWScg6qzYp3Q4lkh81eOgAnoko5IB/4xM+P33ZEI3aqC++dEFoY1Uq++6LS0afg8sC5KMcwNpkv92XVHv+wxRT3FvupHSrZKdCw80SKvJSXWEMaBRN/N+4dSWbf43w4hnLNF0C6jqVVaeogx3MCYMtk1yiUtxTST1WzF2EQ97zXv5Kzxx1ywojPKJjtl4pqwxFoeS8fpl9rnvMC9oVDE3ek/GzpHxulVm7mbq+P6U6TwB4JZzHITCvptZ8aMKh5XsB0ejlMWno4kkTQVUbRkSt/xd1waxhkJTlDMpvVFXaJcywkuUGxfuSvzIDTsmZK0fgyJxk6pIn+bbkgeaJcaq0WCdG3O2uVbfSyUj2AN5f2fQn/piverx/RFEwG162cO9JYIqwnwOdcolWelxgLvWZNC7mgi5wawzZzTIGrB1VDTa49sxcgP6Vntg7W6GEzW/CREwlsvwQsjwXTLsp3wCxY4IM2Cg0OgtbOYGWg7b1lJrI9Wmv2QP2INtwKscJWjfgMIErJbSQvWAAU13TRaJpzpIGdkioBkZ+0EZJNS3Y5VAEH+6/tqzyAs97m3ZSWw02JfEhtR5Nh7glgkiy2servliYyZ+6baOklLK7fh1UJ4XWuu21BLkYrJYSiV2a7Osdu86BIHKic3aKLoZVUStM1THHq6IueJbgyrmzdR99IiNlG2AxyW0aeJ+VhQNkrr1sErxudUkE0MxI4GjXJxbprc2PoSGpwC3M+ThyTgK9eZRYjneN51XpFmWLCJrgHq4cZtSs0hldzL2sKBXEWqNGyNedsMDiC/2x7HjRi/vF6hiTBfR1yKa42F+bd9yHskr4BjkEj6UScEI0rUWawK1swBt0Vqfe1jytPdnu8+m3H0kU/wFu/JE3S2gj7ziqFoz987wVBVbxv31dxyyWTTDJRsaunLI+A0WRHZWlgGiQOlLu0GgxOaLNyQuQcPzncAw/tjIMlMMJNVHdVo3g4+bII833rR0hiM1GEiTJzx4nAN0nlWOglbDV9BOlQn9uzzHLRxdII6asNOEgzu7uBs9F0CXfTEW+3ZvhtZ+u7N6D3cWh4GbhDgECmTmE2Rj/WLgqkk00bbuxH5FKKQisx3r78dqQ6U7xgn49IO7IRZbcq/cssyQtqMw/wGDh0U7KuJdOpSUBWuxSVV6wIjbl7FJdfpPzQf1DnFXJzpQOXWi+L1qWO8nP2dJClWWs22CdjfdAaD9NdOGw/qqwRsHDZPpJFd5zAw7ouIlb3E/yaoTTGLLW88ikrsYWLgOoDLx1mwuM+4wwJJSQees4oYeQtD5IXEWfTwAt+9AlGBCP2wmPvDywhKaip5yy1tG24aGGLPPDN4XH7QVy4OGZu6rWKlhU4XaNp/+6PgSzNwr1Zm0ciCDWtUDf1JRPtZ3ZeTctWj0i39imbKO42edI+zYKjF5yRgeUqHjJleaSpGaJERlQVNpOZVBGq+ooY63YNj7U7Vzl2z1pc5pGUE1vgs1EHm0UIVX4tAA/I+lf8i21Rmthhi2WG3EWVelVds37cg9xfmUWyqe/ludvWL211r5RZsOPlxygWEXNRzkDPaoqqPp0xoktbpiBh3qNOlSIQ+h6OXXakt4QdwtfVJ8sxYETvCD3ghwL9j8EZF8IiLZM0RCjrP2dO83Tfe+nKn9Jr9gqGHdDdNF99Q/lt8tVC/9ybjKWjWplh+aSZPHa3a9wHw5fmgmtfRvKQvGRd7HeJuVlC/1pGNICtFVeSyXOOncdXBu8c8U/9zgnxqINT4gwoF7oVQcGFfEA4e9HtoPBNl+p+KgfTO/GDxeCcjCULje15BbMzDET6TWdsv0ryk+c5MVvQRtmQUT8lECU1ehhVUSAClMoqXcvP6I9j4bbgskRK9NWSzqjlvBMrQqHsfUXrOSoY3VSyTkNyxPc6znrKRku9yO80HaKy4rdSqvJe4K+HcASOxPPRlSwPtXQidC/xrJ+Ceqh/9qSSZSOSKy3h+EfZhAkIetWq2/w4+nRNSR0bq+aK1LSG1WfLnj0mGy4osv9ssv/1/cOoRR/3jAPf+fjtQ1I9jMPvEUL/TUoa06cdDRbdBLDF9D6o1HKuKzByQ1Gs8OJVPO6XHJeGXMq+tqzKvr2kW9584VyX8UUAAjFrySoFCbDRm+guBZYBOpJVY3SQLVI9CH7OnLXG/IqwLWo3nVCjXwZdrVmfqX3MnKbb4GEhnZueXh/Z5XXbuNcVuVuDErSvs2NLn/0llJU4Zl22/K1saXhjyJKRSyS9Phtl8raQT+Sss7syDSYl9Tnt7tm/I+z2hQnleU15/pYN1zz7dt5oNcR3pqEOO6y5H0Kz6pJ98k13rh0p3Oh3GXR0snb7/pRRN30XrihqubGcQJ7T7itDykg76tnpX+Q82TvGA9jWa9h1a1SUdL0mKEJGWVI+eAvwf2yd7VgyM/KUibUJYu+GlHvhAUhDLMJ8IJmdduCDFIPQvxJfN1jKjvyxpET8/uqCXcGzjmpW83O/piYsUq8Lozrz1eGq8refGRdpSjl3jd0bxoRDcG4Y+SC6E1eRnStY4mU7onmXalkV7qu2m3AlsydQBb/C3A1M1J3QbUToZ1KNT+l7phpdRtO7zQly6SfIKjXDNjxAtT6jmml8mOeZgp2Zl7lC6qGMZWe/ETrpNPoi/zyQ7SPIh4+oBCXaAjqOmymhSpj3156Yw1X3oW5WW9O6ITKuCBtMtHp+D3HPy50UPAXPO8FP7GXOfiVvqEJ3tAKBjDLMIVcJBvFvlgjGHyUIdSpZ7y8BkmKbpKnxqDTPrE09RC3Xc0MPJTP9ek1Gg6IpfHYbCwewMpAuAplxT4lhS9bxRhZorltzw6msfmWD7lgGccyU/buGjiB8blu/Fy1FyiQAPx8NZNy+Y1UumHoYfLucH2vBqz6oxwPN+p9LmHzQjTKz0hAXLikfx1DB2zvOjhm6bQIv18gz/PLEjywbp8eMOaviUN8bw/EwsyAn0gGXlLtQKSsBp1usTSTkV4MDR4V7D8q98Lln9PgHwco/Wy2oww+fYxVPqME84pkjkt9o4S7CHLjoNiR/74pU0sKk2GDVPxox8YDsiJylM6x+vg0rOC9lSy8WzNficJAzPj04PXgbpMpx5brBwl27d0AFvO82B0sGywpQ6W1fdsd/dyB4NlUd6wV0heNo930OMvRDz7QyFfJ1hoP9Wb34p8yQGvGuFbAok7ITAknq6oKHfzovuCp+oCihqsjDZuObqlIYA+9gNEi9z9fftpBJrl8GVH4k7hDXfODvSzKro8zLQ40il9jb82+BrHnZNHcUdGKYt59FVzhK8lR8DH824XOCVN6V/iPzhDP2Qw+xj0ftA7E4lZVj5hgYP72bC4yBYKQ1PDN8iSOFngP247yB2mHeQMt136DX+//JwhpqWREh/uDWv7TzcOHXdlqbpvzXgDL41dyJrj15VL3w1M+dBHO9ME9yejq1RC9qaCh2/KAmmKl2HkXfMWPT2i0jOepjIo2LI2rEjmmZdveKRntULHtUL4kuQB78ylGUulgekgH86lZyYO2571yuaeLnME5eefBfjiV5l7oHPX8vE4v4RG5o8Dhg2fNSKih2w+PWfpBUv7lsiOrGypyRbYiNg7cIi0ev6C2HZ6/lKDTp8XL8rRyoSXDvCN0a9x+t3ZsJn8JU/P52rzoTIHPL2Yq82Duse3ZxPacsWLR+yV7hfEXFIZQijtn0AWctNvzl6Ts2Sfh4UvjQHp5UueSheJ9BJ4WT4nN5x0AOLkvvoJcuP+3LEruu+59/as4Ah7MJT57pwZi9bf97h1TyvZ+0awazvtw4ZQ6/y+tTT04+9qMaqsK8NDZ77EkV6d6NcrqG9etZQV3DApRGFRypBF051KVQsJGfkxFLqFqvjvlNilCWoLxMgh9WZeKh1Ac3xR/aKMs/muIzONOayRtNBr5IqgGdvzpF63l9Ccqm2foegG1XCEPB2zMfF3OtMd04gNa6Yh/cJHTG56g9ntYjQs3ajVWGHZQKqHudUJ44a5Yp+TEqOTBqd6B4by1SUGu146sSB4pWXOspXyvsZDG2m16q3UrZ/3twO1yS7Y0Fr5IhAkui9RXp24AfVVgeDb7/Xd2IY9zbhVdhtmWAlprQpC7l9516XlQB5nokinDJw2Dd9wJ49I7gY0BFRtlAzx1U9vUNzHJJL20xu1gm7a06qxUHZ2nfcnl6JsQwlQ37mTR4FGLNreBbwMRP+9uBZ9X2Zgd/KX7FL9njISj5o7LxVEu/NN7mRhM6tuitIiURUAJXXTGC82HW0UvxbrnUrlbJ84bn3Mdq7eF5fUutZTd4vf4W1vBCR5K7UKqVjRhiuVM13Wemd9AV8cgsUZX7wXg2x8higan00uI/mp+e53/t5PbzEzK8LI1NlHpdH9mkunutIrnk5f0ksNfvp93ikVPE6n9oNk6ZodJyV99ReUBvDkkOdAvA/kZKsBmhNjfY3qOwkba+q8Zhu/VGlKrc3zVlsyvzVElG1eXuJ2VoMQIqWEqFKvKtits3TD6PMa+6peG8RowOZ6XZpgnYY0I5PVsgLd4JQa3KhLILbQNzNTyXO1fC3Flo+qc3zXXQ+iw0z35c/bbpmqn+BOX7N0E/Ztpq1ryd5dQlGjoBNt+ZTCUMRhKM84j71LC9xrlEukDwd0mNKr50kpbFiXyyETP+V5LxQk5v1anVdVbWC9GU8fusu0qcgqPe4FdEA/UIfT5H7OLc6kEy+4xaJK0lMpdRlYZmgsGwHVlmBn6RA1wXVmpeN6pS2WvuHpJYJ6ebvA0gH9mpLtJN36xRdI5H7zS5+4Yi4ppVVJbJsjg9RosLikSVI/tEyF+5xGkC7+5UWZpH6ApKW7eMvTbR1loDLGquimFQgtvFkqhJHi7BWzWj4wR+H3021CwNuapZcTxiyNbF+9pUws72ySCTZf/mxKXL1H5qVGywAQ8EnP0AWW+ravkqyeqegBo8fp7KKHKsmaqXcsfc/SDyz9yEHDVYQnwzKusfTdPOqO7+ej/QBGC2k7UHYeNcaP89FhcA/wWlqX/gbyAb25ZG3VSZ/KN/Tmkh3bOVKinXa4Bs3tD/pt7LT0uf5uPQrKNVlL6rB0ldx5Jau6yTeLNWUe9pLdAhYlh8gxmKHl1oFBxvSqmOsEAZaeYmliHfmUdcvSXYYBx/SiwNIzYJJWYceXZJlXcjHSCPUqA5+QlXgOYMTIKWRFZqoAkNURgam+b2UUFIKhrPtmDiDWdY+tum8IaPU9LQN9WtS403CWnMpjknRnxmF2qoNNIZvWRauC6o4rqO4oQXUHJcZOBXmRIx+muzwaraa7FqfT0KKFhLxgGugRKlQCH6afWLpHu8Mazj1OK/yYNnCPaNe3rdNIuTKwEvlup59eRHvqaCor5T2AJtqbTz/pu5fpp5fRfqUYsAUstm8X23sRKV8jGEzZ2hnAMp/ulcVeRoeVYtgaFDtUxSyT/kxMyKHcGizMpdmqTCM7KCFkTpmdoJ5r5dRo3282Fdj9pPtkKogfYCMggvlt+0Cp6f+WlYA+S9uAZiiWfcAd9Z/aCch38I6WHmwZsLixMqfc5eFL5fZPoq/fjDv1Zz/6aptdpR9wNQRb9AqKBbMR4OrQ0VdpHG8KVVVhzkIH11iQwjlAQpw2gAQSrqMvjJhps0yM1ToMy9JfEIKp3mxLs+2XCaItRfygV0zLp3LdM6dgvqOfyrXl3jv8JdKDUoVXWYeVjQbp6VAS2yFsOWriDpW6rH5MOWXiZzaV7k/KlaBuFHCSeOMeWFXtnSSqot9J321HQgz9zpNZm5atLVcSm/tu1uzTz65q76r15lTks1LwzRkrKPmQiHKQ1vTlpyPImqTyAHoIAIGWsI5dyHNYWYhhtOACD75oS8QYwoW/0O48DSrnNnqmj5p2QSW+HsHW9iGH5MOhM9Yv3M7y0yPa544UyzqS+xy286Xq6vFPVaGmRI1cI0nZoB5zW6ZCmI7l2I6bX2yHdNgg6ubGWqQbLQOW7pbx2owoN7YhubxfqSyAx9KycexuCpr9ogo0A1JgYwSsOkVGAD/k5RXWRviUVLbCbZAqNzcQckTrQS6DQzLoxbDt8klYO7V8KXMFo0lahIaNeo1D9mpDNu8pqKn7yqFIaZsS77ndpz4PdZ7XVjVPWbbAsg7LuixbZNkT1DbSr/r69lMpFadfYUFli/LRbEZ1dIklKQlDielc9kS+oy3bC/7n0CzvxZSvgIn3DWjV0h0AmD2ds14JdwYAoh/kL81ZD4Yr8KVnOfpeC1ikKCT+9mxpazDdqC0fR7cXrzMneDb8P4c1GQrMUYXsZwlh76tc27E16ugTqUfy1XQLlygdyrfTLQRGdLQiVn6ZK0XltMh7QNRoUL8rUUOviVpTSjxVTLq+7jbjrJoc7RQlUqHlTHlblHnO8zkNWkfJMG2hSOP/2f1ycPasJgf/Ob9VxDC6v1t8QFx2+0Op30xp3D81bknoLy8+KsWAaWVAVnKVdBnf7Z6ucdNZs+Cv+KRSntFW4vuZPnJAh+P/6WbQzDH1Faz3M2dEiq9UrRwVHZfp23tOjvU6n0w3HvSVw6ZjMwHkRE0CdYUlaLw6LOGOmVqtT249wmeZ2Rzt1bCcypPsZbU/YtpNc1ib2zvWQXlAWbIYIpu7d0xLrbf2vWPbvPtJ7X3HUqCcX4QdkFE9e+vAvU+WmM53YQeUbc7YPO7lcDqgshT7HbdFcnquOBVazmIyKLtU0K1IVSIWUBxDp4z8bDkow3nPjBywzrXzfbZiXu+86wbKvc/UyZWyzp3UVWi95j++qANJn1tcJFsmMGkI1s2Ut1ycm93KXJWpBa15a8iyIRKNzBpiSxgRh+56lpcPshAjobjRZ4asdROZkJqZDuKM69IXr9mCCU2jQnWeS82m4sYeL/KY3od+2263atFUFefLVhqv26Kdr7Pg3rEdBHi9dqBu1zpcdEm+sqK1IeM1D5M1GKWiMGLGYmkrKumHLkDISA6DewgnozDo5gK73gxjUE6G8b4Qg/K1LvytU1f1Dw6/cdSx3qox8htdi+ZZZN8USOC7bAt/W2XNW5R0g71Gr5r3ZImq3M6H6BgKI2xpF21166PhDNOuxZ1aA4DJhBU3mwfFY4W8ytuDWrB4yA31gaaGh91/H8y6O53BGtn3g3DBD2K87baEyuENEXw8lRdsFhxyW2fR69KeaOwtt13r3MJOVdU2WLTpVJMGmmmlmkkNF33sCqq9hppMXnHEp6MUDsuLEOhEHK68rN0pdGIR2Y8LhyusI+9GQWEcLQy72xhrLUsfEhGh+fpK40TeGQzByVRB2E7JkeKuNwmzrBLKXfsTNrHkzHoaL8twd+J4ibBp6Gd+1gvuCcVnxdprCsVnRepTofi0csGy85IYNuefsCdAB/qZ9OyCZX3nsZbNeVAc6K0W5y5tPp+dqydc6HRBPvyEMwpMuS+StfzWzy6gUtbHPxdz2HF/Ljt33lQJ7qgLxWW9+Y6sOd9hjWMvYwtC8S51qIMA7h/vH7z+4K3tfFjz5r39vCimzAu9kYyMQDuEl8fxpCgoYPTsFhdVi2ZLgAlSd5MAwCfBHVUB8O7MoITitjeeFYfwfycWYxP9XfrBThsDV/ooM8kf8Rn8F/tBItefvEuW91FVzMIiCjOBdy7de2Vuvt9S3/YbM6fJhXmeJhtU7H6d9kKw1R734ov3wP5r3vBZXim/I6MTbIh+CPwzQP4KaOgLL/lavjCfDfkPB9vBT5VxxbMhKPw9+2W7+S3ZJgLw0m3/ry665EgWdB8oVivWMBSvcnrTo33ZMW0/GC09500sDD8p5bys1MNpy7zCjRKbIsZUscZKBjU86X7jvJJFT7kVzpa0UiujfMIcA295o+y+d3uAJ664t5RUpJBopRL6KxNGH60MSAGfDX4Xf0iM8J95tyorMKxU2p+ACC2H40uXOZU94j4U/9ci5wvyMlyCoqrciAjRozJauQ2ufMzhzplqHJh6ZZFGYU+Tk668AMsUwv792Mr/CSWr1M+9UQ92e3IEcZMIHan/kFECYqTTzZu8n1Soscyo02I2dkvoSZw44XbuJ8BsXHpTQmUZ5cwhPYR5Iq/PvPVlcQb/kKMd/Jv0Chmr7S9MlAHJZWvjdvPxxsKy8tl7J5lCdbYu8aTiNKarYvJ8asEnpDD4u0h/n3wLmmvhgYOqdP3gSjrURnrw4CoS8Y71q+lVFdGT6kavnQ/ssyvx1Rc9dDyQiS1G/QZNpAK7owEQ0yR14Kuw7b5Ix+vjgi662ukFvvxGGdK4dVrqudWmnbCb15xawezrpi6uZ7Zv2xArN4fNReN3Yupn1wafM9FWHltZL75lN9wwmvrVv+RUrhwNYKg1OPvGnxtUyL3bpt/T6axCv3bMoXpf9EAN9eeb/gQ9yGGjaDC53A2T15iurA/P/OA32i5bEqM4HIqGAcl95k+axHCbI3xCoOL90/BS04zHlZh5gog5ryi18LUc+ykl570krxO8dO6Fi1Pe/J7S6ownlE5Buqw8n3RqPe4E+R1pQPiTWURar9O5k3KWXwo74QTfg2k513VqeKw/M7VaXWEGt86zTuT7VUXgfMdwIxfMxibcl6Gqbc3V26IBVprqeJVSatSVYmVHvzUFkvO6hRXBJjcn2fU3s3wwY+LLRHOdXX029Gjz3nfCufaf3bIw4YYJQy5w4Gtcn5m8mBjSFVM5WcB6bPZGniwquI7poUEBdnmDLUXmFICkd08oYjMa62YPefNmKgxCVg8cSVwd31N2orhVGPIDt6t1aKayWWGSs1WVJ2JqxkQqd9CaJO5AiNFST8fK/GdiqTuG4mofVM8NhtIwNNtcOHtHRdXwlO7Wq8b2/FpXZNRHZOuPUxnhRCeVQYsakk4TMQ5jdTamH3Gw1ZL/HWVXqeEHlcdxvbOwL5+Msmw7LJvyW2kxzi5ZIqJJRlc3BO4VFdsxWmzoFs//Aw==]==]},
{".slimeos/lib/apps/installer.lua", 9923, 2254416502, [==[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]==]}
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 12322, 1467620655, [==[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]==]},
{".slimeos/lib/finderutil.lua", 3821, 3239436977, [==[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]==]}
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
