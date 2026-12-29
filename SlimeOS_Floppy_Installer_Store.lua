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
-- SlimeOS System pre-realese 2.0 build 30
return {
{".slimeos/lib/apps/calculator.lua", 6828, 235843958, [==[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]==]},
{".slimeos/lib/apps/clipboard.lua", 924, 1106785695, [==[fVLNkpwgEH4VirlgTcvG2ZtT7CV7ywPsIckBFQcigiLqJKm8e1CY7NRWdqu0RD66v59G25prxKGCGhoQ0DJKqd4329nUXlmDLiRTLWppre0kvijTEFxrNVSWuwZnXgqDnPCzM0iY5hyLJeu5l7RXhjR0zU/weMoiou4RmT9C8SkLvZ3gXryE5nYlv7vwZXck4JXXguHPrzvX2KbV1jqyc8js4ZQdC/j5BpG5SsjKJEimwIlJ/eJV6NhyPQmw5tnxld0Mkx/QJbGaCfpPxjmkYKxHGv3fcw+GdeWqGi9JBl0phbpIv4enqR0Yw15cPd6LY4Vl3k7eKXMhmm4gsi6cNbwXYYVxUjHAyAoozm1AXVgdLGpsajExW05zRRy4jWgKLN9M5NjKhmC7QCK4RAEdn3r0FjK7r+HJRKQKg+j23a7cFJERBpigttq6iVaa193tZ5XKi2xk43FvE9+NKSrzadD8Sgq4H0mf13Egyd783kGTV/kpHe3KSvmeD8TDDPyrpmp6Vg5x0+DW6kY4HAJrbI2/f6A18i33qb9mrdrDcstnYcueatKTpAUxGaU4PHf5vGvysCTpMB+rkPXygbAU359tcU4X6/IX]==]},
{".slimeos/lib/apps/clock.lua", 5228, 2599855881, [==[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]==]},
{".slimeos/lib/apps/notepad.lua", 5522, 825117381, [==[nVgLb9rKEv4rllEl+3rtG9O06gksEk2a9PSZ3vSRU4qiDSyxwdjEayAQ5b+f2Yft9SPpuUcqhX3Nzjc7881MomRCIoOgazRBU0TRDHueF4nJG3y/ovE0jG+GGY7DCKnRBdlQMU7pJNnQdHdObijjMw+zdTzJwiQ2brxtSlZWgEJbCpujBYrw/QMyTeT3ZklqLLGPOoExTQy5I8bBEVtfW0u0tMMZDLH5KzaTtLMY4NDIAhob81Fn7vhjfM9whDJ6l+HFQ7lVbFlg04zw0vENGjEKw7gHQwM0zycWnhfLcTzttUlMabZO4TKxQUMUkV2yzqxEIVrhxGMZyWhPjm/xkmSBtyR3lo8SL3APc+hYWWPlrbilRvJ7nKRgi+LMIZzZus9tdSjVpXXm7q3j27liaAaismRlgBVT5KPURrcobagbxvTzzJojZnNzZ7gzh72uzy0ORmMDPB9lY49J0yrZWWEZNeHXxU4IrFgrpeYad9pg2Y6fC+C6ijNc2zVosLZrElO6oSQq7DpHG3SLG+bOsAYpV0O9gM0dJutvJJQNzsRb87nBxrkFyPk8N6MApA5yK+JNHeIqYUOQjbbo7mmddmDCmbVx7tznsEE+WBhbYGhxrW2PlRF2HnNm1tb10QHq7DzuaHUrMBoVVt2jIV7xmSESX6973MuTzNhzI/IfQ/5jj/Gw8noQggIL7N4P1BKXNUR7Mf/bN+ObZ9ZevBJ42VD84NIeu0kN4VzdiFMa0YxecFTotYYrR1rBJ+gEPiVO/bIZ4ZFbAghwi/q1KUUmPtrDO3ieHA1t5Yt4n9/0Wt4EagCrWbaGKUvXtA4qjBlNuWscN0igipgftp/QVi6d4DKeHtP/ROh/nEM4KSCcOJ3jXq63FkU1lZdA0aDwm0dYa9706icUZrhOAPqTtgQq0yIlG8vfp5i5EBBKgTPM+Fu8wXhBd8yL6CyTT3KGhbdrNMjAFCqw8+1peBMU+4flfh6FgQNHnMaRIFnS/ASoYVSXRybYzxyX646K19o+b72SQgTL+LlAQOn6QKpOocYpsLeclFHPXfkM+0VG0kROk21cCu135ppUp02qU5PKIZeprhE9ueec9dqDT3OiJ2Jgm6RToMegeNu32Bw921798ruv3F/dFy/GZukaDLHeNggjCoTkGwRUk24MUSki8wgQTQLrrQ1JaY9hRtwmT6iYRcPKLmAzxeGPc88sWrPgXFYr1p+2CnUg9ryceYRe1MY/haIJ8yYAZGHZrnay7z9JTe9wsZeXST3tJJYmrhVR/M53UuS7dvqRggt07y2Oh3qzZLJmlgn60hWZmrauVXnsA+aPqpVpECL3UHa0/Xso7FQ9ISRLcR/xFBbJ9Cu5jqhFuCYf5Xpe0b3i5cWH0XKMP8J/nDlUQdGG5ZOlXOgzOgfJ2zTMqBKNPnDhn6XwmkZYZB9u+PrCB90xQGjbpV84W5avUj5z9W0+tZ39nyBqEUVIlGCoNZLyjxBBvQmYLKM/whgC3LpfwDcu3g1lYRZRbH6CsXHOJ+7wS7TDh2iLnx+iAPtQ31EW7rlZMHcKJOgbanNADAZfSeCI5wH85QEl8UlKtjhXGaj/An1tkP/FEecN4FSgyCwFzOBPKUSZZY76Y4Mb03g2/e8rYzQYm0imARtNkihJmXcdkckiH0ScgM9SsrOVyG4XZJqj4yiFk//ohI+6yDJd0z5K6cq6ONqG0yywbLtxIJ8Aesj+QXZ9pGhrZqxvjaz2Xc9h3+zcuW/LbuUH3jhL1++V6e3HGBx2Jx22ROYskcwfrbaQSHiBpUfZpZ53ijv+wpecLCQrXkJug4+tdT6wrohR7v+JrsoeYg9aMLssUYfAv3/xi3/28ZV+NzlQlcfPcvMVuhQV9tXgUm6FTeTA8DzT4NGdO9NPntUdiZkcVCBWwNta6vsqqHYizf89ZCF4uZj6gfF3Xa9T/E2K7+XdojSP0PUUneYto7RFjKuqnQql4t/pVH4gjI6jcLLQ4wjaAUT8RijBxXcY+0Xi3g6wzHTbPn6e81clI4niULorVpW427WfvQJwnGCUabicw1yQ//K3kuRXi5RuN5fSfZlXu9Va0zQlsRU1cP48dwOAwA8Tv4BYVoLNPol0NT59IkBB9ArikmXCyOcYM3lL17W0+a+QrFyf/mH3sXXtTUlGoERag4eI1YsVpVNe8R14L2wFqzwqcqse8FrZArcPB/ui8C/5GxXtARryqoKnmPYNUNcgVpZaOhhUUYMh0u39RgakCO6l0DnQCSQkzQeBym9qLtjmfzxryzuM9jKA8P70FqU6G/Ln7cvX3eQF7Eo2xK5fOkDXuZV7+mllT4Vr6t7QRKoAXUzSJIp0SCT/M4nQEf6rKKn36bzTJof/6Yq/eOQxmjBaSuOY6iUB1ARCbag1VMnQjKDS4O/pTleu2TVp5fo18AZbkQktQl9WT40+UAsbveODAyeDSlD9X43tCXBGS1fo+kW11dIcVorLWvch1P6XWJ6O9ZM+tCbt1FNtcxUa3rT9Kww0zmjKOSGfiNdLKKreiGlFoEUPzzNno9FRY61vhtkHm3pbUb6xEbRc4HcBSXU/iW1NbtwQ2nRLqcwXq8CZ34ve/w0=]==]},
{".slimeos/lib/apps/scrapbook.lua", 3175, 224274134, [==[pVZtb5s6FP4rFtEkuDgsJNpWtXWmNn1bu63T3a72ocmVSDDBC7GpcUqyqvvt99gGQtq9aTcfCJjnPM/xeTOZmEUZivAUz3CMKQmCIDNLCeEsO6juV3ymmOBo7nosQXGQiNmqcJ1iJqN8KsTC8VRKOZJUrSRHlMeVYUqcj6O/jz4cX19fjfmYX3OKZhnLc8bnKKcS5dGc4jFf0FyhKVUlBZaCFgWIFYG2uDmcoJvhBCHDrOEFLPofokLRCeK0NGsokWI55qj+jUBjKiIZA3Yk8g1wjFYKric0mxgLePF6YsEqZQWar1hMteBpzBRaUr5CpZCLAikhwJHPKaXZ83/y5yei5PsINi6yLHDsLhlJkJBoGkgaxZ+iaUbdyBPyPn14FL4vrmdXFjgj06CUTNEKj5mO7AKZOJrYI5oVsDHCTDyr0IKheQRsYrHAuY13o7R0ORaVWE7uHxLw7xYx7vIgcMbc8fbny0jNUtdxb/4d88lfnl6MBWJJ5/aQCMud33RyP5yQW+uLpZPEcTRdAXTotuF59tE3BBakSHFQpiyjHTUUyPAi+Q0sd3jlgSbT7tcrar9YTd0QfFfVvfBDr9qxJDWBJMq4BN5KP/Q7qnFZEgk7RE4QWMSOltKxQ2092axUAc5b1bsi9yxekw4b9lAEsFBnuYdFkpAehtQtC8JwEd1R8gWnNMtJEoHiQ5OEVRDFsXtXpaEkEKk0WEZr2N8qAGZP6dwHjBdUKpfhEitRKAm9AUaegQAQ5OBq+Evcw0bDONnSiWlmOpPdGKuJCYVll3Qp7iiwW0lz3W6JulYmxB3m6d0dGEHSa+LSUpkLdw0qxtgoWDJL4a+7ofesw/zQmO343fb6UaFuXK+KvMVqr5xz3YwOuGOYIZ/PIZ8d2whxMIM2U/Qz47Eo3fsF/JPWJMKKqYzC3NmurMke3pABLsngJU5J2MdLxj+TQU//X8DLQgEhWWHBT2RUkto59ys+qpJ3jEfkaL9ksUpdDx/tp5TNU1W38wmBbRztJyzLILchBjSGGsQzkQlZBNMsmi3qB+gKRXfB4Q/BmVY5l9EGDBRdK2PgwEz8TfgLgJ/8HvSl3zkx5MPfJT/u9o3B618a2CjdkW2KUap7qSn3um6FdD6lFDW5QzCZ6TJXG3MW6EmOCrGkSOtjW4NwnMwW2yMhcCq1U7J07/AxFKV9PiOj7qCqbl31ujyhAOqW7OHOaffM8/RkOychPkPNLLsgpzfnvrGYQI9dWN1tQvxzfPGTVNeNBKaGo26eOoq4j53xoPezammb+2eHndNHDKF/pjnCX3E0Po+6IXadLhwDkubusfckZbu2Ng5vCBeq1abNtPlmPhW25FATVTbAoWBOVXMcf9IIT9u2HdWlUD3PW9pPi79nuM2B7uA36I95Xlke+CL4PzT9gaHRnxR/RAMZgYkz0vXbHjmX+Ko1dL4GJbTZ1yDt9nUJXBES2uRbyFvS2ZjJfzkk0I/1WDZTd5ut7VA3Zya6PCSDGgpDHXqkfjEkL/23ZiuA2YPbLSq0lWyB4Meo7ce7H9UGBEEXhxXda5tw8r3aACCvRfXpyT37gVMLv7PODUnYq90MX1STICge073znpi9qs364U/MqiNVaz8i6A8agle1ow3Wtjqymf1oPhLbqX3v2US0po7t6fdVMVzRTRuvT1u0JmRBN1A4NFHfTVoNkLqydhO2C1jl9dvvOfGUEM5X3rawvob2u6o6tbcHe7Wg5Mo8P3itxfl/]==]},
{".slimeos/lib/apps/settings.lua", 5080, 3970517954, [==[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]==]},
{".slimeos/lib/apps/slimepaint.lua", 17615, 568380271, [==[tTxpd9s6rn9FT5meI9W0a3nJzsw0S5M0bZJmbzO5OaQtx268VfLaTO5vH4CbKFnuXd57HxpLIAiCIDaSULuDBus6jHDSIE0S0lKp1Br3G6POoO80SoNh2L/sdnrhOev0R57faQGwNWiMY8+NET5EuEt0F6/lR+FoHPWd/mDktErxiI3CUic+CrtDJ+w3/VE77DsKBd63gCAvTberNWcQwVN7O9hwBA4rsW4YjTw3Gd4l1ovTD8Nm7DCny6KnMHLiRhRCN4+NnG7I4pFTrc2CDb/k+tZoXTHZJ9pjo3ap1+l7MHaxQuplX7a07ZY2tARrqqWjWtjMC4h4bHUHg8gTFJ78dxW/ECjU77SiBnqmL8POLOzG9OWVdHrsKbylZflwBA+NcRSF/dGHTjek/U5Xv38ejPsjG7DfiZ+PmwLS7ESjOW2xbhyS0WDQpS4sUKPTdUmn/7zbZY1nOorGIWlG7El0GIWz0UF/FM3FWxx2Q7FO4m3cbw6QsyiUv7hY45i6FyFrzl31et0fdbrA7DAa9IaCrVc5uS7p0cagO4jiEseBiXqZtjujUAmgT19eOk3qynFd0mU8BJ7vHxz3lYgWzb5qcd6ZFh6N47ZpWFlZ0Q1hxOIwMi2zmenS7fRDAy8WixoepQZ3HjS81el2020rpm0wYQlbnuPbfdJt/zJtfNx4DhNqzo3hLB5GbG4aSm9LZv4d6JJMxjk3XXDlEvh7gCvBD6j7fndv/+DD4dHxx5NPn0/Pzr9cXF5d39zeff1WDirVWn11bX2jRP7nn8XCJghUdhtSt8LD5ipnYXWjUl3lq+HaBluDf7XqxiqvQ9tabWMtqKyyOmfN2kZlrd4Km/VWq1nhqwz61Sp8jcNvs7q+HgJupc5XW/AP8FvNOmPwDzpVgCbAK42NtVV4Xq2sh3UOLxvrMC5ja5WNSoUxVmGNsFwuV8rloFaprVcAr1IOGuVyvVku1wKYB6tBe1lxb3zSDy/yn0tKVUeDeBR1+k9eBO7DdU2DVNpBXGpA72fPL1Qt8zekYq9FRspox2AALXBBExqQkdMcOOP7yYOCTQHW0rD76YO0P6QoqCr/Ms4bYubN1QA/rQFW5kjtZ3qElTm8KzAOMpe/mVF+5o3y3ttVo+yRfborfNou+i/dC8DE+K9VslcMyn4CqJP9Yt3PoXtg6H4gH8ghOaI4Erjs55LyZrQsvbUBHG6pxyN6BI/K/cUedF50xMfkI9U9ie6HIeFw5xjjwdHOR0leC86w/BHIgaz0AChJ63kQJWI1XY7JIXYR3BtMFDT6ND2LVENqmQXbZpopqmbGKfZ0n4xMTzzAR897vyJ/C8EDnXl6aB/cZzdUTTt11JMR492wFIW9wST0ZAMJfMmOct3PJRkY0PfnDfrJm5IJ+ex/pp9RrnowrR6THRo4DPidbNOVz+JpqkFTBIFAcqieep8J0j1DldBDCEF+VhI8EyQEVzBs2mwyxM4VsS9A7osdbL9gVx1bL+i0aEffL8UAY69svKSTvEbUhCt6SS4LAECBIuCaXpALDcCJXJMrGNle7AyDN4B0S+7IV/JNMCmbHwkrS24Zj72vxVuf3G5/FdMOgPFioMiwgLAKLRrMb8U7n9xtf8vBrNLHAgu2hCJI2QGL52r0L1LaYHlykDtKv0nl5VHIni3GWY1W3rIqmhOr7VAWqLyqSlkV6d/S2wIr6ySM1bbpo43xuHVH7wqs4vxCJKwOXLFVLRa9RoStJXnULflquRp8U4tF2HqCdQe9Eyx8Q55WqYrpgi97AQJ0Fyrj8dPppOglojoss3gxYd7yJTi81oUpRZYd6Rxyemg9t4YE4wkBeUrphSMoUCAgCNNL9Qv0l/a2RJrDvEgvbOYFQBBTS7tBGKPeRYGtgYIT77LA1uFBLzwnrJFYULlUJx5bK16gLZAMeL14mdgPa9q9yuskeGfeBVHf/5XwjEEE1JsW2Yb/Djp5kyJj8NTQzIX08S3q91tQQVvcYo6o0SzcpsFy0UnBJ3JKusgn8FtF1nxb+TPCX6rXLXRmqIK4ixGebWHjoqbzZOKOhrQpe5LuTwE6NBldTLkNytFxlhD8TtgzXQESwQOBHw3u0hcQZeC/Zd8LU5UIsh5hfQhx5S09ItBVfoP1wG8DjlkXNqCse896D6xHWa9gvM2QemwAhN8AYQP8QW0/Ktrfse+wxdmCAVm/IJduuKOE/nTPfjzcs2ERQhllbeVGbCjwBaMDQxjtkJ5R+OE2+56mUsilUlikUkio/LBZgQGhQ5aIhmZZgeENlW3woIZMIZdMIZ9MQZIRpH54LuzpumHTcUsl1i+VXEeqiJuXZLFI6SiLtR1u0OkW2hYbYV7IYmsVx5TFm/GYwz6XsJG/OR4Ow8jTHSd0sNnq9JseG4OLxNjhAxkFc//paqBCn0IC3R/3OFAYSqKTt7VileCPT4JVYe5sBkzUtbmzObxVla+0lIRN31V+84J60WMzVNNqkc19/02F2rbMNgpsXgzIpIBIyzwiTB8Qa0uN8yceQ6gMySSgIPPTwagNewFnBIk6NKU2/jJTwpQLfzMpl0lTczIt3FLYm+YtO9XClb4WQ+Xx+V7xKXK0fD6xKcPnL1LDZXwilT/k8yJcxueux/Z8tpdsptie3E1tPqFOuL+9iQsuSd7h9R/iHU1mD/ywa7syTKaVPaHzZHub3cEUVXQTtKXRhu6lfmv4D1c6VOgPGIpu6f63N6UHRRysBhFdK0a2YD836HFICDzXJcB03mz21WyyyHJKqMIfCDtwOn2nM2SdKPbAfjrDdhixbukpHJ2yXhh7vp9YHKAf0iE8djOoV/NhCKSEGD5It3EI0mhGnUmYitZHhB0rCs1O/Fxqs3ifjZjueyT7Hjt2n4+Endh9YDxxLnQOJqc7fpTZNbDhsRMfhpbrJ0Piye96YYBQRhgncumEyaODOSkE0J2dgMzfpTj/JFQJkMUgmpHjfRxMizzVAWz8NMP28b7m97Nyo58oO83mP+yEsE+4MDnhOdcLnKl1FuorNzXWeZpcbaODqWArT8/cg/4oBH/mtBC9D8vu6jAAOp0mhgI1ELEMqbVC1qlUPOwOks8g29zJw7zfxaZTLNQnC1025nH7oTsYDueOtPkmUozCIbjOsFlyLsJOPw4jwZQTw0wclD36l5hNYAvR7sQQgBpALiy5aXmyc9QNWKX9TqT5Pzeao3C+EHahFhWQw1knHsWEnRvxfsljeI/1RWOjEcax4KwZxqNOn4nlaw26zTBybUdxkZIppJhXyZg99hwCh/aglzmDJh7sKmcnx67tIxjtTK3YemOfxlhnAYDBbjC7Sp8PwOq5LcjT3bKYB7vGUwjpmhuDfoONPHZjuSh2S9gdDUvTqDMKUa1A3iSNfk3cf/dd38zxNmeO7A51W0lXrC8qsCuDh32izPa20mpIMmqmVFYHCkEeI8Ulm8jURWoGekTE02Fq2RkD+2pbpGV7IFFxGaBVB1vxNCAudWKldjn6c/rhXJkm9gX+m64ly2+otng5gUJ0o8TUv/1CF2GD3EykpSg9UvathC3vQdV8eG50B3EIT9DwqCLTvyNYFrk2BqLeM6rFbiCyeOwRPKnEVkHPKxV9BKAqXUPWeC2yxhshR3niw653ytIhiPYHjKvZwx92bYc8Wt5S4ezGCmeAg6laspNrgYO39XAE+4JrtLrWNp47OCP509qpBxXxLh5ypHjch/1Wp+ngyjQ7vbAfw7LHlix5mb7cu3X3Qd5B3LtrySNPHhvJYzN5DJPHlnrU25wnKk9qU+ezxlCF3Rkj5gEVABHbpmTq6/QDL5oCnYP8dl8ubrBi68HkIXoDxcv3PHjIHlap3EylX7ArMweBreS8c6SyN3EeZw7mslnZ/4mJnoHm/x0b5RWPV5XO8hpdCJl4bj6CjYvIvGC+8s7nhckJ8Kq4ToJf3HwDC5hpeDlxF6/yaq9549c9banG/4rgKKUpNVELdDvIS5mHEd4E+rZqWjPlqzpjSXI1YVVW6oabITvW8DXC1xczPEQjrhgulA6Gr6mTtlXK141aqPnwVYtbR3VzwLP3YfnD5nKONwhntFFSPfYxe4yMlPiGpsrZUgo8J12x9CLVCGtj36gqCg3Cm4SHSgh8Q64A4auEc6JXiiwc1RsuG5JL1X21BMydA4IPwjhXkgijaBBtosqaKM2bvkpBq+v+4ux+eAlmaNq5HdJ5i74IS3p5cU/DKfjkPvx9JS/CQkrghYlUVARhXIN3jJnm3XkfSyyEsljABceuWnoBuQhhTRAUyQeEfRl3EPIDf15fyUGzM0IuxHaQuGIDKruKd7HRw/civIh7SXevGzKMIg3xixBwsHKYjnwAsnhvjmSvBoOuczjuNHEGbQBCo3KP/Im+4HkDtiAX8HMkEFRzW8lqd8EYO94uAXeAmo0WjaKzzMK+8slc5Cy77flr3i8FMZfeW1kXaG9mjQOExXbEwK4+EUyckrTRiiffUu1i7UW7uAayjcZ2CN8Jf6aww0hbjlb279kCBdSjA1RvN8lA+bMvU1DUZmRGDG1ANkOgdoZl9Z5iWuqhRAH/aTcpffyzM/r6J2eExvPrGcESXOG2QqyBAxtaSQgrMHAKzcWZCkMRwzRkinUL/nUwBeWysYRqy6m201MVFiXZ/JkVgml5n26RpiWaxLWbUeJFT5ZVVZggZI0TmJggImZkUVYWqknn7iqWbCUyl4x2LEzf+AILx0K8cjAjVGjibWoqbv5CTc6fqMdR+tIFn3J1dvbp0ik6WEvigL/APVxDygSP2EALmIM1KOBw7h+cSyE+B0TFHO/gck/KLd4CxXAgeQUN8gHxnXMuCj4cx1lZWXF2scYDnr1gOHNaURi2IXYh3mwG+odlHo5XmVV8QCkWi84nUd+BFRzO7mAGwPuVB0cdtfLBDJo8x3fOIE0Fkv/ydZMs13BvxDv0ckpvS84lVmTA87lz3mk8g4yfAeW9cwUJzibwDjAiTj2Ic3B6dXCh5sT6DTyJwxMqSIhPT5z3p/vO5dHZxdXe9dUlwHbf3SKtLSfqPLXBIsajEYiOOrB7H8Sw8VMDfXMwUDjOVwcDhOOcOujRnDNHmJ5z6Qin4nxxVJgRBr3jiNBkKp/29nSeYZx9L1vaVFvX6V5/aW0TB18tVUJm4E/dAWfdz2F/HENmYb2RQasVhyNa1sMNt/gQcpcGLPpIG/TLM/zSlCaKpJLaxVsiQpHZr4qqeE9VVZE5rZAp5T3SprxPYAK3yVSqZQKICDxKgAEA+z6JwrjzE/dPclpC9ykfkEF/P2LTxIIgCv6w6if4j81ppzkC/wPwzXaIC+n58IjXVMBoQLCcwnVc0iW9DDxQcFUL1cW+h6BoiIa5s1dBFEsQRccO7TkdlaQjW1T7RX1lx2Pryo6s8G6RRz4flNRCNT3zTEAmsW9uFXiUHHxwSOm79wazwEYP6OdSh1x8TAGN/nmngHsA7LBoJFoUAWGjAnAygmnzschas7PH7UAvU0nBJ9S9Pn+3f3Z7Kq5e22HY3cTyvwEY938cMFO0Xwgw1kD7hE/yhAtUQRsuRd+UPkxz5Y41NbV88Rb4FCS8uBZqiJNwbtNn4nKRTSh9DudxCcymr7YWhnZCOdBx1OCPh1lsa2ADLAZ+tmMYN9hQZQZ5YdhZSMIzG8pXnD1s/cfvZag0c4I8MptPLov4fOint9W2v3nRrmVG6+p4g8+t4w3+lBzNc11TBTjvbZzWPZ8/qGIf/v4e7xMh6ZYi+3m/wn/i6ctLHEp/9ypztKQBtruQdaF5bsJ2BQhUHtTGF2m95jKOVzbWq6Aj6vuQzCOSmeuTCFPTJ6B4O4iekM/Ax63weaFCIEz0Ysp/vnIEFwQwdze/6/Ef6uqQ8D3C91H2U7mLnqifHcuHZYM9syroWGzOzKeFFRYXg53EEcrsKtZ3j4Gt6AlWcQre2pd7YqCwo668tBkaRpEvMPn9POtOJncg/fKBXdtmNiRKAWDhD+kGqWrXcET5h8Khfjum/LBwZApr/vI+eaxOQ9ylvl8swDqpEClE2PcMPZe6xPIZh4WK7wtsxcVHtfJcrLwCntD1giVTOxYCgeIK/4jBUA3IT2BE/jHDAoxbKi3jA5bppLihGNFUQLM+/oJ36HNUhG6Ahesqusr4QS4ta+tbBvmJegz9zhtTi3KTriQY2fVakBwX+Ke3NYU7odUCu9GL9RkWS1Q408tSBzJetQSoRFUVZrksVespfZJvXXxbDL/GVC5Lwvz+SmeRcQsCoABlkfcti/FaTQJgsqL0JLnmTsZI8ob6L5Ele74ZvQoZppuPlDvOEkHUBaXbBUqSt18ywT8UA+S2YJsAP1oEIR4/hgC/gJqCyq0TPwQoZiRW5wlx/5PpmYCSNUkNlLaAoksO8SJZDaU06zQp2RF7ZpHKyCs+fCwNYVfdgWzcAqEi/m7K2KVXO7Wv5lnd46fEwtbPs0A/zc3TrGJgFeUuYSBTqY8Dr1jv4sk4UxyWn/oskgMmWLPU25xkKYiR9Eb1yN6gHiap4BmVdZw4Akyfn8otqT4P18YZqMpOqS/GOMH5TnExDguTIvpKZaYACYybF3M1e+1UinlGrZatvGJCfoYCxb92KZsNzSsuhJa5aJ9nehlotgrQmxaS4vG3NfBn+jBa65ye6CX8oJ7Ziq/b2LrVqOefrqCDoSZ/ONRFItOMRXwosLXFRju7kuXO4hw/JevzRDx7sBc0Uqmsi/MK0UGoTaHma8P5smy7tlfk56lPYPhFglq1UfcBC0KAUZgvhF8Qfg4OKbufMk3Lt1RSBl9wD3FBDNPqsiK5oZDHWXhrJY5T8MZW7K4TyB9Sh6TMxcqLzZT0VVuVpASmMiR+Xqz6f0y4RlxxvkDPThzcu9A9ccSQOLmMb7A0Q4aDq4O7q9wJqNw/Ua7t1NcRC5R0q+J/LZf5ZcnaJSZrV4Rf53wvoII9AS9/VdzAaV8Xq7KEUOWq053DVMp6lLp+1BVF6hUI5bJwo1kg/NYeM2FNHXdO9Y30rwo7zzJFm/yWUnUreibO7M4S85Jpiv6UR38Pob/HSh/u/fDSwdWVT3gqBHp529ZHRHr5DHX1bZE+cVQlqlks8dGQ4iD59OtlRqdkTidyF+O6r9luKrCJyzcFEnXXNiDKYpgiaRuoa5dTWEn9sox79EU0ShwyC5C7ANibVfCpAk8qBlv7sxNd5Mjv6FlK7up7MKnPd8lXGykk+QGWKQAXZyBBLVO2LBxVBKsy6HnFGqmpaGFDgKapX96mwaoubjSXZNPCI9Y3gpbfJY4YOTq3cERFcpp9DKfi/l333MqTVZfFozsQEv5+BTmJL+8ov3tdZphfs9qv8p18rUeDaXrKTANz4ecTAAqjTYBHvkmeTMZkLXEJ13LLpDl0srVY6hxS2S6KrsJfrlT5/3OlYGyerkLF9bpJMAFBCF4/fJWb7nD5Etoktxa602U+7NtfWq1EgH9v9YCd1Mqll8HKde3LkRcwV8CChGsuHiCHMmb7itVDJrXrsehZ35sIl1VPSVTos6QkyQh/Zs5W9Bes4nX3bx0yB6Uynqx0wPV9J1P6RNq0nT0+rpGnhdPjNdJecnj8rM+O+QE87eEtQerYUIefhawr88Xz9Q6tigSaX2/TDXyCZdNfXPGrbWjF81MA1Q1ozbfzt080aRVRs5zsuHGx9duAspu3Fdhmy4Dbv2eDBx0fcKEFADfYGJgQoivK8XRCHORa5ck2/0FgJhBUFJPpGWQDoa5ETiKevyiWfLKWFBbImjthK3hadNN5gTyN3Ufdyq5b4s9UapS4TjV16Pl5MI7D6+Efd04sOVuSkz1iXXY6nJu2P1IN3lp2rmvKdpJrTEgou9YNpunGQX7xkDVUT/5Yksecj3YiW6wsHiOLig50zhrSH/fOWVOW1Nr8VgnbQ3oyKSeK8laKR3NFLT9Wy17kI5zK4kJ5UCsBov7Xrr/JXGKnipTsG22d/mfvt1nVN+4nu2Z5Sbhku1GmVsvWopSUZ11plFP7ePSHUeIPoXWGf+ZE4akMIPX5Pq4m3k86svB3cT3TapDft/Gn1UFxQtWvpQ75EsplI2+7n7lrNxUF8v8dsCsHDMmfTvbq3zSp5bDu/hOtVHqNFxOivGUBI7YxVIlGBmVgo6RKSgzKj//FjQrGkTaLUvY/XrR/8SWJtcvcDtZVueg4KWp8M30zdN49vimausZUH5p6K5XY2LFkvaDgYsj0GdJ2bcmg1oDpHjQLSIY1TnUPpWYVNKSD/yu8/8GNE4oV7wng978=]==]},
{".slimeos/lib/apps/snake.lua", 3924, 3633789629, [==[pVdbc9o4FP4rWufFLkLFpOlmoOpMUnLrzm4zyXYzO5k8GFuAg7FcWRSclP72PboZQ0ja2T4w1jn6dHTuR2Q8jjIU4SElhIzmeSxTnqMhKbIoZtd5NGWnnCd+HGQamNCYlDKSrG9oRh9XIy7QiIY4IUMeieQcJRwp3njNu1E8c2JCR1FWsr5CpPgepTlKiygVpZ+QUt0XADQdoXuypHSMojyBZUXpCMkJy+G4FHPWHwoWTRGDTfj1AZ5ziSYGwm73WCu8o49LOsYVHa0szEL3GKUdg0zICIyjeZr1E8K/MmGEJ2TBc7MUTM5Frk9aMLudRXJCBCjGZ/4eC+7UZsNzgpVMas/t8JrzB9VCZtHSP8QxWbTfBM57650D2Jm0D62MqdkYZZwL33dyWmHwumsR2S7EuUFY39JHcMq0FYJbshVW6/WqbbirhCSpUM5TdAfInC3lYJNVxlww2nFeMxE1bnPrIpqXLLHkjnyCmCVEpjMmTCx4SeIoj1n2t+L5di8wntdrHScbanOxi6LZBgngZCGNgA7Z7wQu6o3wSD4eZ0aTS6XijiBp1dbyN3LAmmV0MET/V00xYv6PMaVkxXOptrYCKm3zkoZF5tSM1mE2aEiBvkmEmYXk1ObQbXhnOBwXNCfL1owscU4q+FbqUv4uVDL4+7r2gSoMs3hfNwlr7brqnij1hZqS0z2AU0uRpaaLmq50KxE/aiV83UoKtfS/KIXEuz2HfUEhrZSMhhkjaV4yId0FOFSlw6EqipXK6C/OLFMg9tsKdxUAg8JARqhgM7i21npHoCegsc1akxGljXdMh2SUgjmePuthd8iXgTVAmoSwiUVLJTuwyRdvJIQu1kYEmn3r+bxVft2uyc3U/OmirXtfh4SHWGV927DS3LfOxFAJrzqk03kT1I5yhkLUth3HC5YbNZQW4Csez0vnrGB3Ncxpfen+Aa512u/gCFp1N7Cu/7qGhb+vYeE+wCZrmIpQDONKshuIE1/4j1P4UhcvmcqMUe/aUMt1+w9xs52rm+eqk0M/h3Tr4gWd4wn9iuH6G1jC5xwoGD7pg8op03ixjh7MaMzzgYgWtM6OGC/w8pmhXuEHuugt0kRO/AAvehOWjifSt+gj2izsxhyr2m4SHdO6zJuQA/zQfhsseqM0y8A8GCb4AXvIwzHPuCjJEEpk6ojFJJUMwBLakgZ71yr8PeQR6OGlFGk+djmhbukEPxbT8G3VDg8DJfX28g7pQYBur+7QlRreP6VQF3stUMUoAhVc+F7bw0cBIcB3ZzLluDMRVRsSA9WwPsAwPVbPolrihxbI/LYlE1mZ334kU6VvLeq4tf8L6unJoTuvrg8r1bXflnrVmc6rFH5VSxMsearSs70ZYva4Ctb232vJ91oodKlQtRXvk8eFx72agWrFZzrolhwLxvKnd78wAU2eDqh+s+ir/v30Gd1c/PUbuoQaKtEV3Ozb02r77OjPE/Tpn5Mr1G4gvMujz9cnA+BdF9DekeTQTcr5DFrLdsp1N8q5au8NXDU3+MeK1cUDZ0vFsowvXgz0AfaOhOCL8vXN0fWgh9QkqUMybsR2K3+PW2+hpJTWPaQ9gxC66in1VTt+QQLcD93kQ5bG02Y7OcGn+Eylztl3qmf9qfrubrAVVW/ergrQyXuqSlEH9+SdWnfcBNnxUlMz0x06dLiNB7cdCaDhH6xq6ne+64F0TumUVZC6SmFHsFyyDUY+n11GyYlm77pzY/wYDd3RUqdFQ1bxgnXbY2z3O7TeNvZc4I9NS+ZF87aFOQkY2sHtcFs7mEZ5E1424U/QGRvJJjpao+G/Q2cbLlRzaeKTNV7DjYUX7v3gX1Da1m9O+8T7WNOVe5w1/opcwBT8uNr2iaUvvquXCnKpykvWSAWVpHHzTbTz1b6BCDYoJ1v9VsHTBPwP]==]},
{".slimeos/lib/document.lua", 11567, 2337690180, [==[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]==]},
{".slimeos/lib/gfx.lua", 14973, 4222725736, [==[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]==]},
{".slimeos/lib/menudata.lua", 1771, 1801412734, [==[hVVda9swFP0rws8m0JVt7MEPWdKOMOgCbsvYw0C2b4gWRRKWHNcL+e+7lqyPrC7NQ9C59xx9nHslc1lTTmhxPrOmyKhSHLKc0wp4kRFCsvyl+JD3xW3ODBw10mhtkFfJzmS5gRcEyxGQxz2QeyYaaBeLRXbJzxpUYdoOcGg1NZf1wWtWFoQU5XXI4Ljj1Mg2pqUwreSB4SDZUgE8kBo4sRq0J60dnPZiGXrQnWqoAc8pB42HIk82mDKFNKBo43kPCHG1Js5Ut1RVUobjlCEQKIIe4kIWXC6YHF3esdTke0TW54/o86drn6UC4Sf5YccCoNFTwq8FDQvFuLPjiaUTfwT0bt3pTNDblQMX8+PSV3zJsZxXiinyhkbTUzyzHR9gKLLfZVCMW00q23SKszopyToGnHQdpMgNOiZ20ku+gSEbi51iM2+S6kxFYwNusWW/WjyRTUv1/o2+1ZD0rY6e9SzOb2mU8ysmWY6BGbZqmQg12zow0VxqZiPwB+pYZwfcke+ivzYcOs11hu+0sTdsp93cvG61TjTB0ic7dnP/Sqp9gnbWofgWrLqwqZ9BWEs1JJcZQbjJ49jRV/N0RXXsjq0DTvAcBZzF1sCeRwuSQpQ24CrhlMu5Q+i97O1EXoaYrDBQSdo20dITgz5a+ozIWfr5taWOOv5jx+Ij5qeuBrKxcNr/zj6b4QSpTNAjJLIHC9+Xpa8cytYWvi/T7G8qKy18X3bAVCL7buF/Mm+fVlAzyqODpQu4L80tmvjl2sSaAxWditcKIT7Z8fE7KjO4y+uvxhghj+4+468F07WC0H8=]==]},
{".slimeos/lib/store.lua", 3401, 581477487, [==[vVfbjts2EP0Vgk82wOoDEuhhs5fsZtdOUaToMyWN1vRKlEJS9nqL5ts7JCWaujhNESBvssQ5M3PmzHBcNTmvCE///qdyT1kqRfW+7GRuRCMJTzSYW6Uadc9lUYFa5essNacW8CFN6XCQ4leSk0YRNCcgixhCQdsoj7IqGKxFSTJidiBJiy6rVcbsWzSaGoLUnYIbgWbWqEhtcNYJPlHqEBSYTkliVAfOGo/JxpBSJ/AqtNFoGXnC1zV/sYissA7f9+b4XmjvZxY7L+5EBfjFE1SmRZLQRFeihkb/lvH8pWvpglvLyPl36cPwGM9sl54Dag7ASuYytBjPJE4ME2b0D8jxkDqRkmMoxTtCk8Q02ighn1e7wJwHFwxShG1akMg2VXQAFjNgQC7pNZf2q02UlAhPz1D7VDgCrjDSNR6lIsmrRsNq3YPsI7+BtBd0u2eVdeuEUqy/pdQHS5dqV/JKA6MP8sAr4WMgLTc72tfTgewjkAVjWyJScMNJ3WlDMiAGXo2VSnYyoH1OqdUOPdpiVYh2dKJ1T9kS5p+ovtYqFwpyVMIAqZsChqgWSj1IaAErkNxWPAfCSSEU5KZRp4ju2tbtGUwQvDWJu6D+DnSOhcIQy6YqQI0VUq/PPuRYvqZu6fd0PSlts2rXo9zbSXcVUIEB1sbNNW6Mdr0gma/42r9STAf1tqxKXXGQX6oyFE+kZjVTs47UjN0iypMrm8FTE10b1vX9pwZ99+4P7Bi+OKkP7szMXaC3W0eD53D53DEmpbPBzrXUj4lLU+x/j49eI78rOIim00TzAxAJUGg84YfK4jRBqx6vGWJaVl0FXBGOyqgKD94LZ5hJAUX+CIqQeVO3VkLYvzX2HrdDb1w8xV6DQqQfM3M9ePzXSBF9f1yEPbG3UHnX7Wz/X5o4eZc2t3Faf7lpsTSs3xa0Mre/tl4W7Y9R91yxD+lXtEW0q3AzXn1L95dgv4xy9z0icu46cMnZB0tf3kjsIENqoWtu8h2NIrhOY4ViHNckkukNu53ItGDlwN3Nxdx9uVrVGByQ9hQ+9+q1YY9DvJ1cfnfs48SnPLfGXRzdPd5CLuLpPW1//2TzITYJLYc0a8uwgpoLqQk3NoMSh+2le/wiKWhu0LMjRcJxgY+P6yS5j/h4YJ9QIy6+h6CRh6CR6dwelpyL5PxaIqZ3vLR3xg9J99OydAdyzlKdMlDGQzpsldFC6GaD3wjdluPJeGRPuHZ5sBcW9h9LxePCYApxPsXuEGK+OvPiC8+i/XOTjpbS3slmeu1EGnhk2z4yuxN1RlQ66aRGCnHfegO2sSCPrtRu1draxd5Yp6OtaBuXZGHLd8T0sbIt+xyY2cy8n31vJyx5G0gDQZvhwGd/YP5vYiYUiHK3VRnXLAA+kaHTL0FbDcWjnC4Vq//J/wU=]==]},
{".slimeos/lib/system.lua", 2124, 2239882657, [==[lVbPc+I2FP5XPD7JrVCBhNlDEDMJkOTQ7mW300MmZWRLxhqEpJEFhGXYv72SLGND2kMPgPV+ft97T88IVRCREJhjhJAIh3InC8uVTApAIYNlxsuETlliKyYTw+zOyIQlTNIHr5iVV4oyKOKBhkMTdZULfDqXyiQrjodwNEmoSqJqj8d/r/iDM3lb7d9xoYQyNbLqSXALVvusi3LBtgZVFrN4t+pdmXSYdoYSnyixxH2rXS7YXPBi800zRvEQTWCtdpL+zvZM4AksiAvkUskNHsMDEUITzQwehee5x9IiKo5Ens8XDBIF1wUT5AgiGnAaQZ9hiMaTc/YmkUeBuhQOZ+L0oTC9QEIRCrIGusI5MozQ78QBB8SXXzU19tXTkCZcJppwUwOVuSI6vcY4vSWaemMn77i2kg5NK7mw7gsC9VbAttoen5WgzPxBKEsDnobdm37HodPt58EVpmLF5q82KsgkqsmegeyG9q1ZUwBOcazbBZcfNU5/4lFCXA7/NL483V2e7pMeLNRrZTut9qgZ6KkDxewnTuVumzv2t+6fun+h2CPRMIvDmKOD4ZbF3sEm1i3tNbPfjrVl2xC/bp1PlNWbp3WbT/B15dq0Y9DLn9d9HPDAZWd5qFxKL+qMckGKDcyJuYn3YsjRi28tLbeC/VvuoOhbOxkpCibtlUiVZWe09kkKoeqeo2EUCrVWnUTvjBbs3N3ZAz5tyQf+AktB6upPablwmyIcvvOt66PkAtZ60/4+WjwYDbv7eEDCj3k7RhRb1fS1bXl3FTI31pN2TRVgS2yFSqGUAfRXdz0zOIQH5MBcd+6AamaDP6DZp5j4/8TRjGz8xPvL7VrqEG9ANvAKR2s2bgY5HnFn0TD7gEes3YMAbrq5rpghApVcUpjGwGkWfPFHuBvH5htpt6i+Ksui0NXAVbK/sINTcoM1Z0yDHzH1I76p8hE/zoYhYI9VE9nfOKmsyxTZ9PraUXJ1Gj9EXdNmp6stMTacgN+k7e3qZuUJ3/3y+FuobZR8xJJ0NGGac5vCJ/jDUx2Ns4jno8ETT5+9KmJ03+2qF27irnZdr1CaSCaa8ZjDBVzC51ijF/iK5+gwGMM5qgbjCDhspJfp3b1P8zp1b8QW1rOvJ1j6heZUi9noLrt6xxJRNy9gihcD9y7xx9bNcwKLKZ6Ew3IWF+Vyil8Ho/8M82UAloP7MKW9Ifd/ANoBbltgzY71R6aAa+jvo1tJ/wA=]==]},
{".slimeos/lib/vfs.lua", 7771, 4104608731, [==[rVlpc9u2Fv0rLBrNkDHCVHFSJ/bgvfESN268qJZcO1WdDERCEm2KkLlYXsb97b0ACBJcpLwk74MTEsu5+8EFFXKPhhbFI+xhHzPium4oh8bk0R+RxyBls4Q8PuFFEPl8IR6fnsZZ5KUBj6wxLKa+7fgui5IsZntBbI8qb56j4CbEd2NG/QEdhcymTjC2JlY6ZQLDH7lKzET9b/H48UkOa6ET/SSnWORb8LdlqJHQW2Y7MUuzOLJ8dxEDUC4KCyRHrndHWRCmQbQ9n4MhQ9QPgxmzejSIUnRJUCJe5/IND9ExT8Wcb+0HIRPTEQzMqS/mdsNgPuI0Lic9PSKm+15M4Y1fF9OJHhHTBzM6YVLFWMwFxqvp2lLZA9+e5n4MyDhxJyw9pjMGg4spCLCCzSQb2V381iEE7fL5vcXHFvI5rFZT76T9CuGKVPwwDC4hFmCbdQXOlQ8ggd0FSZqAABiC1yARsZw6MmC5l6MgtErUa6EXn7PInmIUIyfHvLaWbwnJtUyJwyCC2F27XsgTeICdIZjx4kWu5CZy3asKzJUEqWEajvNZyrx0cD8HD+EZjqQyADmIaTJFYNGUEM9ERIPT/geEUf/w4AgJMNgwqyzYPzncgwX7x3sf9YJGgMz1273eoQDsHQ9QaTEn0WbIFyyWVnIZmhevRdDcMKPIBOjvnvYA4PBs+wKxMGH19eldKizJx9bl2MyXQ/C4YKHHZ+ynCuTg/cUAIN/vHSid8uG9k90z03bDkZM48Hs8sef4xrkhM5pO3Rm9g0S7Eamyruvt1Zo9f9F1OjfP3+H1NblsHHIe23L45Y3z/E09RJDBRyylKj44dqYifUDlkcgFhLBO9wSnpCWgajIjJXcMpzqNMxU4teQWL0hpRyzU7uJ1JyOP4xTgSII9SMGUxyTFd+QW35PFUwWUZJZwv5W5+YatzC22mHmYNSiJpULmFN/h+6X2CRNKXxiVhitl7mTuHbkD0ffkfkuzXU3ejN8yifOAt52HmrwHZ7s2si1S8IGQ7UppFblduODhssbSw+1LUpmvvBBdjxolJ+4Kjh7TSOWa2iupMsYOeXBd9BKNIYy7eGIFkRUAX8eJ/VgqgU2MJwdYUG3eg6NLbHwvtqldEzELir7P+fPnHaijHeWQveH7S7ItxbmuWvDzzlrXKQ4fgNrHv5VgewJsMvztkkyG+5fiT2uv1rdHDWJ8LlXtpzRl9gddUxVHfIC8ReiymWCVrfgA/44/4kN85LTtJo935AAS/HcoiY94Sg7xbcAW5OjJ1Ey56pg8FueZMOIpbwm07BO7p/XsbU6Ea9CwY3ecjtvpdNY6LzrPO//tDDufO88ugVlgrIuqdh9DnvdiLqqaCerMS3dqKXJGOUmD783kTOOMSV82qwkA5L7W5flkzGcSdxMYypva6DMMvETOqi1JSuM0m0t2zlWSPcNJ/8sO52mdtcv9ymF/kBNohxTWyKrIhqT6QybXUvnM5LHTmsUsRz21Vojvm5sUnwhyOXUwcmWvwxOU89AANO3nmP2GpoMVmqr9Z8tF9e8TKEtrn4c+NDi5vD9B3lku76wh78/l8kzKHVPBzI3Eksd8D04hM7FMrHJfM5HyJbJDkGrlzOBB6cOYVKxd4gFY+SMS/wGJFAysmyDGJKL2UMedAc0/a5RUFgU3GZMnxjm+yB39yZQnhnP9yh7vU8XPn4yg/oW/kAuMkHqjv5CLIki2u+bYHXf4ueNerjnPZL9Hf1E2y23LV5b4tEu6W6qDleEtqJq+IkkaB9HEBZYFILA5sTzoaztJJ0H4L0y7/+kKZyELsoV2JcHhL7nJdL1qM33VNJquV6ym69JsUIh217olZ5tB7rNwfBLvscSDKRqlNn2Nz3ORvVpU6WupklboTW36XM2CVr2lpKU1e0NIT2QifaNTsSdTsdeWiqIHEHk44KL6pIL09RLdzpcqBVsUBdd89tpp5DRGR0GSQKQscfbq1rhK77BP53C1WNoBi41WopijjtweiBakXRoJocIpFrXGkoDgvE7hzE8TANGg53mxn7cVu4mrHDzg0gShvpHLv5KS9mBGuPFXQs4b/Cz8b2zbILXCNfo+gNEZ9BbTd2QOj6FgV6EF4GC6oTObvm3yDU65qiKbqvtf7r9KAERkzBBbYLTkl5x+C5k+C6ELx5UVqq8pGk+lUcXWjXodVR2IKV2eoG2J9D8mZZlDsGGmMtS4h12QqpfbY+EVJPr/cX/DUzn4CFOPVL9ZbJROxo88DibiLCCwS0XB304JBxfMuaDYLPWQAzPJ9QWhVJ4hlLp3cuSTMXL/hEVQCp1HZoNBfUxZ3cQNnGeyrz/VlBbIudZ6E92kJSMMxaYIHGK/JevYWtAEvJTA9Yn5m4K9Sy95Tv1s/wqka4ksBrgZDaLEoqk8DaTvGtAwtqUFAzicOXXxzBRf0LCRuvMs3aHetU3HOnITQsdFoJpnzKQtNY+5JQIaRAAwh6haYrNPAcBghWn1a9mkiNlUf6OhU1fnRUvqoV0ex9k8BTuEz9pEBCZflWCVj3c00JZeEWONvNuVZl4pM2FNpXxoUOGyK8dky7aCGmNY9C0F1eCmiWNmqMSrsNEVBgfWospm8/Re8VGzTfCUadUPmo0UkbfRyLiNAkAI+2GtuBPW1TTYzsOR6Zad/MzJnXRNpN1b33jdFcunzUtuKj+fOPJWI7yIBC1MqzdffU6bXwClBybiUwjcBLdAKbMV15cVeq0ZorxLriglP5uHgQe3Vn0M/QDX5xRRQC5Ncs3zF8Y3UtddchIYQYJELg6CkLzKO1ZDrQ3h4eYeCKUkpNCBbTRUfWV7AYje9jtOlNVHbcwisCr3MKYzxzz/5eWi3aGDqeZaT7l2xCyF5S9t8L75XDabOmnvTDa5s7zzpLPNMaS0DcWAu+rYMkf//rsYbpFyEN3SMIBMBpW/mg2NuClHwTCct+236yr9bbSyPIiGbBEcfm+plegr9Pfj/cSKgktYWvxmMWB30DNH0PqREjJSPdexW374eeRzglJYjLD4l9AIC4+K/5PYkx0JQk81QZO6IO1mTgxsSRlcNSbcBTm5oIq7C924KyZlfnBXqKB0XfUjAJzWFC4PhSr2+XfrYVRF+bPPFC4TiSXWYhUwayx+6TETmjd/TgEZuedaiaxAl2eSBtOKeVmK8m5d53AJR9ovc1KKGVNB4RXWKCBWXUrU/Tp3vmPqBLyFzC6yjdYKET9Kb+pnENMfEqPJR6Vfllw8V8fBuDbWr6Ar6ve7zWxey6r6t+XP125pLQvrlFHRd2WObDQ+umF0Fl1HfBFZxTaLz5G5DB//Cw==]==]},
{".slimeos/lib/wm.lua", 6263, 462243492, [==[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]==]},
{".slimeos/lib/drivers.lua", 5074, 1193424777, [==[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]==]},
{".slimeos/lib/apps/devices.lua", 7980, 3092037198, [==[lRlrb9tG8rt+xUK+A8iYYS05TQM19gdbaXJQcjGaw7mBoBz4WEkLU6RAUq8z3N/emdnlcpci5ZqtJe7szvuxM0qSRUHCiijnPPXYbuWxMbtivu/3eglt/f71/htA3lTrMIgXvADIY4+xVZaKMssZLln/P//teyzKkiwv/N1SlFyvokOQsicPMNa5SEteYdz93oWR5UG64BInzsWWM6Zwfht34YTJRmGsspivNMaXTowFqi1RijUPHrRg3+66UNabfJ0oNlG2Wm9QG6nMbTeb4IAYT8qGMZ8Hm6S8QVNK3LFhujAJoge9OvAkyXbsqbK/iLL0S7BuekCuGOtP1NP31PqWHmP9GZ7b7v0GPoTCZAIf9Rp3zbV8WteWy7WIvn8Pj4lir49U+ExP9/rr1wn+davQ5NcUUUZYtw2R3c2Ntb4xBbihp17f09O9PrbxMzaUAW1Y8MgpHz/aTjnttMkHeCbmejKx1vS8wMlV+tQiNkgcOxG3rfXd3eTUvo3/chHNbP27gXYk44dTMh35lQ5MOgP7WMYFT3kuohNm/E5PzfI7bptrAJzet/BfakarDt3Bt5R02vf7M3i3yh/AJzVMljWAfa5hiVgsy49QHRH+sYYvFOi+heSNSXJDoNsGxRsF/1rD5X2CwA/m4RWB7mqQLO8I/F4DZQ02lJ9v0qgUWQqFI9iNsXjk/wJ7OJHHsj38HTz2INLYBTISIchLIFfV7iluzhiU7QriK8cDwhzA0QFOX3hsyOKM/EDAvQReVsCK+BouixTpPz558Kf2EGXdpKM3FK2BuVHRi5awCRJPQYxXwO4c6ZyzwWxUbEIHxHgFBM+RBgA91gC4x/SyRCkPATONlqS56VYDYz09WxMvaX1jB1ScAgQ3HP0OhC5cPK8P8jTuNd+U00RelB4rOAgSG0YSQBHUeGuaQmJsYWc9FTMNFnOWZqWkREqAHNsZu6YXgs5YueSpITagbNmfVwoHN5UETMF+VVtXcK4WGcRPCm4jB4DkIH9FoCmABM/cpgia3/aklbpsAUKgEWw5KoiiTXoRrDrU7Ydw4bE5/IWiLMjAb2ee+rw4FuXnDlHChWQ6Xygn/VoRpK9ziMgfzBHsNURkqzDRqOT70skwaCNKWnyBzC1KaFgWfrQMcmcwfAdQpOgqoRcyviUd/MS/ZlkIN2WZpYUT8y001SIulx5bcixNdUlIBEYjMD6ozB16FMaku8cCJlIm1gEYE8mQ0eHbp1Yl9wNiVGAMPD65lY0kZdQLaPbhP99ngZ8EIU/wFSA9ZcY9xMyQiKL+Z4QCpgIoiUvvZF8l4BC/IM+0AVH86Rl+Vun6SC4D0bG2KDQwp5KGvmRton3NVSavJIu6/w+MbOiOHFA/FvpIUFoRxENpECQRc15u8pSEanVItMlznpZOUQYlr30ABsWIGfuI6NTwgie1J2LbEwVJAyaM/TRYQdcISYBU5UolOBU8lE3JpwoHbihHFtPBTJ/2TBIU9uqEhFg64o5HErYpiheSsxMwy0WGOh6799gnoAw7PrGC/RF52nHxVZrVsS3jKUW08dwetlGjuUgSB2QcSLIexlXH9ELlndAMC+jy1CQ1OEVK9wpuz0jfocQa862IePFi3EvA/XeG2iI6HE9THpU87luzW1MdlUNjn+c5gCtP2oUFqP/sMacPU56cL/KRTEgDzaUbFZWHiB66mk/O4zaeVe7JSFBZ07PuN3DXKiiX/jzJstxx0NxUAX+iQd6Fmxq/VXDnMtZoxLcqCF4WFIGS5jnLZ5XSsamqagWLbxQnjj5NScET1zoWYqWWZzEHzKG9vR9QarWi0TkDj/xts8OrgH6smMZV1SwPa05NgzmBa7dVwZhbwWhWfe1ceSoEF+LnkD4vZ7a+pSgTzOaaOwKsI4WIOVVqhyJDVRSs1G7fOhhsA5FUvl0Fe+dCxsxlxRI8cyYZQl0lsu+vFJbVDSj535D8hNDUsD5DJVoegcNI1Dt2hG64DWfInKlJYivTLoEjZQaNkbxOBxLcbUpWhX9998LX69fsLglKkW5WLBZboJJDsK+DBXyHQW4VLAr08xcXG10Rq6yA0J5p+DLO68vWuKG1Zn3wk95EB8tqeEaXz7UUSvtIdfQkPlL9kuVcYhfqDv+JVhLbuNPrwKy1BNEqizYD54xYuO6LCqYmMjCJUNNvsiXoid/okKYOiWfkvnfbK7ElYB0KY15C5BQwvfBgxN7sL1XpZWux53JoZfA/mJslfA79F5yLgxAcJdJ5Vm3lSFw7GHdwGFTyDXtmn/UH9kbSoffsGsrpO0qOT/iuEN7W3j0eF+GWIPqeFTpQpqThKxa/NIt9WKbU65qNJl7GdbyuRHpTpij4J9VjtXRXSKbqZ7Cbeq/RqDWpaahWS+We4lAscKs6BPdMr+6aqLerGY19VBPldBvdqsC2Ttr4nFG/Xl01guRBJkdXDgThZ5DvuCCSwew6DFGNmVtmsrF38Ig7AsRo6fR/ONMfo9n5yHX8V+4/+kY5fSBHblvLJ3EBz+GcX2cYiuRakd52ideCbfeqL/4DK+2D3sWpb4/1+745ySn2273kve3K7q2cxLuyuyGNMR21FGpD14YJOxXv5NVVwb9BS7opoG5TZwRtfMpZEGZbXgW4zDCKhWsVLNo0sFH4K14UUHba+zDEw1bsWlZSrYZGc90uSw7d5z2qJvVn28FKjL/VEZ4S5GR72HIvhhkYccUCNZzSrYg3EBWRa3bR1pGrrFaTw2ud5ecv6tKpGMT79qJT5xocwZZx0JpsoY/4PnYUPgKeuVm64riTzIvitXW4TET0IIcuHHs9FbSutLJc4E8WaqJWc5xZSVsHNHzdoeflK87k9d3TMZ8dzVlt3F42KADBA91sVA8PWJfoYtNzbNX1H4ywL6jR8YzEvGoeVidSkfR0Ch0wCqo+gDi0d0md5PUIIpX4J5M9S8RF4khStn702+GxKDp2m9dlfd3KLlBdunY0kxZ4YcqfV65xsVeL9/QO5V4GoR3wpjpjP9+kJqPQF/gPtM+EpnJ3FZuOCondyp9n0aZw+mrU7bud4bEzr9XB26oUidS5fOepfyqWgenW3cbSQhoaSINfNNJSI4E8AIIwvxdpnO2cR/q9HDveWE/y1fxUD/f61yMrcmuBdhi+Q1fWKPWrFWqz80i+paem50L8n3q+KzYPwNse9H1j6MwwiOALl7eY0pha9P3kknH/Ag==]==]},
{"SlimeOS.lua", 50022, 616609344, [==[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]==]}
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
local a="https://raw.githubusercontent.com/nemudry1337/slimeos/main/update/"local b=".slimeos/update"local c,d,e=b.."/new",b.."/previous",b.."/journal"local f={{"Finder","System Folder/Finder"},{"Imagewriter","System Folder/Imagewriter"},{"Updater","System Folder/System Update"},{"System","System Folder/System"},{"Loader","SlimeOS.lua"}}local g=...local h=fs.combine("",type(g)=="string"and g or fs.getDir(fs.getDir(shell.getRunningProgram())))if not fs.exists(fs.combine(h,"System Folder/System"))and not fs.exists(fs.combine(h,"SlimeOS.lua"))then for _,sn in ipairs(peripheral.getNames())do local okT,tp=pcall(peripheral.getType,sn)if okT and tp=="drive"then local okD,hd=pcall(disk.hasData,sn)if okD and hd then local okM,mp=pcall(disk.getMountPath,sn)if okM and type(mp)=="string"and mp~=""then if fs.exists(fs.combine(mp,"SlimeOS.lua"))or fs.exists(fs.combine(mp,"System Folder/System"))or fs.exists(fs.combine(mp,".slimeos/System.pack.lua"))then h=fs.combine("",mp)break end end end end end end;local function i(j)local k,l=1,0;for m=1,#j do k=(k+j:byte(m))%65521;l=(l+k)%65521 end;return l*65536+k end;local function n(o)if not fs.exists(o)or fs.isDir(o)then return nil end;local p=fs.open(o,"rb")if not p then return nil end;local q=p.readAll()p.close()return q end;local function r(o,q)local s=fs.getDir(o)if s~=""and not fs.exists(s)then fs.makeDir(s)end;local p,t=fs.open(o,"wb")if not p then error("Cannot write "..o..": "..tostring(t),0)end;p.write(q)p.close()end;local function u(o,v,w)local x=n(o)return x~=nil and#x==v and i(x)==w end;local function y(z)print(z)end;local function A(o)local B=fs.getFreeSpace(o)return type(B)=="number"and B or math.huge end;local function C(D)write(D.." (y/n) ")while true do local E,F=os.pullEvent("char")F=F:lower()if F=="y"or F=="n"then print(F)return F=="y"end end end;local function G()print("")print("Press any key...")os.pullEvent("key")end;local function H()local p=fs.open(fs.combine(h,"System Folder/System"),"r")if not p then return 0,"unknown"end;local I=p.readLine()or""p.close()local J,K=I:match("^%-%- SlimeOS System (.-) build (%d+)$")if K then return tonumber(K),J end;return 0,"earlier version"end;local function L()local z=n(e)if not z then return true end;local M={}for E,B in ipairs(f)do local N=z:match("\n"..B[1].." (%d)")or z:match("^"..B[1].." (%d)")local O=fs.combine(h,B[2])local P,t=pcall(function()if N=="1"then local Q=d.."/"..B[1]if fs.exists(Q)then if fs.exists(O)then fs.delete(O)end;fs.copy(Q,O)if fs.getSize(O)~=fs.getSize(Q)then error("copy is incomplete",0)end elseif not fs.exists(O)then error("file and its backup copy are missing",0)end elseif N=="0"and fs.exists(O)then fs.delete(O)end end)if not P then M[#M+1]=B[2].." ("..tostring(t)..")"end end;if#M==0 then fs.delete(e)end;return#M==0,M end;local function R(S,T)local p,t=http.get(S..T.."?t="..os.epoch("utc"),nil,true)if not p then error("Cannot download "..T..": "..tostring(t),0)end;local U=p.getResponseCode and p.getResponseCode()or 200;local q=p.readAll()p.close()if U~=200 or not q then error("Cannot download "..T.." (HTTP "..tostring(U)..")",0)end;return q end;local function V(z)local W={files={}}for I in z:gmatch("[^\r\n]+")do local X,Y=I:match("^(%S+)%s*(.*)$")if X=="slimeos-update"then W.format=tonumber(Y)elseif X=="build"then W.build=tonumber(Y)elseif X=="version"then W.version=Y elseif X=="file"then local T,v,w=Y:match("^(%S+) (%d+) (%d+)$")if T then W.files[T]={size=tonumber(v),sum=tonumber(w)}end end end;if W.format~=1 or not W.build or not W.version or W.version==""then error("The update server sent an unreadable manifest.",0)end;for E,B in ipairs(f)do local Z=W.files[B[1]]if not Z or Z.size<1 or Z.size>200000 then error("The update manifest is incomplete ("..B[1]..").",0)end end;return W end;local function _()y("SlimeOS System Update")y("---------------------")if fs.exists(e)then y("A previous update did not finish.")if C("Put the previous System files back?")then local P,M=L()if P then y("Previous files restored.")else y("Could not restore:")for E,B in ipairs(M)do y(" "..B)end;y("Copies are in /"..d)end;G()end;return end;local K,a0=H()y("Installed: "..a0 ..(K>0 and" (build "..K..")"or""))local S=a;local a1=n(fs.combine(h,"System Folder/Update Server"))if a1 and a1:match("^https?://")and not a1:find("YOUR_USER",1,true)then S=a1:match("^(%S+)")end;if not S:match("/$")then S=S.."/"end;if not http then y("HTTP is turned off on this server or computer.")return G()end;y("Server: "..S)local a2,a3=http.checkURL(S.."manifest")if not a2 then y("This address is not allowed: "..tostring(a3))return G()end;y("Checking for updates...")local W=V(R(S,"manifest"))if W.build<=K then y("Your System software is up to date.")return G()end;local a4,a5,a6,a7=0,{},0,0;for E,B in ipairs(f)do local Z=W.files[B[1]]local O=fs.combine(h,B[2])local a8=fs.exists(O)and not fs.isDir(O)and fs.getSize(O)or 0;a4=a4+Z.size;a7=a7+Z.size-a8;if a7>a6 then a6=a7 end;a5[#a5+1]={name=B[1],target=O,info=Z,had=fs.exists(O)}end;y("")y("New: "..W.version.." (build "..W.build.."), "..math.ceil(a4/1024).." KB")if not C("Download and install it?")then return end;if A("")<a4*2+8192 then error("Not enough free space on the computer's drive.",0)end;if A(h)<a6+1024 then error("Not enough free space on the System Disk.",0)end;fs.delete(c)fs.makeDir(c)for m,a9 in ipairs(a5)do write("Downloading "..a9.name.." ("..m.."/"..#a5 ..")... ")local q=R(S,a9.name)if#q~=a9.info.size or i(q)~=a9.info.sum then error(a9.name.." arrived damaged or the server is still updating. Try again later.",0)end;r(c.."/"..a9.name,q)if not u(c.."/"..a9.name,a9.info.size,a9.info.sum)then error("Cannot save "..a9.name.." on the computer's drive.",0)end;print("ok")end;y("Installing...")fs.delete(d)fs.makeDir(d)local aa={}for E,a9 in ipairs(a5)do aa[#aa+1]=a9.name.." "..(a9.had and"1"or"0")end;r(e,table.concat(aa,"\n").."\n")local P,t=pcall(function()for E,a9 in ipairs(a5)do if a9.had then local ab=d.."/"..a9.name..".tmp"fs.copy(a9.target,ab)if fs.getSize(ab)~=fs.getSize(a9.target)then error("Cannot back up "..a9.name,0)end;fs.move(ab,d.."/"..a9.name)end end;for E,a9 in ipairs(a5)do if fs.exists(a9.target)then fs.delete(a9.target)end;fs.copy(c.."/"..a9.name,a9.target)if not u(a9.target,a9.info.size,a9.info.sum)then error("Verification failed: "..a9.name,0)end end end)if not P then y("Update failed: "..tostring(t))local ac,M=L()if ac then y("The previous System software was put back.")else y("Could not put back everything:")for E,B in ipairs(M)do y(" "..B)end;y("Copies of the old files are in /"..d)end;return G()end;if fs.exists("/SlimeOS_Boot.lua")and not fs.isDir("/SlimeOS_Boot.lua")then pcall(r,"/SlimeOS_Boot.lua",[===[local function a(b,c,d)term.setBackgroundColor(colors.lightGray)term.setTextColor(colors.black)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local w,h=term.getSize()local bw=math.min(w-4,42)local bx=math.max(2,math.floor((w-bw)/2)+1)local by=math.max(2,math.floor((h-7)/2)+1)for r=0,6 do term.setCursorPos(bx+1,by+r+1)term.setBackgroundColor(colors.gray)term.write(string.rep(" ",bw))term.setCursorPos(bx,by+r)term.setBackgroundColor(r==0 and colors.blue or colors.white)term.write(string.rep(" ",bw))end;term.setCursorPos(bx+2,by)term.setBackgroundColor(colors.blue)term.setTextColor(colors.white)term.write("SlimeOS")term.setBackgroundColor(colors.white)term.setTextColor(colors.black)term.setCursorPos(bx+2,by+2)term.write((b or""):sub(1,bw-4))if c then term.setCursorPos(bx+2,by+3)term.write(c:sub(1,bw-4))end;if d then term.setCursorPos(bx+2,by+5)term.setTextColor(colors.gray)term.write(d:sub(1,bw-4))end end;local e={"BBBBBBBBBBB.","BBLLLLLLBBBB","BBLLLBBLBBBB","BBLLLBBLBBBB","BBLLLLLLBBBB","BBBBBBBBBBBB","BBBBBBBBBBBB","BWWWWWWWWWWB","BWBBBBBBBBWB","BWWWWWWWWWWB","BWBBBBBBWWWB","BBBBBBBBBBBB"}local f={["."]=colors.lightGray,B=colors.blue,L=colors.lightGray,W=colors.white}local function g(cx,cy)local bg,fg,bits=nil,nil,{}for py=0,2 do for px=0,1 do local c=f[e[cy*3+py+1]:sub(cx*2+px+1,cx*2+px+1)]if not bg then bg=c elseif c~=bg and not fg then fg=c end;bits[#bits+1]=c end end;if not fg then fg=bg end;local br=bits[6]local z=0;for i=1,5 do if bits[i]~=br then z=z+2^(i-1)end end;return string.char(128+z),(bg==br and fg or bg),br end;local function N(O)local w,h=term.getSize()term.setBackgroundColor(colors.lightGray)if term.setCursorBlink then term.setCursorBlink(false)end;term.clear()local cx,cy=math.max(1,math.floor((w-6)/2)+1),math.max(1,math.floor((h-4)/2)+1)for j=0,3 do for i=0,5 do local ch,fg,bg=g(i,j)term.setCursorPos(cx+i,cy+j)term.setTextColor(fg)term.setBackgroundColor(bg)term.write(ch)end end;term.setCursorPos(cx+2,cy+2)term.setTextColor(O and colors.blue or colors.white)term.setBackgroundColor(colors.white)term.write(O and"?"or" ")end;local function W()local X=nil;for _,U in ipairs(peripheral.getNames())do local Y,Z=pcall(peripheral.getType,U)if Y and Z=="drive"then local _,a0=pcall(disk.hasData,U)if _ and a0 then local a1,a2=pcall(disk.getMountPath,U)if a1 and type(a2)=="string"and a2~=""then local a3=fs.combine(a2,"SlimeOS.lua")if fs.exists(a3)and not fs.isDir(a3)then local a4=fs.combine(a2,"System Folder/System")if fs.exists(a4)and not fs.isDir(a4)then return a3 end;local a5=fs.combine(a2,".slimeos/System.pack.lua")if not X and fs.exists(a5)and not fs.isDir(a5)then X=a3 end end end end end end;return X end;local function a6(a7)local a8=true;local a9=a7 and os.startTimer(0.65)or nil;while true do local aa={os.pullEventRaw()}if aa[1]=="terminate"then return false end;if a7 and aa[1]=="timer"and aa[2]==a9 then a8=not a8;N(a8)a9=os.startTimer(0.65)elseif aa[1]=="disk"or aa[1]=="disk_eject"or aa[1]=="peripheral"or aa[1]=="peripheral_detach"or aa[1]=="key"then return true end end end;while true do local ab=W()if ab then local ac,ad=pcall(shell.run,"/"..fs.combine("",ab))a("SlimeOS has stopped.",ac and"Press a key to restart it."or tostring(ad):sub(1,38),"Ctrl+T returns to the shell.")if not a6(false)then return end else N(true)if not a6(true)then return end end end]===])end;fs.delete(d)for _,ob in ipairs({".slimeos/System.pack.lua",".slimeos/Finder.pack.lua",".slimeos/lib"})do local op=fs.combine(h,ob)if fs.exists(op)then pcall(fs.delete,op)end end;local usp=fs.combine(h,"System Folder/Update Server")if not fs.exists(usp)or(n(usp)or""):find("YOUR_USER",1,true)then pcall(r,usp,S.."\n")end;fs.delete(e)fs.delete(c)y("")y("System updated to "..W.version.." (build "..W.build..").")y("The computer will restart now.")G()os.reboot()end;local P,t=pcall(_)if not P then print("")print(tostring(t))G()end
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
