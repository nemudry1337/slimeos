-- SlimeOS Floppy Edition Installer
-- Installs the compressed System/Finder image on a floppy and a tiny boot loader
-- on the computer. Existing startup files are preserved as backups.

local SYSTEM_LOADER = [====[
local a,b,c=string.byte,string.char,math.floor;local d=table.concat;local e={}do local f="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"for g=1,64 do e[a(f,g)]=g-1 end end;local function h(i)i=i:gsub("[^%w%+/]","")local j,k,l={},{},0;for g=1,#i,4 do local f,m,n,o=a(i,g,g+3)local p=e[f]*262144+e[m]*4096+(n and e[n]*64 or 0)+(o and e[o]or 0)l=l+1;if o then k[l]=b(c(p/65536),c(p/256)%256,p%256)elseif n then k[l]=b(c(p/65536),c(p/256)%256)else k[l]=b(c(p/65536))end;if l==1024 then j[#j+1]=d(k,"",1,l)l=0 end end;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local q={}for g=0,32 do q[g]=2^g end;local r={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}local s={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}local t={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}local u={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}local v={16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}local w={}for g=0,255 do w[g]=b(g)end;local function x(y,l,z)z=z or 0;local A,B,C={},{},{}for D=0,15 do A[D]=0 end;for E=0,l-1 do local F=y[z+E]A[F]=A[F]+1 end;C[1]=0;for D=1,14 do C[D+1]=C[D]+A[D]end;for E=0,l-1 do local F=y[z+E]if F~=0 then B[C[F]]=E;C[F]=C[F]+1 end end;return{count=A,symbol=B}end;local G,H;local function I()if not G then local F={}for g=0,143 do F[g]=8 end;for g=144,255 do F[g]=9 end;for g=256,279 do F[g]=7 end;for g=280,287 do F[g]=8 end;G=x(F,288)local o={}for g=0,29 do o[g]=5 end;H=x(o,30)end;return G,H end;local function J(K)local L,M,N=1,0,0;local k,l={},0;local j,O,P={},"",0;local Q=8192;local function R()local S=d(k,"",1,l)j[#j+1]=S;O=O..S;P=P+l;l=0 end;local function T(U)local V=M;while N<U do local m=a(K,L)if not m then error("unexpected end of compressed data",0)end;L=L+1;V=V+m*q[N]N=N+8 end;M=c(V/q[U])N=N-U;return V%q[U]end;local function W(X)local A,B=X.count,X.symbol;local Y,Z,_=0,0,0;for D=1,15 do Y=Y+T(1)local n=A[D]if Y-n<Z then return B[_+Y-Z]end;_=_+n;Z=(Z+n)*2;Y=Y*2 end;error("invalid Huffman code",0)end;local function a0(a1,a2)while true do local E=W(a1)if E<256 then l=l+1;k[l]=w[E]if l==Q then R()end elseif E==256 then return else E=E-256;if not r[E]then error("invalid length symbol",0)end;local D=r[E]+T(s[E])local a3=W(a2)+1;if not t[a3]then error("invalid distance symbol",0)end;local a4=t[a3]+T(u[a3])if a4>P+l then error("distance too far back",0)end;for a5=1,D do l=l+1;local a6=l-a4;if a6>0 then k[l]=k[a6]else k[l]=w[a(O,P+a6)]end;if l==Q then R()end end end end end;local function a7()local a8,a9,aa=T(5)+257,T(5)+1,T(4)+4;local y={}for g=0,18 do y[g]=0 end;for g=1,aa do y[v[g]]=T(3)end;local ab=x(y,19)local ac=0;while ac<a8+a9 do local E=W(ab)if E<16 then y[ac]=E;ac=ac+1 else local ad,ae=0,0;if E==16 then ad=y[ac-1]ae=3+T(2)elseif E==17 then ae=3+T(3)else ae=11+T(7)end;for a5=1,ae do y[ac]=ad;ac=ac+1 end end end;return x(y,a8,0),x(y,a9,a8)end;local af;repeat af=T(1)local ag=T(2)if ag==0 then M,N=0,0;local D=a(K,L)+a(K,L+1)*256;L=L+4;for g=0,D-1 do l=l+1;k[l]=w[a(K,L+g)]if l==Q then R()end end;L=L+D elseif ag==1 then a0(I())elseif ag==2 then a0(a7())else error("invalid block type",0)end until af==1;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local function ah(S)local f,m=1,0;for g=1,#S do f=(f+a(S,g))%65521;m=(m+f)%65521 end;return m*65536+f end;local ai=_ENV or getfenv()local function aj(ak,al,am)local an,ao;if type(loadstring)=="function"and type(setfenv)=="function"then an,ao=loadstring(ak,"@"..al)if an then setfenv(an,am or ai)end else an,ao=load(ak,"@"..al,"t",am or ai)end;return an,ao end
local bootUI = {}
do
local logo = {
"LLLLLLLLLLLLLLLLLLLL",
"LWWWWLLLLLLLLLLLLLLL",
"LWGGGGGGGGGGGGGGGGGL",
"LGGGGGGGGGGGGGGGGGGL",
"LGGGKKKKGGGGKKKKGGGL",
"LGGGKKKKGGGGKKKKGGGL",
"LGGGKKKKGGGGKKKKGGGL",
"LGGGGGGGGGGGGGGGGGGL",
"LGGGGGGGGGGGGGGGGGGL",
"LGGGGGGGGGGKKKGGGGGL",
"LGGGGGGGGGGKKKGGGGGL",
"LGGGGGGGGGGGGGGGGGGL",
"LGGGGGGGGGGGGGGGGGGL",
"LGGGGGGGGGGGGGGGGGGL",
"LLLLLLLLLLLLLLLLLLLL",
}
local palette = {
["L"] = colors.lime,
["G"] = colors.green,
["K"] = colors.black,
["W"] = colors.white,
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
for cy = 0, 4 do
for cx = 0, 9 do
local p, cnt = {}, {}
for py = 0, 2 do
for px = 0, 1 do
local ch = logo[cy * 3 + py + 1]:sub(cx * 2 + px + 1, cx * 2 + px + 1)
local col = palette[ch] or colors.lime
p[#p + 1] = col
cnt[col] = (cnt[col] or 0) + 1
end
end
local first, second
for i = 1, 6 do
local v = p[i]
if not first or cnt[v] > cnt[first] then
if v ~= first then second = first; first = v end
elseif v ~= first and (not second or cnt[v] > cnt[second]) then
second = v
end
end
for i = 1, 6 do
if p[i] ~= first and p[i] ~= second then p[i] = first end
end
local br, fg, z = p[6], p[6], 0
for i = 1, 5 do
if p[i] ~= br then fg = p[i]; z = z + q[i - 1] end
end
term.setCursorPos(ox + cx, oy + cy)
term.setTextColor(fg)
term.setBackgroundColor(br)
term.write(b(128 + z))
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
cardW = math.min(termW - 2, 46)
cardH = math.min(termH - 2, 16)
cardX = math.max(1, c((termW - cardW) / 2) + 1)
cardY = math.max(1, c((termH - cardH) / 2) + 1)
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
if cardH >= 13 then
drawLogo(cardX + c((cardW - 10) / 2), cardY + 2)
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
-- SlimeOS System Release 2.0 build 75
return {
{".slimeos/lib/apps/calculator.lua", 5867, 3339725745, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/clock.lua", 4393, 3547871485, [==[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]==]},
{".slimeos/lib/apps/notepad.lua", 5525, 1761233744, [==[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]==]},
{".slimeos/lib/apps/scrapbook.lua", 3191, 4132973835, [==[pVZtb9o6FP4rVtCk5MZkBLStamumlr5t3dbpblf7ULhSIA7xCHbqmAZadb/9HttJCO3etNsPlJjnPM/xeU0mZlGGIjzFMxxjSoIgyMxRQjjLDqrvKz5TTHA0dz2WoDhIxGxVuE4xk1E+FWLheCqlHEmqVpIjyuPKMCXOp9HfRx+Pr64ux3zMrzhFs4zlOeNzlFOJ8mhO8ZgvaK7QlKqSAktBiwLEikBbXB9O0PVwgpBh1vACDv2PUaHoBHFamjOUSLEcc1T/jUBjKiIZA3Yk8g1wjFYKPk9oNjEW8MPriQWrlBVovmIx1YKnMVNoSfkKlUIuCqSEAEe+pJRmz//Jn5+Iku8juLjIssCxt2QkQUKiaSBpFH+Ophl1I0/I+/ThUfi+up49WeCMTINSMkUrPGY6sgtk4mhij2hWwMUIM/GsQguG5hGwicUC5zbejdLS5VhUYjm5f0jAvxvEuMuDwBlzx9ufLyM1S13Hvf53zCd/efowFoglnZtDIix3ft3J/XBCbqwvlk4Sx9F0BdChm4bn2SffEFiQIsVBmbKMdtRQIMOL5Dew3OGVB5pMu1+fqP1iNXVD8F1V34UfetWNJakJJFHGJfBW+qHfUY3Lkki4IXKCwCJ2tJSOHWrryeakCnDeqt4VuWfxmnTYsIcigIU6yz0skoT0MKRuWRCGi+iWkq84pVlOkggUH5okrIIojt3bKg0lgUilwTJaw/1WATB7Suc+YLygUrkMl1iJQknoDTDyDASAIAefhr/EPWw0jJMtnZhmpjPZtbGamFBYdkmX4pYCu5U0n9srUdfKhLjDPH27AyNIek1cWipz4a5BxRgbBUtmKfx1N/SedZgfGrMdv9tePyrUjetVkbdY7ZVzrpvRAXcMM+TzOeSzYxshDmbQZop+YTwWpXu/gP+kNYmwYiqjMHe2J2uyhzdkgEsyeIlTEvbxkvEvZNDT/y/gR0kLdqejZTOICwUCZIUFP5FRSWpn3Tt8VCXzGI/I0X7JYpW6Hj7aTymbp6pu7xMC1zraT1iWQa5DDGgMNYlnIhOyCKZZNFvUD9Aliu6Cwx+CM61yLqMNGCi6VsbAgRn5m/AXAD/5PehLv3NiyIe/S37c7RuD1780sFG6JduUo1T3VlP+dR0L6XxOKWpyiWBS02WuNmY36MmOCrGkSOtjW5OwXmaL7YoInErtlCzdW3wMRWqfz8ioO6iqXXeBLlcoiLpFe7hz2j3zPD3pzkmIz1Az2y7I6fW5bywm0HMXVnebEP8cX/wk1XVjganhqJupjiLuY2c86P2sWtrm/tlh5/QRQ+ifaY7wVxyNz6NuiF2nC2tB0tw99p6kbNfWxuEN4UK12raZPt/Mq8OWHGqiygY4FMypatbzZ43wtG3bUV0K1fO8pf20+HuG2yx4B79Bf8zzyvLAG8L/oekPDI1+xfgjGsgITJyRrt/2yHmLL1tD5y4ooc3ugrTb1yVwSUhok28h70hnYzbB2yGBfqzHtJnC22xth7zZoejtIRnUUBjy0CP1D0Py0n9nrgKYPfi6RYW2ki0Q/Bi1/Xj/o9qAIOjisKJ7bRNOvlcbAOS1qN6m3LMvPLXwe+vckIS92s3wRTUJguIx3Xvvidmr2qwf/sSsWrFa+xFBf9AQvKodbbC21ZHN7Cfz0thO7QfPJqI1dWxPf6iK4ZJu2ni9fdGakAXdQOHQRH03aTVA6sraTdguYJXXv37PiaeEsG9528L6Gtr3rGqLbxd9daDkyjw/eK3D+X8=]==]},
{".slimeos/lib/apps/settings.lua", 6350, 1648405450, [==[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]==]},
{".slimeos/lib/apps/slimepaint.lua", 25440, 3107484448, [==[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]==]},
{".slimeos/lib/document.lua", 11567, 2337690180, [==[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]==]},
{".slimeos/lib/gfx.lua", 16448, 1121239055, [==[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]==]},
{".slimeos/lib/menudata.lua", 1744, 1474516779, [==[hVVda9swFP0rws8m0JVt7MEPWdKOMOgCbsvYw0C2b4gWRRKWHNcL+e+7lqyPrC7NQ9C59xx9HN0rc1lTTmhxPrOmyKhSHLKc0wp4kRFCsvyl+JD3xW3ODBw10mhtkFfJzmS5gRcEyxGQxz2QeyYaaBeLRXbJzxpUYdoOcGg1NZf1wWtWFoQU5XXI4Ljj1Mg2pqUwreSB4SDZUgE8kBo4sRq0J60dnPZiGXrQnWqoAc8pB42HIk82mDKFNKBo43kPCHG1Js5Ut1RVUobjlCFwuSBptHLHUifvEVkzP6KZn67NlAqEn+iHHQuARk8JvyY0LDh+Z8cTSycmCOjdutPGobcrBy7mx6Wv+JLjnV0ppsgbGk1P0UE7PsBQZL/LoBi3mlxf0ynO6sT3dQw46TpIkRt0TOykl3wDQzYWO8Vm3iTVmYrGKttiXX61eCKblur9G8WpISlOHT3rWZzf0ijnV0yyHAMzbNUyEe5s68BEc6mZjcAfqOM9O+COfBf9teFQaa4yfKWNtWEr7ebmdal1ogmWPtmxm/tXctsnaGcdig2/6sKmfgZhLdWQdCyC0K7j2NFX83RFdayOrQNO8BwFnMXSwJpHC5KLKG3A3YRTLucOofeytxN5GWKywkAladtES08M+mjpMyJn6efXljrq+I8Viy+Vn7oayMbCaf87+zaGE6QyQY+QyB4sfF+WPmUoW1v4vkyzv6mstPB92QFTiey7hf/JvH1aQc0ojw6WLuA+J7do4pdrE2sOVHQqthVCfJfj43dUZnDN61tjjJBH18/4a8F0rSD0Hw==]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEGK+OvPiC8+i/XOTjpbS3slmeu1EGnhk2z4yuxN1RlQ66aRGCnHfegO2sSCPrtRu1draxd5Yp6OtaBuXZGHLd8T0sbIt+xyY2cy8n31vJyx5G0gDQZvhwGd/YP5vYiYUiHK3VRnXLAA+kaHTL0FbDcWjnC4Vq//J/wU=]==]},
{".slimeos/lib/system.lua", 2159, 1185149454, [==[lVbbbuM2EP0VwUABaktzbWeNLRDTQGLnUqDbl2zRhyA1KJGyCNOkQNG3NZxv3yElWbLTPvQhljjXM2dmqCiTMhUxnFBCiAqHbKNTJ42OUsSxwFkss4hPRORyoSMr3MbqSERC81uvmGYXiiwo6gMPhyrqIlH0eMqMjRaSDvBwHHET1aotHf2zkLdg8rrYvtHUKGNL4sy9kg4ttnEb5YxtifK4zuLd8jdje4Nea6jpkTPH4NdsEiVmSqarl0IITgdkjEuz0fwPsRWKjnHKIBCk0is6wjumVMEKYekwvM88lgZRemD6dDpj0CS4zoViB1SjQcch9hkGZDQ+xa+aeBSkTQE4I9AHYjqBlGEcxRV0QxNiBePfGQBHzNNvKo49ewXmkdRRwaQtkYmBRNAXlPauC+15Y5C3tTaSFk0jOVfdFYTSG4FYF+7waBQX9hvjohFvrPpdlw6shX2BpJA2IK3qfi3eaJiB5u8WKMtFuvq7yYdiTUq2FSi+IuTarKJGclozekbsh9AdCoEkj99pT2/WSVWG5JNhFJ7T36rnL8N3Oog6+Ein281Ah1gddWChE/na/cOAnGvtVFOVWM9rQnZWOlG3F1exrutfCvdyKJ1Yh/hl43zkolzdL5t8Si5z6ORGYC9/XHZx4J3UreUuh5Re1BoliqUrnDB7Fe/JsoMXX1s66ZT4t9xB0bUGGUtTod2FyGRZa7T0SVJlyo6jFRwrszStpNjYQolTu9Y7elyzPf2KM8XK/C/tpILLJBy+yzX0UUuFy2LVPO8c7Q8H7cruiPKb0MwTp85UfW1a3m5LDDMzbm6yFK2Zy0mmjLGI/wobHOMB3hEAc9m5HSmFC/6Ixx9i0v8TpxBs5Uff7z+0FBCvUNz3CihrOqoGuT7S1qKqbI8PtIAXhWC6ZZELyxTJpOa4VwfuxcGX7iMGA3uofkkBd9mfxolaCBwAk907PThFV1gTIQr0o059R69YPtC76SAE7FRVRfYbp42DTHU1nb62JQFPo9taV7UZdHDrWBdOyF+2zXa1s3JPbz7dfQ7c1pJ9TUlbJu4l0vXwPf7hSx2O4hrPvsJTnz565cwWXbeLXsDEXVx6HaIKpoWqxmOG5/gBP9YcPeFnOiO7/gjPSN4f1YDDjfQ0ufni0zxP4KPZwHr0fKKHdxpU8+nwJr74DDNVVt9oTud9+Nz4Y+Pma0LzCR2Hw8OUjqqXCX3uD/8zzNc+euh/CVPaGXL/P0IzwE0LnN2I7sikeIn9PsKV9BM=]==]},
{".slimeos/lib/vfs.lua", 7827, 2130012789, [==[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]==]},
{".slimeos/lib/wm.lua", 6393, 2320396610, [==[tVgLT9vIFv4rUaqV7HriJSa0UO5UAlpKS1voY0tbhKqJM0kMjh1shzxQ+9v3O/Nw7ATo3tW9UmnsM2fO+ea8x3EairghWJeFrMck67MBG7KIXXLf92O12J8kYRGlSePKidmIJa4mpzz0w0mWnY8uRNJrlC/n8UXUbyRp0UgbxVAmjUwWkyxpyKS3SwvPN9uafqnE5UUWJQM/HIrMaW/ttJI/NgOXhWmcZrkfR4NhsR9PpCV08ezKOJd37Q62vcStcq6JcQFCAVk5WaaFscKcbcJjL2+1DdsNH3kF3vpp1phipc0mrXajl8IgU2zbdOn3hnW2SbzimmFHm91YrpjNWNAG2wQPnUCxaWMGm4o6Yh16iCFlS1PwoMVpCHN+O42SXjrN+e1PlshZ8brH20wA/o18kYkBT6LYvH6UebSQRPhZHnDuD2RxmIaTXPYc13hk7huZ5+0LhXzJ3SWzfk4PszQpnIVrHLpYcygddo/tN6KkEY1FlOVOKdTF0bFvn3OzrRDdWPqZHKU3csnG9ly9ECW5zIrKQpst3KUq+1dFGcZpLs8U+/8dJLgWfpockErNOoZjYqckAi0pexhxH/KcA/bCJUwv2eIBTAv/Cu+cHzSQXg6d7EUDm17gpG71hItSjyHA8WtqyfNKrw6nBa9AIV36RGt+r0hd3Gn8YyvkN3LrnjIii2wiq8D7ghL7LjV7MLRRcchLQ+2WT0iKdYMelob8vdvu8pVIopEo5MlYJsvo0mWOHLF8Q/qYY6bgPcmiQZRQ+lViYbXgvHKOzHle8zT380JkxedoJLOS/gZnmg6jWGoz4Siafsx1iI5FeOVg63gSxy9vJNzlEsZjgOG8WZCsJtXl4/MAhNf67N1MiiuF5835ozceWI/LDHnJ3laM94aMB/HXEzmRWr7WO0mU5rdIz7d+4q5U1He8aoTdNYtorvf8HQV1450/I0su/JkHSw/9fpymmQPfTFuB+2dgLHFScs8193yFe1jlPi25p8QdGJUfSvKwSv5oImeEYhpiqTTzJ7MQq4UpLXxCZ7u/56XZbTjkzUaT9Qfc9B34r5CsW753Y5juJ1nrIzbxT3dFxmfH/a8AfdTqSVIJR0suPfsXtnSWko74X392do/40eOjx85mK3hsQ+4Lr9j1vQfLzlrv3cdH3oa/ZVjOqiwnxDJvndRZvmqWkZg5Aatwn3rKsaeW27B/u4f9g6c8+6Fkh2Ey5ws7Y1/ZN3fouK+cDX+jvaVqFNZWywYivbAV53tZnm6jHiJU90+m6ut3VWYRE82BTGQWhU1WREUssaB+aUWLabIZl853HbMdxH8JXHmkhSUdctuu13ZdNlfcKmY3WcAqx4RjiVtFYjvQ3FNebmdDXi6yUZSc4ZV+FKVDlCNNOSLKE5ZRw6fkBLV8/sVVOWXdNOvJLJZ5jtXKC6eygvkJVsKC+oU0DBdpgnmC0OgHRnUyCq8UQT2B8inM0jhWJP0I2rGcKwJ+aQ8mMr0FD1rmwMocMFN7jUyqwmlyKvJCU9TTT+um0l9ee/eBSWG1Xtfa1kqO/aiso5o4ttU2wRVOYlGkuna2yb4bq6HVg1VUQ6LcEhv8URWIHvmW3dBOWGLjQhNFm2MPt7OlCJjYZKLDxBZHvjHgwd8Uf0PL8YQLmt4+zWGV0YGqJLYZiqdcPCEd+wPLvW0ohyVlh991PrMouNj0HLHTqJzXWGt/wEVb0atj9KtMqJBepVkbH67uGtQ3DJa8xZoGGtofEF6sCVcV9m7por+rmv8y5nUP7DsVmzOxzcRTV/R5ZMmBJzotjNabntii36f6vkHbPEVum60VldVn9y4FQAIbK/0Ds+w0edN9lsmxIzq/ufCYLdDsoMEsN8EeDEbUAK1cbaCadJTT2r473LpvLN+3IvVtTZi7mjFpl5uB7DQje5KQKoHijibpNToyNuop+XMf6dnDkKknMs1ZJRkZuwNjb8FEl9ia518vmojb88ZF05DuCwLddus8mexVOLrmLmhDJeQmA4pU3yhRElT1h+lgOd9fo/s+6GZ3b9nC4PJOy6bTE9K4TWPZIxE+Fz1tSiiDQPwT4bN80nXA3sMAU4UjOc5enXEgFCJoyIFZpDJKWHqfytBZNY0D1ShcE8IBFaRLCo4zpsYTbENuu0TSoV6nEw4bcCoD6rFj2VRuld1G6RXlxX41iZpek9Wcs+oHk4A6wdbOoaRZQIFKSQSMnuypR9VidMDEkC+HfNXDFkz0EfV2iBcD44r+swKtBf0bED9CpsQYnGXPah4XQ1f5qc2C5YcJhJOB0agPwCJCiiyv5SqHIm2dyB/MVGqqp18cP4h1PU4QaV6S5uaCpzmZWmRmbWofhuXo3fVDgXb2JcojGgKosVvaW7RSumAgFzG0265xyW81xPpHAnHpi5g6q7hiImZipMrW1S/efCWLxuuknzYVrp7flYgG7bhLc1p+O0p7kjeVBDtD4bKBBNrTpBEqgRiAGBOxSUNBmkhu1TtK28h4ZuTY4/2stV/oC9OkH2UjizJhInXXYBimOpADS/wdFKHiG2GiHJcYTIBIlXYZRGrVfOUS6f2IaWIojT/mJdhdK2q89s3CMF+b0hIlDo2YneUUubnBHomxrkbetno2p/Ke2NkaI9hTKymvTu5KmLimguKVk0ixwjFsiazGUQzvmkTQ7nLK24L+u2aY9h5ojDn46lzqTlQrDlTjFF+lh13/pkOaI0y4qtbWLqpIk7R6Mb1GMZ3QyRSYyf2VSW0N6Gj4r7SvqQYQ03EfOIWBdMMhA7w71sxTDnkiawVUZW8YqhN62skxtbUaEAAWYYiLtwpFaKe4Xga2nSUUQJJxIJJQxkspNUjlJKWTduz/yGRY8NsZ0OGiAjsA1jUuHjSsX33lANYtkm9cTNeCeYioj6W6CTgCxWn+cGCbLyVWZS3Qyw9ARsKCWzZVN+ecC8xvwKF3EW32nGiAqJNv9h/z6m3VmsAeSdJZXSlR9AWChOyZlN1zCEH1K5dGpJN83eZapUIw84Iqgpm386/06zsa6Osg6h/1SlOtuwIXLkfs//PysvzMRlj2Ob+S89xHoKH7/c9taMXnYxGqGW2pMA/FWP4rjXWp95nvvvc5+8HE5d8=]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 6787, 4257482476, [==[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]==]},
{"SlimeOS.lua", 56398, 2577418491, [==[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]==]},
{".slimeos/lib/apps/installer.lua", 17589, 2195708306, [==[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]==]}
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 12337, 2228167114, [==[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]==]},
{".slimeos/lib/finderutil.lua", 3922, 2187265861, [==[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]==]}
}
]====]

local IMAGEWRITER = [====[
--builtin:imagewriter
local a={}function a.text(b,c,d)if not b.newPage()then return false,"The printer is out of paper or ink."end;b.setPageTitle(c)local e,f=b.getPageSize()local g,h=1,1;for i in(d.."\n"):gmatch("([^\r\n]*)\r?\n")do local j={}if i==""then j[1]=""end;for k=1,#i,e do j[#j+1]=i:sub(k,k+e-1)end;for l,m in ipairs(j)do if g>f then b.endPage()if not b.newPage()then return false,"Out of paper or ink after "..h.." page(s)."end;h=h+1;b.setPageTitle(c.." ("..h..")")g=1 end;b.setCursorPos(1,g)b.write(m)g=g+1 end end;b.endPage()return true end;function a.image(b,c,n,o,p)if not b.newPage()then return false,"Printer needs paper and ink"end;local e,f=b.getPageSize()local u=string.char(127)b.setPageTitle(c)local sc=math.max(1,o/e,p/f)local dw=math.max(1,math.min(e,math.floor(o/sc)))local dh=math.max(1,math.min(f,math.floor(p/sc)))local ox=math.floor((e-dw)/2)local oy=math.floor((f-dh)/2)for gy=1,dh do local y0=math.floor((gy-1)*sc)+1;local y1=math.min(p,math.max(y0,math.floor(gy*sc)))local z={}for gx=1,dw do local x0=math.floor((gx-1)*sc)+1;local x1=math.min(o,math.max(x0,math.floor(gx*sc)))local hit=false;for py=y0,y1 do local row=n[py]if row then for px=x0,x1 do local v=row[px]if v and v~=colors.white then hit=true;break end end end;if hit then break end end;z[gx]=hit and u or" "end;b.setCursorPos(ox+1,oy+gy)b.write(table.concat(z))end;if not b.endPage()then return false,"Could not finish print page 1"end;return true,"Printed 1 page(s)"end;return a
]====]

local UPDATER = [====[
local a="https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/"local b=".slimeos/update"local c,d,e=b.."/new",b.."/previous",b.."/journal"local f={{"Finder","System Folder/Finder"},{"Imagewriter","System Folder/Imagewriter"},{"Updater","System Folder/System Update"},{"System","System Folder/System"},{"Loader","SlimeOS.lua"}}local g=...local h=fs.combine("",type(g)=="string"and g or fs.getDir(fs.getDir(shell.getRunningProgram())))if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))then for _,sn in ipairs(peripheral.getNames())do local okT,tp=pcall(peripheral.getType,sn)if okT and tp=="drive"then local okD,hd=pcall(disk.hasData,sn)if okD and hd then local okM,mp=pcall(disk.getMountPath,sn)if okM and type(mp)=="string"and mp~=""then if fs.exists(fs.combine(mp,"SlimeOS.lua"))or fs.exists(fs.combine(mp,"System Folder/System"))or fs.exists(fs.combine(mp,".slimeos/System.pack.lua"))then h=fs.combine("",mp)break end end end end end end;if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))and(fs.exists("SlimeOS.lua")or fs.exists("System Folder/System"))then h=""end;local function i(j)local k,l=1,0;for m=1,#j do k=(k+j:byte(m))%65521;l=(l+k)%65521 end;return l*65536+k end;local function n(o)if not fs.exists(o)or fs.isDir(o)then return nil end;local p=fs.open(o,"rb")if not p then return nil end;local q=p.readAll()p.close()return q end;local function r(o,q)local s=fs.getDir(o)if s~=""and not fs.exists(s)then fs.makeDir(s)end;local p,t=fs.open(o,"wb")if not p then error("Cannot write "..o..": "..tostring(t),0)end;p.write(q)p.close()end;local function u(o,v,w)local x=n(o)return x~=nil and#x==v and i(x)==w end;local function y(z)print(z)end;local function A(o)local B=fs.getFreeSpace(o)return type(B)=="number"and B or math.huge end;local function C(D)write(D.." (y/n) ")while true do local E,F=os.pullEvent("char")F=F:lower()if F=="y"or F=="n"then print(F)return F=="y"end end end;local function G()print("")print("Press any key...")os.pullEvent("key")end;local function H()local p=fs.open(fs.combine(h,"System Folder/System"),"r")if not p then return 0,"unknown"end;local I=p.readLine()or""p.close()local J,K=I:match("^%-%- SlimeOS System (.-) build (%d+)$")if K then return tonumber(K),J end;return 0,"earlier version"end;local function L()local z=n(e)if not z then return true end;local M={}for E,B in ipairs(f)do local N=z:match("\n"..B[1].." (%d)")or z:match("^"..B[1].." (%d)")local O=fs.combine(h,B[2])local P,t=pcall(function()if N=="1"then local Q=d.."/"..B[1]if fs.exists(Q)then if fs.exists(O)then fs.delete(O)end;fs.copy(Q,O)if fs.getSize(O)~=fs.getSize(Q)then error("copy is incomplete",0)end elseif not fs.exists(O)then error("file and its backup copy are missing",0)end elseif N=="0"and fs.exists(O)then fs.delete(O)end end)if not P then M[#M+1]=B[2].." ("..tostring(t)..")"end end;if#M==0 then fs.delete(e)end;return#M==0,M end;local function R(S,T)local p,t=http.get(S..T.."?t="..os.epoch("utc"),nil,true)if not p then error("Cannot download "..T..": "..tostring(t),0)end;local U=p.getResponseCode and p.getResponseCode()or 200;local q=p.readAll()p.close()if U~=200 or not q then error("Cannot download "..T.." (HTTP "..tostring(U)..")",0)end;return q end;local function V(z)local W={files={}}for I in z:gmatch("[^\r\n]+")do local X,Y=I:match("^(%S+)%s*(.*)$")if X=="slimeos-update"then W.format=tonumber(Y)elseif X=="build"then W.build=tonumber(Y)elseif X=="version"then W.version=Y elseif X=="file"then local T,v,w=Y:match("^(%S+) (%d+) (%d+)$")if T then W.files[T]={size=tonumber(v),sum=tonumber(w)}end end end;if W.format~=1 or not W.build or not W.version or W.version==""then error("The update server sent an unreadable manifest.",0)end;for E,B in ipairs(f)do local Z=W.files[B[1]]if not Z or Z.size<1 or Z.size>200000 then error("The update manifest is incomplete ("..B[1]..").",0)end end;return W end;local function _()y("SlimeOS System Update")y("---------------------")if fs.exists(e)then y("A previous update did not finish.")if C("Put the previous System files back?")then local P,M=L()if P then y("Previous files restored.")else y("Could not restore:")for E,B in ipairs(M)do y(" "..B)end;y("Copies are in /"..d)end;G()return else fs.delete(e)end end;local K,a0=H()y("Installed: "..a0 ..(K>0 and" (build "..K..")"or""))local S=a;local a1=n(fs.combine(h,"System Folder/Update Server"))if a1 and a1:match("^https?://")and not a1:find("YOUR_USER",1,true)then S=a1:match("^(%S+)")end;if not S:match("/$")then S=S.."/"end;if not http then y("HTTP is turned off on this server or computer.")return G()end;y("Server: "..S)local a2,a3=http.checkURL(S.."manifest")if not a2 then y("This address is not allowed: "..tostring(a3))return G()end;y("Checking for updates...")local W=V(R(S,"manifest"))if W.build<=K then y("Your System software is up to date.")return G()end;local a4,a5,a6,a7=0,{},0,0;for E,B in ipairs(f)do local Z=W.files[B[1]]local O=fs.combine(h,B[2])local a8=fs.exists(O)and not fs.isDir(O)and fs.getSize(O)or 0;a4=a4+Z.size;a7=a7+Z.size-a8;if a7>a6 then a6=a7 end;a5[#a5+1]={name=B[1],target=O,info=Z,had=fs.exists(O)}end;y("")y("New: "..W.version.." (build "..W.build.."), "..math.ceil(a4/1024).." KB")if not C("Download and install it?")then return end;if A("")<a4*2+8192 then error("Not enough free space on the computer's drive.",0)end;if A(h)<a6+256 then error("Not enough free space on the System Disk.",0)end;fs.delete(c)fs.makeDir(c)for m,a9 in ipairs(a5)do write("Downloading "..a9.name.." ("..m.."/"..#a5 ..")... ")local q=R(S,a9.name)if#q~=a9.info.size or i(q)~=a9.info.sum then error(a9.name.." arrived damaged or the server is still updating. Try again later.",0)end;r(c.."/"..a9.name,q)if not u(c.."/"..a9.name,a9.info.size,a9.info.sum)then error("Cannot save "..a9.name.." on the computer's drive.",0)end;print("ok")end;y("Installing...")fs.delete(d)fs.makeDir(d)local aa={}for E,a9 in ipairs(a5)do aa[#aa+1]=a9.name.." "..(a9.had and"1"or"0")end;r(e,table.concat(aa,"\n").."\n")local P,t=pcall(function()for E,a9 in ipairs(a5)do if a9.had then local ab=d.."/"..a9.name..".tmp"fs.copy(a9.target,ab)if fs.getSize(ab)~=fs.getSize(a9.target)then error("Cannot back up "..a9.name,0)end;fs.move(ab,d.."/"..a9.name)end end;for E,a9 in ipairs(a5)do local td=fs.getDir(a9.target)if td~=""and not fs.exists(td)then fs.makeDir(td)end;if fs.exists(a9.target)then fs.delete(a9.target)end;fs.copy(c.."/"..a9.name,a9.target)if not u(a9.target,a9.info.size,a9.info.sum)then error("Verification failed: "..a9.name,0)end end end)if not P then y("Update failed: "..tostring(t))local ac,M=L()if ac then y("The previous System software was put back.")else y("Could not put back everything:")for E,B in ipairs(M)do y(" "..B)end;y("Copies of the old files are in /"..d)end;return G()end;if fs.exists("/SlimeOS_Boot.lua")and not fs.isDir("/SlimeOS_Boot.lua")then pcall(r,"/SlimeOS_Boot.lua",[===[local function a(b,c,d)term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])end;fs.delete(d)for _,ob in ipairs({".slimeos/System.pack.lua",".slimeos/Finder.pack.lua",".slimeos/lib"})do local op=fs.combine(h,ob)if fs.exists(op)then pcall(fs.delete,op)end end;local usp=fs.combine(h,"System Folder/Update Server")if not fs.exists(usp)or(n(usp)or""):find("YOUR_USER",1,true)then pcall(r,usp,S.."\n")end;fs.delete(e)fs.delete(c)y("")y("System updated to "..W.version.." (build "..W.build..").")y("The computer will restart now.")G()os.reboot()end;local P,t=pcall(_)if not P then print("")print(tostring(t))G()end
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
