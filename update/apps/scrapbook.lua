local a,b,c,d,e=...local f=nil;local function g()if d.focus("scrapbook")then return end;local h="SCRAPBOOK\n\nOne clipping per page,\nkept between sessions.\n\n[<] [>]  turn pages\n[+Paste] new page from\n         Clipboard\n[Copy] [Cut] [Del] page\n[?]      this guide\n\nEdit menu works too.\nWheel/Up/Down: scroll."local i=f or b.readTable(a)or{h}local function j()local k,l=b.writeTable(a,i)if k then f=nil else f=i end;return k,l end;if not i.art then for _,p in ipairs({
[==[
   /\_/\
  ( o.o )
   > ^ <    MEOW!
  /     \
 (__| |__)]==],
[==[
     .----------.
    /            \
   |   []    []   |
   |              |
   |      __      |
   '.____________.'
     SLIME SAYS HI]==],
[==[
       *        .      *
          /\          .
    ____/  \____
   /    \  /    \     ()
  /  []  \/  []  \   /||\
  |      __      |    ||
 _|_____|  |_____|____||___]==],
[==[
       /\        .    *
      /  \    *
     | () |         .
     |    |    *
    /|/\/\|\
   /_||||||_\
      *  *     TO THE MOON!]==],
[==[
      _ _
    _(_X_)_
   (_>( )<_)
     (_X_)\
        |  __
     __ | /_/
     \_\|/     FOR YOU]==]})do i[#i+1]=p end;i.art=true;f=i end;if f then j()end;local function m(n,o)local p={}for q in(n.."\n"):gmatch("([^\n]*)\n")do if#q<=o then p[#p+1]=q else local r=""for s in q:gmatch("%S+")do local t=s;while#t>o do if r~=""then p[#p+1]=r;r=""end;p[#p+1]=t:sub(1,o)t=t:sub(o+1)end;if r==""then r=t elseif#r+1+#t<=o then r=r.." "..t else p[#p+1]=r;r=t end end;p[#p+1]=r end end;return p end;local u={idx=#i>0 and 1 or 0,off=0,items=i,save=j,help=false}function u.add(v)local w=math.max(1,u.idx)table.insert(i,w,tostring(v))u.idx,u.off,u.help=w,0,false end;function u.del()if i[u.idx]then table.remove(i,u.idx)u.idx=#i>0 and e(u.idx,1,#i)or 0;u.off=0 end end;function u.go(x)if#i>0 then u.idx=(u.idx+x-1)%#i+1 end;u.off,u.help=0,false end;local function y()return u.help and"Guide"or u.idx.."/"..#i end;d.createWindow({kind="scrapbook",title="Scrapbook",x=8,y=3,w=36,h=12,minW=30,minH=8,resizable=false,state=u,onDraw=function(z,A)local B,C=A:width(),A:height()local D=y()A:fill(1,1,B,C," ",colors.black,colors.white)A:fill(1,1,B,1," ",colors.black,colors.lightGray)A:text(1,1,"[<]",colors.black,colors.lightGray)A:text(5,1,D,colors.black,colors.lightGray)A:text(6+#D,1,"[>]",colors.black,colors.lightGray)A:text(B-2,1,"[?]",colors.black,colors.lightGray)local v=u.help and h or tostring(i[u.idx]or"The Scrapbook is empty.\n\nCopy some text, then click\n[+Paste].")local E=m(v,B-1)local F=C-3;u.off=e(u.off,0,math.max(0,#E-F))for G=1,F do local H=E[G+u.off]if H then A:text(1,1+G,H,colors.black,colors.white)end end;if u.off>0 then A:text(B,2,"\30",colors.black,colors.white)end;if u.off+F<#E then A:text(B,1+F,"\31",colors.black,colors.white)end;A:text(1,C-1,("-"):rep(B),colors.lightGray,colors.white)local I=not u.help and i[u.idx]~=nil;A:text(1,C,"[+Paste]",c.getClipboardText()and colors.black or colors.gray,colors.lightGray)A:text(10,C,"[Copy]",I and colors.black or colors.gray,colors.lightGray)A:text(17,C,"[Cut]",I and colors.black or colors.gray,colors.lightGray)A:text(23,C,"[Del]",I and colors.black or colors.gray,colors.lightGray)end,onClick=function(z,J,K)local B,C=z.w-2,z.h-2;if K==1 then local L=#y()if J>=B-2 then u.help=not u.help;u.off=0 elseif J<=3 then u.go(-1)elseif J>=6+L and J<=8+L then u.go(1)end elseif K==C then local M=not u.help and i[u.idx]or nil;if J<=8 then local n=c.getClipboardText()if n then u.add(n)j()end elseif M and J>=10 and J<=15 then c.setClipboardText(M)elseif M and J>=17 and J<=21 then c.setClipboardText(M)u.del()j()elseif M and J>=23 and J<=27 then u.del()j()end end end,onScroll=function(z,N)u.off=math.max(0,u.off+N)end,onKey=function(z,x)if x==keys.left then u.go(-1)elseif x==keys.right then u.go(1)elseif x==keys.up then u.off=math.max(0,u.off-1)elseif x==keys.down then u.off=u.off+1 else return false end;return true end})end;return g