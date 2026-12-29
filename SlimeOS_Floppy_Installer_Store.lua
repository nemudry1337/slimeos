-- SlimeOS Floppy Edition Installer
-- Installs the compressed System/Finder image on a floppy and a tiny boot loader
-- on the computer. Existing startup files are preserved as backups.

local SYSTEM_LOADER = [====[
local a,b,c=string.byte,string.char,math.floor;local d=table.concat;local e={}do local f="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"for g=1,64 do e[a(f,g)]=g-1 end end;local function h(i)i=i:gsub("[^%w%+/]","")local j,k,l={},{},0;for g=1,#i,4 do local f,m,n,o=a(i,g,g+3)local p=e[f]*262144+e[m]*4096+(n and e[n]*64 or 0)+(o and e[o]or 0)l=l+1;if o then k[l]=b(c(p/65536),c(p/256)%256,p%256)elseif n then k[l]=b(c(p/65536),c(p/256)%256)else k[l]=b(c(p/65536))end;if l==1024 then j[#j+1]=d(k,"",1,l)l=0 end end;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local q={}for g=0,32 do q[g]=2^g end;local r={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}local s={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}local t={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}local u={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}local v={16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}local w={}for g=0,255 do w[g]=b(g)end;local function x(y,l,z)z=z or 0;local A,B,C={},{},{}for D=0,15 do A[D]=0 end;for E=0,l-1 do local F=y[z+E]A[F]=A[F]+1 end;C[1]=0;for D=1,14 do C[D+1]=C[D]+A[D]end;for E=0,l-1 do local F=y[z+E]if F~=0 then B[C[F]]=E;C[F]=C[F]+1 end end;return{count=A,symbol=B}end;local G,H;local function I()if not G then local F={}for g=0,143 do F[g]=8 end;for g=144,255 do F[g]=9 end;for g=256,279 do F[g]=7 end;for g=280,287 do F[g]=8 end;G=x(F,288)local o={}for g=0,29 do o[g]=5 end;H=x(o,30)end;return G,H end;local function J(K)local L,M,N=1,0,0;local k,l={},0;local j,O,P={},"",0;local Q=8192;local function R()local S=d(k,"",1,l)j[#j+1]=S;O=O..S;P=P+l;l=0 end;local function T(U)local V=M;while N<U do local m=a(K,L)if not m then error("unexpected end of compressed data",0)end;L=L+1;V=V+m*q[N]N=N+8 end;M=c(V/q[U])N=N-U;return V%q[U]end;local function W(X)local A,B=X.count,X.symbol;local Y,Z,_=0,0,0;for D=1,15 do Y=Y+T(1)local n=A[D]if Y-n<Z then return B[_+Y-Z]end;_=_+n;Z=(Z+n)*2;Y=Y*2 end;error("invalid Huffman code",0)end;local function a0(a1,a2)while true do local E=W(a1)if E<256 then l=l+1;k[l]=w[E]if l==Q then R()end elseif E==256 then return else E=E-256;if not r[E]then error("invalid length symbol",0)end;local D=r[E]+T(s[E])local a3=W(a2)+1;if not t[a3]then error("invalid distance symbol",0)end;local a4=t[a3]+T(u[a3])if a4>P+l then error("distance too far back",0)end;for a5=1,D do l=l+1;local a6=l-a4;if a6>0 then k[l]=k[a6]else k[l]=w[a(O,P+a6)]end;if l==Q then R()end end end end end;local function a7()local a8,a9,aa=T(5)+257,T(5)+1,T(4)+4;local y={}for g=0,18 do y[g]=0 end;for g=1,aa do y[v[g]]=T(3)end;local ab=x(y,19)local ac=0;while ac<a8+a9 do local E=W(ab)if E<16 then y[ac]=E;ac=ac+1 else local ad,ae=0,0;if E==16 then ad=y[ac-1]ae=3+T(2)elseif E==17 then ae=3+T(3)else ae=11+T(7)end;for a5=1,ae do y[ac]=ad;ac=ac+1 end end end;return x(y,a8,0),x(y,a9,a8)end;local af;repeat af=T(1)local ag=T(2)if ag==0 then M,N=0,0;local D=a(K,L)+a(K,L+1)*256;L=L+4;for g=0,D-1 do l=l+1;k[l]=w[a(K,L+g)]if l==Q then R()end end;L=L+D elseif ag==1 then a0(I())elseif ag==2 then a0(a7())else error("invalid block type",0)end until af==1;if l>0 then j[#j+1]=d(k,"",1,l)end;return d(j)end;local function ah(S)local f,m=1,0;for g=1,#S do f=(f+a(S,g))%65521;m=(m+f)%65521 end;return m*65536+f end;local ai=_ENV or getfenv()local function aj(ak,al,am)local an,ao;if type(loadstring)=="function"and type(setfenv)=="function"then an,ao=loadstring(ak,"@"..al)if an then setfenv(an,am or ai)end else an,ao=load(ak,"@"..al,"t",am or ai)end;return an,ao end

-- Mac OS 9.0 Colored Boot Screen & Startup Chime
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
        -- Mac OS 9.0 warm F# major startup chord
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
  local cardX, cardY, cardW, cardH = 1, 1, 36, 12

  function bootUI.draw(progress, status, extCount)
    local w, h = term.getSize()
    if term.setCursorBlink then term.setCursorBlink(false) end

    cardW = math.min(w - 4, 38)
    cardH = math.min(h - 3, 12)
    cardX = math.max(2, c((w - cardW) / 2) + 1)
    cardY = math.max(2, c((h - cardH) / 2))

    if not drawnBg then
      drawnBg = true
      -- Platinum Mac OS 9.0 desktop background
      fillRect(1, 1, w, h, colors.lightGray, colors.gray, " ")
      -- Drop shadow
      fillRect(cardX + 1, cardY + 1, cardW, cardH, colors.gray)
      -- White splash panel
      fillRect(cardX, cardY, cardW, cardH, colors.white)
      -- Platinum 3D top/bottom accent bar
      fillRect(cardX, cardY, cardW, 1, colors.blue, colors.white, " ")
      local hdr = "SlimeOS 2.0"
      if cardW >= #hdr + 4 then
        term.setCursorPos(cardX + c((cardW - #hdr) / 2), cardY)
        term.setTextColor(colors.white)
        term.setBackgroundColor(colors.blue)
        term.write(hdr)
      end
      -- Happy Mac two-tone blue logo
      if cardH >= 10 then
        drawLogo(cardX + c((cardW - 6) / 2), cardY + 2)
      end
      -- Welcome text
      local title = "Welcome to SlimeOS"
      local ty = cardY + (cardH >= 10 and 6 or 3)
      term.setCursorPos(cardX + math.max(1, c((cardW - #title) / 2)), ty)
      term.setTextColor(colors.black)
      term.setBackgroundColor(colors.white)
      term.write(title)
    end

    -- Progress bar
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

    -- Status line
    local st = tostring(status or "Starting Up..."):sub(1, cardW - 4)
    local stPad = st .. string.rep(" ", math.max(0, (cardW - 2) - #st))
    term.setCursorPos(cardX + 1, barY + 1)
    term.setBackgroundColor(colors.white)
    term.setTextColor(colors.gray)
    local leftPad = c(((cardW - 2) - #st) / 2)
    term.write(string.rep(" ", leftPad) .. st .. string.rep(" ", math.max(0, (cardW - 2) - leftPad - #st)))

    -- Extension icons at bottom of screen
    if extCount and extCount > 0 and h >= cardY + cardH + 2 then
      local shown = math.min(#exts, extCount)
      for i = 1, shown do
        local ex = 2 + (i - 1) * 3
        if ex + 1 < w then
          term.setCursorPos(ex, h - 1)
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
    ap()
    if aF<=0 then
      bootUI.draw(1,"Welcome to SlimeOS",8)
      if type(sleep)=="function"then sleep(0.35)end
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
-- SlimeOS System pre-realese 2.0 build 26
return {
{".slimeos/lib/apps/calculator.lua", 6828, 235843958, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 924, 1106785695, [==[fVLNkpwgEH4VirlgTcvG2ZtT7CV7ywPsIckBFQcigiLqJKm8e1CY7NRWdqu0RD66v59G25prxKGCGhoQ0DJKqd4329nUXlmDLiRTLWppre0kvijTEFxrNVSWuwZnXgqDnPCzM0iY5hyLJeu5l7RXhjR0zU/weMoiou4RmT9C8SkLvZ3gXryE5nYlv7vwZXck4JXXguHPrzvX2KbV1jqyc8js4ZQdC/j5BpG5SsjKJEimwIlJ/eJV6NhyPQmw5tnxld0Mkx/QJbGaCfpPxjmkYKxHGv3fcw+GdeWqGi9JBl0phbpIv4enqR0Yw15cPd6LY4Vl3k7eKXMhmm4gsi6cNbwXYYVxUjHAyAoozm1AXVgdLGpsajExW05zRRy4jWgKLN9M5NjKhmC7QCK4RAEdn3r0FjK7r+HJRKQKg+j23a7cFJERBpigttq6iVaa193tZ5XKi2xk43FvE9+NKSrzadD8Sgq4H0mf13Egyd783kGTV/kpHe3KSvmeD8TDDPyrpmp6Vg5x0+DW6kY4HAJrbI2/f6A18i33qb9mrdrDcstnYcueatKTpAUxGaU4PHf5vGvysCTpMB+rkPXygbAU359tcU4X6/IX]==]},
{".slimeos/lib/apps/clock.lua", 4664, 1132920536, [==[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]==]},
{".slimeos/lib/apps/notepad.lua", 5522, 825117381, [==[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]==]},
{".slimeos/lib/apps/scrapbook.lua", 3175, 224274134, [==[pVZtb5s6FP4rFtEkuDgsJNpWtXWmNn1bu63T3a72ocmVSDDBC7GpcUqyqvvt99gGQtq9aTcfCJjnPM/xeTOZmEUZivAUz3CMKQmCIDNLCeEsO6juV3ymmOBo7nosQXGQiNmqcJ1iJqN8KsTC8VRKOZJUrSRHlMeVYUqcj6O/jz4cX19fjfmYX3OKZhnLc8bnKKcS5dGc4jFf0FyhKVUlBZaCFgWIFYG2uDmcoJvhBCHDrOEFLPofokLRCeK0NGsokWI55qj+jUBjKiIZA3Yk8g1wjFYKric0mxgLePF6YsEqZQWar1hMteBpzBRaUr5CpZCLAikhwJHPKaXZ83/y5yei5PsINi6yLHDsLhlJkJBoGkgaxZ+iaUbdyBPyPn14FL4vrmdXFjgj06CUTNEKj5mO7AKZOJrYI5oVsDHCTDyr0IKheQRsYrHAuY13o7R0ORaVWE7uHxLw7xYx7vIgcMbc8fbny0jNUtdxb/4d88lfnl6MBWJJ5/aQCMud33RyP5yQW+uLpZPEcTRdAXTotuF59tE3BBakSHFQpiyjHTUUyPAi+Q0sd3jlgSbT7tcrar9YTd0QfFfVvfBDr9qxJDWBJMq4BN5KP/Q7qnFZEgk7RE4QWMSOltKxQ2092axUAc5b1bsi9yxekw4b9lAEsFBnuYdFkpAehtQtC8JwEd1R8gWnNMtJEoHiQ5OEVRDFsXtXpaEkEKk0WEZr2N8qAGZP6dwHjBdUKpfhEitRKAm9AUaegQAQ5OBq+Evcw0bDONnSiWlmOpPdGKuJCYVll3Qp7iiwW0lz3W6JulYmxB3m6d0dGEHSa+LSUpkLdw0qxtgoWDJL4a+7ofesw/zQmO343fb6UaFuXK+KvMVqr5xz3YwOuGOYIZ/PIZ8d2whxMIM2U/Qz47Eo3fsF/JPWJMKKqYzC3NmurMke3pABLsngJU5J2MdLxj+TQU//X8DLQgEhWWHBT2RUkto59ys+qpJ3jEfkaL9ksUpdDx/tp5TNU1W38wmBbRztJyzLILchBjSGGsQzkQlZBNMsmi3qB+gKRXfB4Q/BmVY5l9EGDBRdK2PgwEz8TfgLgJ/8HvSl3zkx5MPfJT/u9o3B618a2CjdkW2KUap7qSn3um6FdD6lFDW5QzCZ6TJXG3MW6EmOCrGkSOtjW4NwnMwW2yMhcCq1U7J07/AxFKV9PiOj7qCqbl31ujyhAOqW7OHOaffM8/RkOychPkPNLLsgpzfnvrGYQI9dWN1tQvxzfPGTVNeNBKaGo26eOoq4j53xoPezammb+2eHndNHDKF/pjnCX3E0Po+6IXadLhwDkubusfckZbu2Ng5vCBeq1abNtPlmPhW25FATVTbAoWBOVXMcf9IIT9u2HdWlUD3PW9pPi79nuM2B7uA36I95Xlke+CL4PzT9gaHRnxR/RAMZgYkz0vXbHjmX+Ko1dL4GJbTZ1yDt9nUJXBES2uRbyFvS2ZjJfzkk0I/1WDZTd5ut7VA3Zya6PCSDGgpDHXqkfjEkL/23ZiuA2YPbLSq0lWyB4Meo7ce7H9UGBEEXhxXda5tw8r3aACCvRfXpyT37gVMLv7PODUnYq90MX1STICge073znpi9qs364U/MqiNVaz8i6A8agle1ow3Wtjqymf1oPhLbqX3v2US0po7t6fdVMVzRTRuvT1u0JmRBN1A4NFHfTVoNkLqydhO2C1jl9dvvOfGUEM5X3rawvob2u6o6tbcHe7Wg5Mo8P3itxfl/]==]},
{".slimeos/lib/apps/settings.lua", 5080, 3970517954, [==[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]==]},
{".slimeos/lib/apps/slimepaint.lua", 17615, 568380271, [==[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]==]},
{".slimeos/lib/apps/snake.lua", 3924, 3633789629, [==[pVdbc9o4FP4rWufFLkLFpOlmoOpMUnLrzm4zyXYzO5k8GFuAg7FcWRSclP72PboZQ0ja2T4w1jn6dHTuR2Q8jjIU4SElhIzmeSxTnqMhKbIoZtd5NGWnnCd+HGQamNCYlDKSrG9oRh9XIy7QiIY4IUMeieQcJRwp3njNu1E8c2JCR1FWsr5CpPgepTlKiygVpZ+QUt0XADQdoXuypHSMojyBZUXpCMkJy+G4FHPWHwoWTRGDTfj1AZ5ziSYGwm73WCu8o49LOsYVHa0szEL3GKUdg0zICIyjeZr1E8K/MmGEJ2TBc7MUTM5Frk9aMLudRXJCBCjGZ/4eC+7UZsNzgpVMas/t8JrzB9VCZtHSP8QxWbTfBM57650D2Jm0D62MqdkYZZwL33dyWmHwumsR2S7EuUFY39JHcMq0FYJbshVW6/WqbbirhCSpUM5TdAfInC3lYJNVxlww2nFeMxE1bnPrIpqXLLHkjnyCmCVEpjMmTCx4SeIoj1n2t+L5di8wntdrHScbanOxi6LZBgngZCGNgA7Z7wQu6o3wSD4eZ0aTS6XijiBp1dbyN3LAmmV0MET/V00xYv6PMaVkxXOptrYCKm3zkoZF5tSM1mE2aEiBvkmEmYXk1ObQbXhnOBwXNCfL1owscU4q+FbqUv4uVDL4+7r2gSoMs3hfNwlr7brqnij1hZqS0z2AU0uRpaaLmq50KxE/aiV83UoKtfS/KIXEuz2HfUEhrZSMhhkjaV4yId0FOFSlw6EqipXK6C/OLFMg9tsKdxUAg8JARqhgM7i21npHoCegsc1akxGljXdMh2SUgjmePuthd8iXgTVAmoSwiUVLJTuwyRdvJIQu1kYEmn3r+bxVft2uyc3U/OmirXtfh4SHWGV927DS3LfOxFAJrzqk03kT1I5yhkLUth3HC5YbNZQW4Csez0vnrGB3Ncxpfen+Aa512u/gCFp1N7Cu/7qGhb+vYeE+wCZrmIpQDONKshuIE1/4j1P4UhcvmcqMUe/aUMt1+w9xs52rm+eqk0M/h3Tr4gWd4wn9iuH6G1jC5xwoGD7pg8op03ixjh7MaMzzgYgWtM6OGC/w8pmhXuEHuugt0kRO/AAvehOWjifSt+gj2izsxhyr2m4SHdO6zJuQA/zQfhsseqM0y8A8GCb4AXvIwzHPuCjJEEpk6ojFJJUMwBLakgZ71yr8PeQR6OGlFGk+djmhbukEPxbT8G3VDg8DJfX28g7pQYBur+7QlRreP6VQF3stUMUoAhVc+F7bw0cBIcB3ZzLluDMRVRsSA9WwPsAwPVbPolrihxbI/LYlE1mZ334kU6VvLeq4tf8L6unJoTuvrg8r1bXflnrVmc6rFH5VSxMsearSs70ZYva4Ctb232vJ91oodKlQtRXvk8eFx72agWrFZzrolhwLxvKnd78wAU2eDqh+s+ir/v30Gd1c/PUbuoQaKtEV3Ozb02r77OjPE/Tpn5Mr1G4gvMujz9cnA+BdF9DekeTQTcr5DFrLdsp1N8q5au8NXDU3+MeK1cUDZ0vFsowvXgz0AfaOhOCL8vXN0fWgh9QkqUMybsR2K3+PW2+hpJTWPaQ9gxC66in1VTt+QQLcD93kQ5bG02Y7OcGn+Eylztl3qmf9qfrubrAVVW/ergrQyXuqSlEH9+SdWnfcBNnxUlMz0x06dLiNB7cdCaDhH6xq6ne+64F0TumUVZC6SmFHsFyyDUY+n11GyYlm77pzY/wYDd3RUqdFQ1bxgnXbY2z3O7TeNvZc4I9NS+ZF87aFOQkY2sHtcFs7mEZ5E1424U/QGRvJJjpao+G/Q2cbLlRzaeKTNV7DjYUX7v3gX1Da1m9O+8T7WNOVe5w1/opcwBT8uNr2iaUvvquXCnKpykvWSAWVpHHzTbTz1b6BCDYoJ1v9VsHTBPwP]==]},
{".slimeos/lib/document.lua", 11567, 2337690180, [==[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]==]},
{".slimeos/lib/gfx.lua", 14653, 3909502213, [==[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]==]},
{".slimeos/lib/menudata.lua", 1771, 1801412734, [==[hVVda9swFP0rws8m0JVt7MEPWdKOMOgCbsvYw0C2b4gWRRKWHNcL+e+7lqyPrC7NQ9C59xx9nHslc1lTTmhxPrOmyKhSHLKc0wp4kRFCsvyl+JD3xW3ODBw10mhtkFfJzmS5gRcEyxGQxz2QeyYaaBeLRXbJzxpUYdoOcGg1NZf1wWtWFoQU5XXI4Ljj1Mg2pqUwreSB4SDZUgE8kBo4sRq0J60dnPZiGXrQnWqoAc8pB42HIk82mDKFNKBo43kPCHG1Js5Ut1RVUobjlCEQKIIe4kIWXC6YHF3esdTke0TW54/o86drn6UC4Sf5YccCoNFTwq8FDQvFuLPjiaUTfwT0bt3pTNDblQMX8+PSV3zJsZxXiinyhkbTUzyzHR9gKLLfZVCMW00q23SKszopyToGnHQdpMgNOiZ20ku+gSEbi51iM2+S6kxFYwNusWW/WjyRTUv1/o2+1ZD0rY6e9SzOb2mU8ysmWY6BGbZqmQg12zow0VxqZiPwB+pYZwfcke+ivzYcOs11hu+0sTdsp93cvG61TjTB0ic7dnP/Sqp9gnbWofgWrLqwqZ9BWEs1JJcZQbjJ49jRV/N0RXXsjq0DTvAcBZzF1sCeRwuSQpQ24CrhlMu5Q+i97O1EXoaYrDBQSdo20dITgz5a+ozIWfr5taWOOv5jx+Ij5qeuBrKxcNr/zj6b4QSpTNAjJLIHC9+Xpa8cytYWvi/T7G8qKy18X3bAVCL7buF/Mm+fVlAzyqODpQu4L80tmvjl2sSaAxWditcKIT7Z8fE7KjO4y+uvxhghj+4+468F07WC0H8=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEGK+OvPiC8+i/XOTjpbS3slmeu1EGnhk2z4yuxN1RlQ66aRGCnHfegO2sSCPrtRu1draxd5Yp6OtaBuXZGHLd8T0sbIt+xyY2cy8n31vJyx5G0gDQZvhwGd/YP5vYiYUiHK3VRnXLAA+kaHTL0FbDcWjnC4Vq//J/wU=]==]},
{".slimeos/lib/system.lua", 2146, 2319379310, [==[lVZNb9s2GP4rgk7URrOWEqOHmAYS22kO2y7tsEPRAZRIWYRpkpDoymqQ/vaRFGXJynbYwTb5fj/vFy1UQUREYI4RQsJfyrMsDFcyKgCFDJYJLyO6ZpGpmIxqZs61jFjEJH1wjE15wyg9I1yov8ysHkDlLEploipSdVRhvJyaiJfxqMXxiZgKlUKpGvijUM7Ah+s5SxKOC8DhEqarJDgulFB1g4x6EtyA7G+ejCYlfqXEEPutzrlgW8GL42fNGMVLtIKNOkv6G/vOBF7Bglh71oQ84gy2RAhNNKtx6s9b5wMHT0VH5NvbFaNEXnXHBOlACAq8ptB5WKJs9ZZ8lchFgUYX32wuLN+nbGJIKEJB0oeucI5qRugXYgMHxKVR9akrrbKGNOIy0oTXDVAJVZHla4zjOdDYCVv6iHWgjNEMlCvqKcFDHwjspE33rARl9e+EstjH06P7qr9h3wPD58EmpmLF8a/BKkgkash3BpIZ7LlYaAeKQ96ucbkm5PQnTiNifbhTdj3dXU/30SQsNCnl0Mem0wxM2B5i8hPH8nzKLfq5+rvqXyFOQPTIQk/mqK25YaF2sLc1h31g5nPXGHby9ptB+ZWy5vh0GPwJfqhsmc4MOvrzYRoHbLkcJdvKunSkUSgXpDjCnNRzKUuaSxluBPs3v54xlbY0UhRMmhuSKstR6FCTDhZCNRPFmlFop1iNFH2utWBv47y2+PVELvgjLAVpqj+l4QIv+8sXfrI1lFzARh+H30eDF+lynMUWCdfiQwtRbFRf06Hc4xgktqVXw/IqwGT10F/taCZ2x7TIBnNbtRY1zHh9QJN3NvH/saMZObpud4Nty2kjPoJk4RgW1ibrmzhc8SjRI7vADmt7EMB2NtcVq4lAJZcUxsFwnHhdfPFz0fXfSNsl9YcyLBBtDmwmp2vcK0WzWHPGNPgRXD/iWZY7/LhZeoMTVL3lh7D8uwHNpK4jJJun7CHw+jJbXmNIbfwNuC06TNbYK0/47pfHDz63gXIJKRlhwjjnJoZP8IeDmmbDY3Tp4wm391oVqfVU7aYWtuNu9twkUZpIJvr22MId3MPnkKNP8AVvUbvI4BZViywE7LfRp/XdvXPzsk5X17CeXT7B3i0zy9pt0rvk5uUloumfZYp3C/uOuOug5jCB3Rqv/GW/CUtyv8Yvi/Q/zXxcgP3i3nfppMnd34KhgYcSmPrMpi1TwAN082jX0T8=]==]},
{".slimeos/lib/vfs.lua", 7771, 4104608731, [==[rVlpc9u2Fv0rLBrNkDHCVHFSJ/bgvfESN268qJZcO1WdDERCEm2KkLlYXsb97b0ACBJcpLwk74MTEsu5+8EFFXKPhhbFI+xhHzPium4oh8bk0R+RxyBls4Q8PuFFEPl8IR6fnsZZ5KUBj6wxLKa+7fgui5IsZntBbI8qb56j4CbEd2NG/QEdhcymTjC2JlY6ZQLDH7lKzET9b/H48UkOa6ET/SSnWORb8LdlqJHQW2Y7MUuzOLJ8dxEDUC4KCyRHrndHWRCmQbQ9n4MhQ9QPgxmzejSIUnRJUCJe5/IND9ExT8Wcb+0HIRPTEQzMqS/mdsNgPuI0Lic9PSKm+15M4Y1fF9OJHhHTBzM6YVLFWMwFxqvp2lLZA9+e5n4MyDhxJyw9pjMGg4spCLCCzSQb2V381iEE7fL5vcXHFvI5rFZT76T9CuGKVPwwDC4hFmCbdQXOlQ8ggd0FSZqAABiC1yARsZw6MmC5l6MgtErUa6EXn7PInmIUIyfHvLaWbwnJtUyJwyCC2F27XsgTeICdIZjx4kWu5CZy3asKzJUEqWEajvNZyrx0cD8HD+EZjqQyADmIaTJFYNGUEM9ERIPT/geEUf/w4AgJMNgwqyzYPzncgwX7x3sf9YJGgMz1273eoQDsHQ9QaTEn0WbIFyyWVnIZmhevRdDcMKPIBOjvnvYA4PBs+wKxMGH19eldKizJx9bl2MyXQ/C4YKHHZ+ynCuTg/cUAIN/vHSid8uG9k90z03bDkZM48Hs8sef4xrkhM5pO3Rm9g0S7Eamyruvt1Zo9f9F1OjfP3+H1NblsHHIe23L45Y3z/E09RJDBRyylKj44dqYifUDlkcgFhLBO9wSnpCWgajIjJXcMpzqNMxU4teQWL0hpRyzU7uJ1JyOP4xTgSII9SMGUxyTFd+QW35PFUwWUZJZwv5W5+YatzC22mHmYNSiJpULmFN/h+6X2CRNKXxiVhitl7mTuHbkD0ffkfkuzXU3ejN8yifOAt52HmrwHZ7s2si1S8IGQ7UppFblduODhssbSw+1LUpmvvBBdjxolJ+4Kjh7TSOWa2iupMsYOeXBd9BKNIYy7eGIFkRUAX8eJ/VgqgU2MJwdYUG3eg6NLbHwvtqldEzELir7P+fPnHaijHeWQveH7S7ItxbmuWvDzzlrXKQ4fgNrHv5VgewJsMvztkkyG+5fiT2uv1rdHDWJ8LlXtpzRl9gddUxVHfIC8ReiymWCVrfgA/44/4kN85LTtJo935AAS/HcoiY94Sg7xbcAW5OjJ1Ey56pg8FueZMOIpbwm07BO7p/XsbU6Ea9CwY3ecjtvpdNY6LzrPO//tDDufO88ugVlgrIuqdh9DnvdiLqqaCerMS3dqKXJGOUmD783kTOOMSV82qwkA5L7W5flkzGcSdxMYypva6DMMvETOqi1JSuM0m0t2zlWSPcNJ/8sO52mdtcv9ymF/kBNohxTWyKrIhqT6QybXUvnM5LHTmsUsRz21Vojvm5sUnwhyOXUwcmWvwxOU89AANO3nmP2GpoMVmqr9Z8tF9e8TKEtrn4c+NDi5vD9B3lku76wh78/l8kzKHVPBzI3Eksd8D04hM7FMrHJfM5HyJbJDkGrlzOBB6cOYVKxd4gFY+SMS/wGJFAysmyDGJKL2UMedAc0/a5RUFgU3GZMnxjm+yB39yZQnhnP9yh7vU8XPn4yg/oW/kAuMkHqjv5CLIki2u+bYHXf4ueNerjnPZL9Hf1E2y23LV5b4tEu6W6qDleEtqJq+IkkaB9HEBZYFILA5sTzoaztJJ0H4L0y7/+kKZyELsoV2JcHhL7nJdL1qM33VNJquV6ym69JsUIh217olZ5tB7rNwfBLvscSDKRqlNn2Nz3ORvVpU6WupklboTW36XM2CVr2lpKU1e0NIT2QifaNTsSdTsdeWiqIHEHk44KL6pIL09RLdzpcqBVsUBdd89tpp5DRGR0GSQKQscfbq1rhK77BP53C1WNoBi41WopijjtweiBakXRoJocIpFrXGkoDgvE7hzE8TANGg53mxn7cVu4mrHDzg0gShvpHLv5KS9mBGuPFXQs4b/Cz8b2zbILXCNfo+gNEZ9BbTd2QOj6FgV6EF4GC6oTObvm3yDU65qiKbqvtf7r9KAERkzBBbYLTkl5x+C5k+C6ELx5UVqq8pGk+lUcXWjXodVR2IKV2eoG2J9D8mZZlDsGGmMtS4h12QqpfbY+EVJPr/cX/DUzn4CFOPVL9ZbJROxo88DibiLCCwS0XB304JBxfMuaDYLPWQAzPJ9QWhVJ4hlLp3cuSTMXL/hEVQCp1HZoNBfUxZ3cQNnGeyrz/VlBbIudZ6E92kJSMMxaYIHGK/JevYWtAEvJTA9Yn5m4K9Sy95Tv1s/wqka4ksBrgZDaLEoqk8DaTvGtAwtqUFAzicOXXxzBRf0LCRuvMs3aHetU3HOnITQsdFoJpnzKQtNY+5JQIaRAAwh6haYrNPAcBghWn1a9mkiNlUf6OhU1fnRUvqoV0ex9k8BTuEz9pEBCZflWCVj3c00JZeEWONvNuVZl4pM2FNpXxoUOGyK8dky7aCGmNY9C0F1eCmiWNmqMSrsNEVBgfWospm8/Re8VGzTfCUadUPmo0UkbfRyLiNAkAI+2GtuBPW1TTYzsOR6Zad/MzJnXRNpN1b33jdFcunzUtuKj+fOPJWI7yIBC1MqzdffU6bXwClBybiUwjcBLdAKbMV15cVeq0ZorxLriglP5uHgQe3Vn0M/QDX5xRRQC5Ncs3zF8Y3UtddchIYQYJELg6CkLzKO1ZDrQ3h4eYeCKUkpNCBbTRUfWV7AYje9jtOlNVHbcwisCr3MKYzxzz/5eWi3aGDqeZaT7l2xCyF5S9t8L75XDabOmnvTDa5s7zzpLPNMaS0DcWAu+rYMkf//rsYbpFyEN3SMIBMBpW/mg2NuClHwTCct+236yr9bbSyPIiGbBEcfm+plegr9Pfj/cSKgktYWvxmMWB30DNH0PqREjJSPdexW374eeRzglJYjLD4l9AIC4+K/5PYkx0JQk81QZO6IO1mTgxsSRlcNSbcBTm5oIq7C924KyZlfnBXqKB0XfUjAJzWFC4PhSr2+XfrYVRF+bPPFC4TiSXWYhUwayx+6TETmjd/TgEZuedaiaxAl2eSBtOKeVmK8m5d53AJR9ovc1KKGVNB4RXWKCBWXUrU/Tp3vmPqBLyFzC6yjdYKET9Kb+pnENMfEqPJR6Vfllw8V8fBuDbWr6Ar6ve7zWxey6r6t+XP125pLQvrlFHRd2WObDQ+umF0Fl1HfBFZxTaLz5G5DB//Cw==]==]},
{".slimeos/lib/wm.lua", 6283, 1830767683, [==[tVgNU9NKF/4rnTp3JrHbXBpAQd51BlBEUVHwisowzjbdpoE0KUlKPxj87fc5u5tt0gLe9877zohNzp4959nzvYnTQMQNwbosYD0mWZ+FbMAidsk9z4vVYn+cBEWUJo0rJ2ZDlrianPLAC8ZZdj68EEmvYV/O44uo30jSopE2ioFMGpksxlnSkElvR+8c8dTrhublmo84D9I4zXKvG4vgqqGkacJkEBWykWaNKsMOiX+53tHSLxWovMiiJPSCgciczuZ2O/lj3XfZiF27Ms7lfUz+Vitx2TUbuQBWAWdPm+k9rDDnHfO4lbc7hu2GD1sF3voAN8FKh43bnUYvhZEm2Lbu0u8N29gi8Yprih0ddlNyxWzK/A7YxnjY8BWbNrC/rqhDtkEPMaRsagoetDgNYcZvJ1HSSyc5v71jiZwWb3u8wwTg38hXmQh5EsXm9UTm0VwS4c4ecOaFsjhIg3Eue45rvDTzjMzzzoVCvuDukvW+pAdZmhTO3DVOnq84mQ67y/YaUdKIRiLKcscKdXF07Nvj3GwrRDeWXiaH6Y1csLFdVy9ESS6zorLQYXN3oar8q6IM4jSXZ4r9/w4SXHMvTfZJpWYdwTGxY4lAS8oeR9yHPGefvXIJ02s2fwTT3LvCO+f7lCQOnewVZccrnNStnnBu9RgCHL+iljyv9OpwmvMKFNKlT7Ti94rU+b3GPyqF/EZu3VNGZJGNZRV4X1D+3qdmF4Y2Kg64NdSOfUJSrBr0wBry9267z1ciiYaikMcjmSyiS5c+csTiDeljjpmC9ziLwiih9NtZqYZW+hvn0JznLU9zLy9EVnyJhjKz9Hc4E0piLLWZcBRNP+I6REeojg62jsZx/PpGwl0uYTwCGM6bBclqUnU9OvdBeKvP3s2kuFJ43p0/edcC65HNkNfsfcV478h4EH89lmOp5Wu940Rpfo/0fO8l7lJF/cCrRthZsYjm+sg/qMr/wZuSJefetAVLD7x+nKaZA99M2r77p28scWy5Z5p7tsQ9qHJ/stwT4vaNys+WPKiST0zkDFFMAyxZM5+ahVgtTGjhFN3u4T6YZrfBgDcbTdYPebWlsW5Y63l3ZK0TbOKn90XGF8f9rwCdaPUkycLRkq1n/8KW5wtJh/yvP5/vHPLDp4dPnfW2/7QMua+8YtePLVh22v7oPj1srXmbhuWsynJMLLP2cZ3lm2YZiqnjswr3p5Zy7KeS27B/f4D9c0t59rNlh2Ey5ys7Y9/Yd3fguG+cNW/N31Q1CmvLZQORXpQV54ctT7dRDxGq+ydT9fWHKrOIiWYoE5lFQZMVURFLLKhfWtFimmzKpfNDx+wG4t8CVx5pY0mH3Jbb6rgumyluFbPrzGeVY8KxxK0iseNr7gm329mA20U2jJIzvNKPomwQ5VBTDonyjGXU8Ck5QbXPv7gqpxiEYAcsqF/wY3xIE0wMpE8/MKqEUXClCOoJlNMgS+NYkfQjaEdypgj4pT0YrfQWPGiZYSkzZKa6Gpl4uivNbu3f6uw80vmX62+tDS3lzM/KOqqDU7bOJriCcSyKVNfCDtlrbTlUerCBajCUK2KNP6kC0SPcoruVE5NYu9BE0eHYw8tZUfhMrDOxwcQmR/4w4MHfBH+DkuMZFzSNnc7yQg73VWUom5t4zsUz0rFXjsxiy1AOLGWb33c+syi4WG85YrtROa+x1l7IRac6ccdROCjeZGJWmbotrbTxwfKusL4hXPAWKxq68Vg+IrxYEb58CVDS+47wMU7jYB1tWVZZrT67xGntz8QWE8+pKcIcqv2FZtlp8qb7IpMjR2y4rApuD4BZBbxrtkCzg9q+2AToDOfVV45Srj5LTToqWW3fPR7YM0bqlyIRngTaXHqMY7vczEKfkOK5ElIlUIjQELtCR3JFPSV/5iGTepjv9DCkOaskI2MnNPYWTHSJrXn+7aKJEDtvXDQN6SF/6Y5X58lkr3atg1UXOSwCboK1SPWdDdmrCi9MB8t53grd80A3u3uL7gGXb7TLyH9GGrdoInoigpeip00JZRCIfyJ4kY+7Dth7mB2qcCTH2avjBYRCBM0XMItURgms96linFUzzlc12qWIEZttn2rHJQXHGVOTAbYhDV0itSC4s0QnHGXAYftyzJVsaqa1hV7pFfaGXEouRTRbTVZzzgN+6PPIptnKaZTMEpZvsmpu+kctTEMmBnwxYqv+Mmeij8AvR2gRGm/0XxRoBOieQHkCKBJDaJa9qDldDFzlqg7zfZuqiCjCUJ3bjfoIWbK4FKs0irSBIi+cquxUT784fhDuupkTaWZJM3O90pxMLTKzNikfBnbw7XqBQPP5GuURtWCa1kvae5EXNN4jHTEylzX+kt9qiPUrurj0REx9UFwxgbv8UFWuq1+8+UYWjbdJP20qXD2vKxEQyne0R4u6HaY9yZtKQjnBYNRHDu1q0hDFQIQgxkRsUsNOE8lL9Y7SNjSeGTrl8e5qzRL6gjTpR9mwRJkwkborMAxTHch+SfwdFKFCHGGiHJcYTIBIxXYRRGrVfHcS6cOIqb9b44+4BbtTiho98O1KXJvqEiUODXgbixlufY09ESNdkFpb6tmcqvWsnGwxHj0vJeXVuVkJE9dUU1p2biiWOAZtkdU4isF9cwM6Xk5JW9B/1wyT2CO9MQdfnUvdSGr1gcqc4qu0sevfNElzhDFXBbu0i6rTJK1eT69RT8d0MgVm/HBxUlt9Ohr+s/Y11QBiFq37nlMYSDccMsC7XZp5wiFPZG2fCu0NQ3VCWzs+os5WAwLAIghw7VWhCO0U14vALscJBZBk7IskkPFCSg2SnXt00o68n5kMCn47BTpcE2AHwLrG2E+D9NU3DmDdIvnOxWQlmAeI+liqKd0RKE6zxwPbfKcoVdYC3X5+MRLmvGRTdXPGuZh7hEPvItr0JdEAUSff9D/mtbVZawK7JElndaVE0f2fhOyalN11CEH1G5NGpJN81eZapUIwbflVBNPW9r/Sr29IoK+CqH9Ss6ZadQUuQ47Y++flZfGRi7DscX4lZ7mHQEP3+5/bsBSfj0SgxrSFwjwQI/mvNNalPmS+h95n7CcTl38D]==]},
{".slimeos/lib/drivers.lua", 5074, 1193424777, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 7980, 3092037198, [==[lRlrb9tG8rt+xUK+A8iYYS05TQM19gdbaXJQcjGaw7mBoBz4WEkLU6RAUq8z3N/emdnlcpci5ZqtJe7szvuxM0qSRUHCiijnPPXYbuWxMbtivu/3eglt/f71/htA3lTrMIgXvADIY4+xVZaKMssZLln/P//teyzKkiwv/N1SlFyvokOQsicPMNa5SEteYdz93oWR5UG64BInzsWWM6Zwfht34YTJRmGsspivNMaXTowFqi1RijUPHrRg3+66UNabfJ0oNlG2Wm9QG6nMbTeb4IAYT8qGMZ8Hm6S8QVNK3LFhujAJoge9OvAkyXbsqbK/iLL0S7BuekCuGOtP1NP31PqWHmP9GZ7b7v0GPoTCZAIf9Rp3zbV8WteWy7WIvn8Pj4lir49U+ExP9/rr1wn+davQ5NcUUUZYtw2R3c2Ntb4xBbihp17f09O9PrbxMzaUAW1Y8MgpHz/aTjnttMkHeCbmejKx1vS8wMlV+tQiNkgcOxG3rfXd3eTUvo3/chHNbP27gXYk44dTMh35lQ5MOgP7WMYFT3kuohNm/E5PzfI7bptrAJzet/BfakarDt3Bt5R02vf7M3i3yh/AJzVMljWAfa5hiVgsy49QHRH+sYYvFOi+heSNSXJDoNsGxRsF/1rD5X2CwA/m4RWB7mqQLO8I/F4DZQ02lJ9v0qgUWQqFI9iNsXjk/wJ7OJHHsj38HTz2INLYBTISIchLIFfV7iluzhiU7QriK8cDwhzA0QFOX3hsyOKM/EDAvQReVsCK+BouixTpPz558Kf2EGXdpKM3FK2BuVHRi5awCRJPQYxXwO4c6ZyzwWxUbEIHxHgFBM+RBgA91gC4x/SyRCkPATONlqS56VYDYz09WxMvaX1jB1ScAgQ3HP0OhC5cPK8P8jTuNd+U00RelB4rOAgSG0YSQBHUeGuaQmJsYWc9FTMNFnOWZqWkREqAHNsZu6YXgs5YueSpITagbNmfVwoHN5UETMF+VVtXcK4WGcRPCm4jB4DkIH9FoCmABM/cpgia3/aklbpsAUKgEWw5KoiiTXoRrDrU7Ydw4bE5/IWiLMjAb2ee+rw4FuXnDlHChWQ6Xygn/VoRpK9ziMgfzBHsNURkqzDRqOT70skwaCNKWnyBzC1KaFgWfrQMcmcwfAdQpOgqoRcyviUd/MS/ZlkIN2WZpYUT8y001SIulx5bcixNdUlIBEYjMD6ozB16FMaku8cCJlIm1gEYE8mQ0eHbp1Yl9wNiVGAMPD65lY0kZdQLaPbhP99ngZ8EIU/wFSA9ZcY9xMyQiKL+Z4QCpgIoiUvvZF8l4BC/IM+0AVH86Rl+Vun6SC4D0bG2KDQwp5KGvmRton3NVSavJIu6/w+MbOiOHFA/FvpIUFoRxENpECQRc15u8pSEanVItMlznpZOUQYlr30ABsWIGfuI6NTwgie1J2LbEwVJAyaM/TRYQdcISYBU5UolOBU8lE3JpwoHbihHFtPBTJ/2TBIU9uqEhFg64o5HErYpiheSsxMwy0WGOh6799gnoAw7PrGC/RF52nHxVZrVsS3jKUW08dwetlGjuUgSB2QcSLIexlXH9ELlndAMC+jy1CQ1OEVK9wpuz0jfocQa862IePFi3EvA/XeG2iI6HE9THpU87luzW1MdlUNjn+c5gCtP2oUFqP/sMacPU56cL/KRTEgDzaUbFZWHiB66mk/O4zaeVe7JSFBZ07PuN3DXKiiX/jzJstxx0NxUAX+iQd6Fmxq/VXDnMtZoxLcqCF4WFIGS5jnLZ5XSsamqagWLbxQnjj5NScET1zoWYqWWZzEHzKG9vR9QarWi0TkDj/xts8OrgH6smMZV1SwPa05NgzmBa7dVwZhbwWhWfe1ceSoEF+LnkD4vZ7a+pSgTzOaaOwKsI4WIOVVqhyJDVRSs1G7fOhhsA5FUvl0Fe+dCxsxlxRI8cyYZQl0lsu+vFJbVDSj535D8hNDUsD5DJVoegcNI1Dt2hG64DWfInKlJYivTLoEjZQaNkbxOBxLcbUpWhX9998LX69fsLglKkW5WLBZboJJDsK+DBXyHQW4VLAr08xcXG10Rq6yA0J5p+DLO68vWuKG1Zn3wk95EB8tqeEaXz7UUSvtIdfQkPlL9kuVcYhfqDv+JVhLbuNPrwKy1BNEqizYD54xYuO6LCqYmMjCJUNNvsiXoid/okKYOiWfkvnfbK7ElYB0KY15C5BQwvfBgxN7sL1XpZWux53JoZfA/mJslfA79F5yLgxAcJdJ5Vm3lSFw7GHdwGFTyDXtmn/UH9kbSoffsGsrpO0qOT/iuEN7W3j0eF+GWIPqeFTpQpqThKxa/NIt9WKbU65qNJl7GdbyuRHpTpij4J9VjtXRXSKbqZ7Cbeq/RqDWpaahWS+We4lAscKs6BPdMr+6aqLerGY19VBPldBvdqsC2Ttr4nFG/Xl01guRBJkdXDgThZ5DvuCCSwew6DFGNmVtmsrF38Ig7AsRo6fR/ONMfo9n5yHX8V+4/+kY5fSBHblvLJ3EBz+GcX2cYiuRakd52ideCbfeqL/4DK+2D3sWpb4/1+745ySn2273kve3K7q2cxLuyuyGNMR21FGpD14YJOxXv5NVVwb9BS7opoG5TZwRtfMpZEGZbXgW4zDCKhWsVLNo0sFH4K14UUHba+zDEw1bsWlZSrYZGc90uSw7d5z2qJvVn28FKjL/VEZ4S5GR72HIvhhkYccUCNZzSrYg3EBWRa3bR1pGrrFaTw2ud5ecv6tKpGMT79qJT5xocwZZx0JpsoY/4PnYUPgKeuVm64riTzIvitXW4TET0IIcuHHs9FbSutLJc4E8WaqJWc5xZSVsHNHzdoeflK87k9d3TMZ8dzVlt3F42KADBA91sVA8PWJfoYtNzbNX1H4ywL6jR8YzEvGoeVidSkfR0Ch0wCqo+gDi0d0md5PUIIpX4J5M9S8RF4khStn702+GxKDp2m9dlfd3KLlBdunY0kxZ4YcqfV65xsVeL9/QO5V4GoR3wpjpjP9+kJqPQF/gPtM+EpnJ3FZuOCondyp9n0aZw+mrU7bud4bEzr9XB26oUidS5fOepfyqWgenW3cbSQhoaSINfNNJSI4E8AIIwvxdpnO2cR/q9HDveWE/y1fxUD/f61yMrcmuBdhi+Q1fWKPWrFWqz80i+paem50L8n3q+KzYPwNse9H1j6MwwiOALl7eY0pha9P3kknH/Ag==]==]},
{"SlimeOS.lua", 49869, 2219606432, [==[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]==]}
}
]====]

local FINDER_PACK = [====[
return {
{".slimeos/lib/finder.lua", 11961, 2761333532, [==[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]==]},
{".slimeos/lib/finderutil.lua", 3821, 3239436977, [==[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]==]}
}
]====]

local IMAGEWRITER = [====[
--builtin:imagewriter
local a={}function a.text(b,c,d)if not b.newPage()then return false,"The printer is out of paper or ink."end;b.setPageTitle(c)local e,f=b.getPageSize()local g,h=1,1;for i in(d.."\n"):gmatch("([^\r\n]*)\r?\n")do local j={}if i==""then j[1]=""end;for k=1,#i,e do j[#j+1]=i:sub(k,k+e-1)end;for l,m in ipairs(j)do if g>f then b.endPage()if not b.newPage()then return false,"Out of paper or ink after "..h.." page(s)."end;h=h+1;b.setPageTitle(c.." ("..h..")")g=1 end;b.setCursorPos(1,g)b.write(m)g=g+1 end end;b.endPage()return true end;function a.image(b,c,n,o,p)if not b.newPage()then return false,"Printer needs paper and ink"end;local e,f=b.getPageSize()local q,r=math.ceil(o/e),math.ceil(p/f)local s,t=q*r,0;local u=string.char(127)for v=0,r-1 do for w=0,q-1 do if t>0 and not b.newPage()then return false,"Printer stopped after "..t.." page(s)"end;t=t+1;local x=c;if s>1 then x=c.." ("..t.."/"..s..")"end;b.setPageTitle(x)for g=1,f do local y=v*f+g;if y<=p then local z={}for A=1,e do local B=w*e+A;local C=B<=o and n[y]and n[y][B]z[A]=C and u or" "end;b.setCursorPos(1,g)b.write(table.concat(z))end end;if not b.endPage()then return false,"Could not finish print page "..t end end end;return true,"Printed "..s.." page(s)"end;return a
]====]

local UPDATER = [====[
local a="https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/"local b=".slimeos/update"local c,d,e=b.."/new",b.."/previous",b.."/journal"local f={{"Finder","System Folder/Finder"},{"Imagewriter","System Folder/Imagewriter"},{"Updater","System Folder/System Update"},{"System","System Folder/System"},{"Loader","SlimeOS.lua"}}local g=...local h=fs.combine("",type(g)=="string"and g or fs.getDir(fs.getDir(shell.getRunningProgram())))if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))then for _,sn in ipairs(peripheral.getNames())do local okT,tp=pcall(peripheral.getType,sn)if okT and tp=="drive"then local okD,hd=pcall(disk.hasData,sn)if okD and hd then local okM,mp=pcall(disk.getMountPath,sn)if okM and type(mp)=="string"and mp~=""then if fs.exists(fs.combine(mp,"SlimeOS.lua"))or fs.exists(fs.combine(mp,"System Folder/System"))or fs.exists(fs.combine(mp,".slimeos/System.pack.lua"))then h=fs.combine("",mp)break end end end end end end;local function i(j)local k,l=1,0;for m=1,#j do k=(k+j:byte(m))%65521;l=(l+k)%65521 end;return l*65536+k end;local function n(o)if not fs.exists(o)or fs.isDir(o)then return nil end;local p=fs.open(o,"rb")if not p then return nil end;local q=p.readAll()p.close()return q end;local function r(o,q)local s=fs.getDir(o)if s~=""and not fs.exists(s)then fs.makeDir(s)end;local p,t=fs.open(o,"wb")if not p then error("Cannot write "..o..": "..tostring(t),0)end;p.write(q)p.close()end;local function u(o,v,w)local x=n(o)return x~=nil and#x==v and i(x)==w end;local function y(z)print(z)end;local function A(o)local B=fs.getFreeSpace(o)return type(B)=="number"and B or math.huge end;local function C(D)write(D.." (y/n) ")while true do local E,F=os.pullEvent("char")F=F:lower()if F=="y"or F=="n"then print(F)return F=="y"end end end;local function G()print("")print("Press any key...")os.pullEvent("key")end;local function H()local p=fs.open(fs.combine(h,"System Folder/System"),"r")if not p then return 0,"unknown"end;local I=p.readLine()or""p.close()local J,K=I:match("^%-%- SlimeOS System (.-) build (%d+)$")if K then return tonumber(K),J end;return 0,"earlier version"end;local function L()local z=n(e)if not z then return true end;local M={}for E,B in ipairs(f)do local N=z:match("\n"..B[1].." (%d)")or z:match("^"..B[1].." (%d)")local O=fs.combine(h,B[2])local P,t=pcall(function()if N=="1"then local Q=d.."/"..B[1]if fs.exists(Q)then if fs.exists(O)then fs.delete(O)end;fs.copy(Q,O)if fs.getSize(O)~=fs.getSize(Q)then error("copy is incomplete",0)end elseif not fs.exists(O)then error("file and its backup copy are missing",0)end elseif N=="0"and fs.exists(O)then fs.delete(O)end end)if not P then M[#M+1]=B[2].." ("..tostring(t)..")"end end;if#M==0 then fs.delete(e)end;return#M==0,M end;local function R(S,T)local p,t=http.get(S..T.."?t="..os.epoch("utc"),nil,true)if not p then error("Cannot download "..T..": "..tostring(t),0)end;local U=p.getResponseCode and p.getResponseCode()or 200;local q=p.readAll()p.close()if U~=200 or not q then error("Cannot download "..T.." (HTTP "..tostring(U)..")",0)end;return q end;local function V(z)local W={files={}}for I in z:gmatch("[^\r\n]+")do local X,Y=I:match("^(%S+)%s*(.*)$")if X=="slimeos-update"then W.format=tonumber(Y)elseif X=="build"then W.build=tonumber(Y)elseif X=="version"then W.version=Y elseif X=="file"then local T,v,w=Y:match("^(%S+) (%d+) (%d+)$")if T then W.files[T]={size=tonumber(v),sum=tonumber(w)}end end end;if W.format~=1 or not W.build or not W.version or W.version==""then error("The update server sent an unreadable manifest.",0)end;for E,B in ipairs(f)do local Z=W.files[B[1]]if not Z or Z.size<1 or Z.size>200000 then error("The update manifest is incomplete ("..B[1]..").",0)end end;return W end;local function _()y("SlimeOS System Update")y("---------------------")if fs.exists(e)then y("A previous update did not finish.")if C("Put the previous System files back?")then local P,M=L()if P then y("Previous files restored.")else y("Could not restore:")for E,B in ipairs(M)do y(" "..B)end;y("Copies are in /"..d)end;G()end;return end;local K,a0=H()y("Installed: "..a0 ..(K>0 and" (build "..K..")"or""))local S=a;local a1=n(fs.combine(h,"System Folder/Update Server"))if a1 and a1:match("^https?://")then S=a1:match("^(%S+)")end;if not S:match("/$")then S=S.."/"end;if S:find("YOUR_USER",1,true)then y("The update server address is not set.")y("Edit \"System Folder/Update Server\" on the System Disk.")return G()end;if not http then y("HTTP is turned off on this server or computer.")return G()end;y("Server: "..S)local a2,a3=http.checkURL(S.."manifest")if not a2 then y("This address is not allowed: "..tostring(a3))return G()end;y("Checking for updates...")local W=V(R(S,"manifest"))if W.build<=K then y("Your System software is up to date.")return G()end;local a4,a5,a6,a7=0,{},0,0;for E,B in ipairs(f)do local Z=W.files[B[1]]local O=fs.combine(h,B[2])local a8=fs.exists(O)and not fs.isDir(O)and fs.getSize(O)or 0;a4=a4+Z.size;a7=a7+Z.size-a8;if a7>a6 then a6=a7 end;a5[#a5+1]={name=B[1],target=O,info=Z,had=fs.exists(O)}end;y("")y("New: "..W.version.." (build "..W.build.."), "..math.ceil(a4/1024).." KB")if not C("Download and install it?")then return end;if A("")<a4*2+8192 then error("Not enough free space on the computer's drive.",0)end;if A(h)<a6+1024 then error("Not enough free space on the System Disk.",0)end;fs.delete(c)fs.makeDir(c)for m,a9 in ipairs(a5)do write("Downloading "..a9.name.." ("..m.."/"..#a5 ..")... ")local q=R(S,a9.name)if#q~=a9.info.size or i(q)~=a9.info.sum then error(a9.name.." arrived damaged or the server is still updating. Try again later.",0)end;r(c.."/"..a9.name,q)if not u(c.."/"..a9.name,a9.info.size,a9.info.sum)then error("Cannot save "..a9.name.." on the computer's drive.",0)end;print("ok")end;y("Installing...")fs.delete(d)fs.makeDir(d)local aa={}for E,a9 in ipairs(a5)do aa[#aa+1]=a9.name.." "..(a9.had and"1"or"0")end;r(e,table.concat(aa,"\n").."\n")local P,t=pcall(function()for E,a9 in ipairs(a5)do if a9.had then local ab=d.."/"..a9.name..".tmp"fs.copy(a9.target,ab)if fs.getSize(ab)~=fs.getSize(a9.target)then error("Cannot back up "..a9.name,0)end;fs.move(ab,d.."/"..a9.name)end end;for E,a9 in ipairs(a5)do if fs.exists(a9.target)then fs.delete(a9.target)end;fs.copy(c.."/"..a9.name,a9.target)if not u(a9.target,a9.info.size,a9.info.sum)then error("Verification failed: "..a9.name,0)end end end)if not P then y("Update failed: "..tostring(t))local ac,M=L()if ac then y("The previous System software was put back.")else y("Could not put back everything:")for E,B in ipairs(M)do y(" "..B)end;y("Copies of the old files are in /"..d)end;return G()end;if fs.exists("/SlimeOS_Boot.lua")and not fs.isDir("/SlimeOS_Boot.lua")then pcall(r,"/SlimeOS_Boot.lua",[===[local function a(b,c,d)term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])end;fs.delete(d)for _,ob in ipairs({".slimeos/System.pack.lua",".slimeos/Finder.pack.lua",".slimeos/lib"})do local op=fs.combine(h,ob)if fs.exists(op)then pcall(fs.delete,op)end end;fs.delete(e)fs.delete(c)y("")y("System updated to "..W.version.." (build "..W.build..").")y("The computer will restart now.")G()os.reboot()end;local P,t=pcall(_)if not P then print("")print(tostring(t))G()end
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
