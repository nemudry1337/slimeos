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
-- SlimeOS System Release 2.0 build 68
return {
{".slimeos/lib/apps/calculator.lua", 5867, 3339725745, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 941, 2956802678, [==[fVLBbpwwEP0Vy3sx2sEpG6mVWDmX5FCpH5BD24MBs3YxNhgD21b99xrwNihqIoE8+M3Me/MGbUuuEYcCSqhAQM0opXq9rEdTemUNupBE1aimpbaD+KJMRXCpVVdY7iqceCkMcsKPziBhqvNWLFnLvaStMqSic3qC+1OyIWqPyPQesg9J6O0E9+I5NLcz+d2Ek+1IwCuvBcOPLzfXrU2trXVk5ZDJ3Sk5ZvDzFSJTFZGZSZBMQeB+ZtnH5fzMPoETg/rFCy0QQzXXgwBrnhyf2c0B8gOaqF4zQf/pOgdbjPVIo/+b0IJhTT6rykuSQJNLoS7Sr25qajvGsBdXj9fircIybwfvlLkQTRcQWRdyDW9FiDCOKjroWQbZuQ6oC9HBosrGFgOz+TAWxIFbiIbA8s1sHEtZF3zIkAhTooD2Dy16DZl1ru7BbEgRNtOst02+KCI9dDBAabV1Ay00L5vbxyyVF0nP+uPaZnsXpk2Zj5vnV5LBfkdtWm4biuONbyWatEhPMbXJC+Vb3hEPI/CvmqrhSTnETYVrqyvhcDCssiX+/o7WjW/au/7itaoP082fiU2rq1FPlBbEJJTi8Oz8eXPIwxSlw3gsgtfTO8KifX+W4Bx/rMtf]==]},
{".slimeos/lib/apps/clock.lua", 4393, 3547871485, [==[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]==]},
{".slimeos/lib/apps/notepad.lua", 5525, 1761233744, [==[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]==]},
{".slimeos/lib/apps/scrapbook.lua", 3191, 4132973835, [==[pVZtb9o6FP4rVtCk5MZkBLStamumlr5t3dbpblf7ULhSIA7xCHbqmAZadb/9HttJCO3etNsPlJjnPM/xeU0mZlGGIjzFMxxjSoIgyMxRQjjLDqrvKz5TTHA0dz2WoDhIxGxVuE4xk1E+FWLheCqlHEmqVpIjyuPKMCXOp9HfRx+Pr64ux3zMrzhFs4zlOeNzlFOJ8mhO8ZgvaK7QlKqSAktBiwLEikBbXB9O0PVwgpBh1vACDv2PUaHoBHFamjOUSLEcc1T/jUBjKiIZA3Yk8g1wjFYKPk9oNjEW8MPriQWrlBVovmIx1YKnMVNoSfkKlUIuCqSEAEe+pJRmz//Jn5+Iku8juLjIssCxt2QkQUKiaSBpFH+Ophl1I0/I+/ThUfi+up49WeCMTINSMkUrPGY6sgtk4mhij2hWwMUIM/GsQguG5hGwicUC5zbejdLS5VhUYjm5f0jAvxvEuMuDwBlzx9ufLyM1S13Hvf53zCd/efowFoglnZtDIix3ft3J/XBCbqwvlk4Sx9F0BdChm4bn2SffEFiQIsVBmbKMdtRQIMOL5Dew3OGVB5pMu1+fqP1iNXVD8F1V34UfetWNJakJJFHGJfBW+qHfUY3Lkki4IXKCwCJ2tJSOHWrryeakCnDeqt4VuWfxmnTYsIcigIU6yz0skoT0MKRuWRCGi+iWkq84pVlOkggUH5okrIIojt3bKg0lgUilwTJaw/1WATB7Suc+YLygUrkMl1iJQknoDTDyDASAIAefhr/EPWw0jJMtnZhmpjPZtbGamFBYdkmX4pYCu5U0n9srUdfKhLjDPH27AyNIek1cWipz4a5BxRgbBUtmKfx1N/SedZgfGrMdv9tePyrUjetVkbdY7ZVzrpvRAXcMM+TzOeSzYxshDmbQZop+YTwWpXu/gP+kNYmwYiqjMHe2J2uyhzdkgEsyeIlTEvbxkvEvZNDT/y/gR0kLdqejZTOICwUCZIUFP5FRSWpn3Tt8VCXzGI/I0X7JYpW6Hj7aTymbp6pu7xMC1zraT1iWQa5DDGgMNYlnIhOyCKZZNFvUD9Aliu6Cwx+CM61yLqMNGCi6VsbAgRn5m/AXAD/5PehLv3NiyIe/S37c7RuD1780sFG6JduUo1T3VlP+dR0L6XxOKWpyiWBS02WuNmY36MmOCrGkSOtjW5OwXmaL7YoInErtlCzdW3wMRWqfz8ioO6iqXXeBLlcoiLpFe7hz2j3zPD3pzkmIz1Az2y7I6fW5bywm0HMXVnebEP8cX/wk1XVjganhqJupjiLuY2c86P2sWtrm/tlh5/QRQ+ifaY7wVxyNz6NuiF2nC2tB0tw99p6kbNfWxuEN4UK12raZPt/Mq8OWHGqiygY4FMypatbzZ43wtG3bUV0K1fO8pf20+HuG2yx4B79Bf8zzyvLAG8L/oekPDI1+xfgjGsgITJyRrt/2yHmLL1tD5y4ooc3ugrTb1yVwSUhok28h70hnYzbB2yGBfqzHtJnC22xth7zZoejtIRnUUBjy0CP1D0Py0n9nrgKYPfi6RYW2ki0Q/Bi1/Xj/o9qAIOjisKJ7bRNOvlcbAOS1qN6m3LMvPLXwe+vckIS92s3wRTUJguIx3Xvvidmr2qwf/sSsWrFa+xFBf9AQvKodbbC21ZHN7Cfz0thO7QfPJqI1dWxPf6iK4ZJu2ni9fdGakAXdQOHQRH03aTVA6sraTdguYJXXv37PiaeEsG9528L6Gtr3rGqLbxd9daDkyjw/eK3D+X8=]==]},
{".slimeos/lib/apps/settings.lua", 6350, 1648405450, [==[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]==]},
{".slimeos/lib/apps/slimepaint.lua", 21520, 3652295932, [==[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]==]},
{".slimeos/lib/document.lua", 11567, 2337690180, [==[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]==]},
{".slimeos/lib/gfx.lua", 16448, 1121239055, [==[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]==]},
{".slimeos/lib/menudata.lua", 1744, 1474516779, [==[hVVda9swFP0rws8m0JVt7MEPWdKOMOgCbsvYw0C2b4gWRRKWHNcL+e+7lqyPrC7NQ9C59xx9HN0rc1lTTmhxPrOmyKhSHLKc0wp4kRFCsvyl+JD3xW3ODBw10mhtkFfJzmS5gRcEyxGQxz2QeyYaaBeLRXbJzxpUYdoOcGg1NZf1wWtWFoQU5XXI4Ljj1Mg2pqUwreSB4SDZUgE8kBo4sRq0J60dnPZiGXrQnWqoAc8pB42HIk82mDKFNKBo43kPCHG1Js5Ut1RVUobjlCFwuSBptHLHUifvEVkzP6KZn67NlAqEn+iHHQuARk8JvyY0LDh+Z8cTSycmCOjdutPGobcrBy7mx6Wv+JLjnV0ppsgbGk1P0UE7PsBQZL/LoBi3mlxf0ynO6sT3dQw46TpIkRt0TOykl3wDQzYWO8Vm3iTVmYrGKttiXX61eCKblur9G8WpISlOHT3rWZzf0ijnV0yyHAMzbNUyEe5s68BEc6mZjcAfqOM9O+COfBf9teFQaa4yfKWNtWEr7ebmdal1ogmWPtmxm/tXctsnaGcdig2/6sKmfgZhLdWQdCyC0K7j2NFX83RFdayOrQNO8BwFnMXSwJpHC5KLKG3A3YRTLucOofeytxN5GWKywkAladtES08M+mjpMyJn6efXljrq+I8Viy+Vn7oayMbCaf87+zaGE6QyQY+QyB4sfF+WPmUoW1v4vkyzv6mstPB92QFTiey7hf/JvH1aQc0ojw6WLuA+J7do4pdrE2sOVHQqthVCfJfj43dUZnDN61tjjJBH18/4a8F0rSD0Hw==]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEGK+OvPiC8+i/XOTjpbS3slmeu1EGnhk2z4yuxN1RlQ66aRGCnHfegO2sSCPrtRu1draxd5Yp6OtaBuXZGHLd8T0sbIt+xyY2cy8n31vJyx5G0gDQZvhwGd/YP5vYiYUiHK3VRnXLAA+kaHTL0FbDcWjnC4Vq//J/wU=]==]},
{".slimeos/lib/system.lua", 2159, 1185149454, [==[lVbbbuM2EP0VwUABaktzbWeNLRDTQGLnUqDbl2zRhyA1KJGyCNOkQNG3NZxv3yElWbLTPvQhljjXM2dmqCiTMhUxnFBCiAqHbKNTJ42OUsSxwFkss4hPRORyoSMr3MbqSERC81uvmGYXiiwo6gMPhyrqIlH0eMqMjRaSDvBwHHET1aotHf2zkLdg8rrYvtHUKGNL4sy9kg4ttnEb5YxtifK4zuLd8jdje4Nea6jpkTPH4NdsEiVmSqarl0IITgdkjEuz0fwPsRWKjnHKIBCk0is6wjumVMEKYekwvM88lgZRemD6dDpj0CS4zoViB1SjQcch9hkGZDQ+xa+aeBSkTQE4I9AHYjqBlGEcxRV0QxNiBePfGQBHzNNvKo49ewXmkdRRwaQtkYmBRNAXlPauC+15Y5C3tTaSFk0jOVfdFYTSG4FYF+7waBQX9hvjohFvrPpdlw6shX2BpJA2IK3qfi3eaJiB5u8WKMtFuvq7yYdiTUq2FSi+IuTarKJGclozekbsh9AdCoEkj99pT2/WSVWG5JNhFJ7T36rnL8N3Oog6+Ein281Ah1gddWChE/na/cOAnGvtVFOVWM9rQnZWOlG3F1exrutfCvdyKJ1Yh/hl43zkolzdL5t8Si5z6ORGYC9/XHZx4J3UreUuh5Re1BoliqUrnDB7Fe/JsoMXX1s66ZT4t9xB0bUGGUtTod2FyGRZa7T0SVJlyo6jFRwrszStpNjYQolTu9Y7elyzPf2KM8XK/C/tpILLJBy+yzX0UUuFy2LVPO8c7Q8H7cruiPKb0MwTp85UfW1a3m5LDDMzbm6yFK2Zy0mmjLGI/wobHOMB3hEAc9m5HSmFC/6Ixx9i0v8TpxBs5Uff7z+0FBCvUNz3CihrOqoGuT7S1qKqbI8PtIAXhWC6ZZELyxTJpOa4VwfuxcGX7iMGA3uofkkBd9mfxolaCBwAk907PThFV1gTIQr0o059R69YPtC76SAE7FRVRfYbp42DTHU1nb62JQFPo9taV7UZdHDrWBdOyF+2zXa1s3JPbz7dfQ7c1pJ9TUlbJu4l0vXwPf7hSx2O4hrPvsJTnz565cwWXbeLXsDEXVx6HaIKpoWqxmOG5/gBP9YcPeFnOiO7/gjPSN4f1YDDjfQ0ufni0zxP4KPZwHr0fKKHdxpU8+nwJr74DDNVVt9oTud9+Nz4Y+Pma0LzCR2Hw8OUjqqXCX3uD/8zzNc+euh/CVPaGXL/P0IzwE0LnN2I7sikeIn9PsKV9BM=]==]},
{".slimeos/lib/vfs.lua", 7827, 2130012789, [==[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]==]},
{".slimeos/lib/wm.lua", 6281, 787500361, [==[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]==]},
{".slimeos/lib/drivers.lua", 4308, 3839789746, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 6787, 4257482476, [==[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]==]},
{"SlimeOS.lua", 55944, 3946557315, [==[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]==]},
{".slimeos/lib/apps/installer.lua", 21450, 3043832937, [==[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]==]}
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
