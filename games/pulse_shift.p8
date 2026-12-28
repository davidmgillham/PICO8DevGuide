pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- pulse shift
-- a one-button rhythm runner
-- music: j.s. bach, bwv 846
-- prelude, after kroll 1866

-- each route has 5 checkpoints.
-- 24 beats per section, 26 frames per beat.
-- ^ spark, w pair, s saw, p launch pad
-- o boost ring, * shard, digits are flight gaps
-- = low platform, + upper step (two beats each)
-- lane, then six groups of four beats
function routes()
 names={"neon quay","wild canopy",
  "cinder mill","polar lift","nova run"}
 colors={{12,14,13,1},{11,10,3,1},
  {9,10,4,2},{7,12,13,1},{14,12,2,1}}
 maps={
 {
 "r.... ^... ^... ^.*. ..^. ....",
 "r.... =... .^.. .=.. ..w. ....",
 "r...^ ..w. ...= *..w ...^ ....",
 "r...w ...= .+.. ...^ ..^. ....",
 "r...^ .^.. .=.+ ...* ..w. ...."
 },{
 "r.... p... ..p. ...= ..^. ....",
 "r...p ...= ...p ...* ..w. ....",
 "r...s ...s ..=. +... ..p. ....",
 "r...p ...^ ..s. .=*. p..s ....",
 "r...s ..^. .p.. .=*+ ...s ...."
 },{
 "r.... o... ...o .... .o.. ....",
 "r...o ..=* ..p. ..o. ..^. ....",
 "r...p ...o ...^ ..s. *..o ....",
 "r...s ..o. .=.+ ...s ..^. ....",
 "r...o ...s .^.. o..= *..p ...."
 },{
 "u.... ^... ..=* ...w ..^. ....",
 "u...p ...s ..=. +... ..w. ....",
 "f.... .3.. .2.. *..3 ...4 ....",
 "f.... 3... 4..3 ..2. .*.. 3...",
 "u...^ ..o. ..p. ..=. ..w. ...."
 },{
 "r...w ..o. .=*+ ...s ..w. ....",
 "f.... 3..2 ..4. .3.. 2..3 ....",
 "u...s .^.. p... o..= *..w ....",
 "f.... 4..2 ..3. *..4 ..2. ....",
 "r...p ..o. ..s. .=.+ ...w ...."
 }}
end

function _init()
 routes()
 cartdata("pulse_shift_v1")
 unlocked=mid(1,dget(0),5)
 level=unlocked
 clock=0
 state="title"
 dust={}
 events={}
 gate=0
 wipe=0
 music(0,400,7)
 menuitem(1,"course select",select_course)
 menuitem(2,"restart course",function()
  if state=="play" or state=="crash" then
   start_run(true)
  end
 end)
end

function select_course()
 state="select"
 level=min(level,unlocked)
 dust={}
 gate=10
 wipe=10
end

function start_run(fresh)
 section=1
 if not fresh then section=max(1,dget(10+level)) end
 falls=0
 misses=0
 build_track()
 wipe=10
end

function build_track()
 local row=maps[level][section]
 lane=sub(row,1,1)
 -- each checkpoint adds one pixel per beat
 speed=26+(level-1)*5+section-1
 flying=lane=="f"
 grav=lane=="u" and -1 or 1
 ground=64+36*grav
 pos=0
 grounded=not flying
 decks={}
 vy=0
 y=flying and 64 or ground-4*grav
 spin=0
 buffer=0
 armor=misses>=3
 guard=0
 dust={}
 events={}
 state="play"
 local beat=0
 local id=0
 for s=1,section-1 do
  local prev=maps[level][s]
  for j=2,#prev do
   if sub(prev,j,j)=="*" then id+=1 end
  end
 end
 for j=2,#row do
  local t=sub(row,j,j)
  if t!=" " then
   if t=="=" or t=="+" then
    add(decks,{x=beat*speed,h=t=="=" and 18 or 36})
   elseif t!="." then
    local obj={k=t,x=beat*speed,h=10}
    if t=="*" then
     id+=1
     obj.bit=shl(1,id-1)
     obj.y=flying and 64 or ground-24*grav
    elseif flying then
     obj.y=64+(tonum(t)-3)*13
    elseif t=="p" or t=="o" then
     add(events,{k="wall",x=obj.x+speed*0.62,h=t=="p" and 25 or 34})
    end
    add(events,obj)
   end
   beat+=1
  end
 end
end

function burst(x,y,c,n)
 for i=1,n do
  local a=rnd()
  local v=0.5+rnd(1.8)
  add(dust,{x=x,y=y,vx=cos(a)*v,vy=sin(a)*v,
   c=i%3==0 and 7 or c,life=12+flr(rnd(15))})
 end
end

function hurt()
 if guard>0 or state!="play" then return end
 burst(25,y,8,15)
 if armor then
  guard=64
  armor=false
  sfx(3,3)
  return
 end
 sfx(1,3)
 misses+=1
 falls+=1
 state="crash"
 gate=38
end

function award(e)
 local slot=level+5
 if band(dget(slot),e.bit)==0 then
  dset(slot,bor(dget(slot),e.bit))
 end
 e.used=true
 burst(25,y,10,12)
 sfx(2,3)
end

function advance()
 section+=1
 misses=0
 sfx(2,3)
 if section==6 then
  dset(level,100)
  dset(level+10,0)
  unlocked=max(unlocked,min(level+1,5))
  dset(0,unlocked)
  state="win"
  gate=35
  burst(64,52,10,35)
 else
  if dget(level)<100 then
   dset(level+10,max(section,dget(level+10)))
  end
  build_track()
  wipe=8
  burst(25,y,11,10)
 end
end

function check(e,dx,held)
 local k=e.k
 local h=(ground-y)*grav
 if k=="*" then
  if abs(dx)<8 and abs(y-e.y)<10 then award(e) end
 elseif flying then
  if abs(dx)<9 and abs(y-e.y)>24 then hurt() end
 elseif k=="p" then
  if abs(dx)<7 and h<13 then
   vy=-5.2
   grounded=false
   e.used=true
   sfx(0,3)
   burst(25,y,11,7)
  end
 elseif k=="o" then
  if abs(dx)<10 and h>=14 and (held or buffer>0) then
   vy=-4.4
   e.used=true
   buffer=0
   sfx(2,3)
   burst(25,y,10,9)
  end
 elseif k=="wall" then
  if abs(dx)<9 and h<e.h+2 then hurt() end
 elseif k=="s" then
  if abs(dx)<7 and h<e.h+6 then hurt() end
 else
  local w=k=="w" and 10 or 6
  if abs(dx)<w and h<12 then hurt() end
 end
end

function play(tap,held)
 if btnp(3) then select_course() return end
 pos+=1
 if flying then
  vy=mid(-1.45,vy+(held and -0.21 or 0.17),1.45)
  y=mid(19,y+vy,109)
  if y==19 or y==109 then vy=0 end
 else
  buffer=max(0,buffer-1)
  if tap then buffer=7 end
  if grounded and buffer>0 then
   vy=-3.7
   buffer=0
   sfx(0,3)
  end
  local feet=(ground-y)*grav-4
  vy+=0.23
  y+=vy*grav
  local travel=pos*speed/26
  local floor_h=0
  for deck in all(decks) do
   local offset=travel-deck.x
   if offset>=-2 and offset<=2*speed+2 and feet>=deck.h then
    floor_h=max(floor_h,deck.h)
   end
  end
  grounded=(ground-y)*grav<=floor_h+4
  if grounded then
   y=ground-(floor_h+4)*grav
   vy=0
   spin=0
  else
   spin+=0.024
  end
  for deck in all(decks) do
   local offset=travel-deck.x
   if offset>=6 and offset<=2*speed-6 and
    (ground-y)*grav<deck.h-5 then hurt() end
  end
 end
 guard=max(0,guard-1)
 for e in all(events) do
  local dx=e.x-pos*speed/26
  if e.k=="s" then e.h=10+4*sin(pos/52) end
  if abs(dx)<12 and not e.used then check(e,dx,held) end
 end
 if state!="play" then return end
 local pct=flr((section-1)*20+pos*20/624)
 if pct>dget(level) then dset(level,pct) end
 if pos>=624 then advance() end
end

function _update60()
 clock=(clock+1)%15600
 gate=max(0,gate-1)
 wipe=max(0,wipe-1)
 for p in all(dust) do
  p.x+=p.vx
  p.y+=p.vy
  p.vy+=0.055
  p.life-=1
  if p.life<=0 then del(dust,p) end
 end
 local held=btn(4) or btn(5)
 local tap=held and not lastkey
 lastkey=held
 if state=="play" then
  play(tap,held)
 elseif state=="crash" then
  if gate==0 then build_track() end
 elseif state=="title" then
  if tap then select_course() end
 elseif state=="win" then
  if clock%22==0 then burst(16+rnd(96),26+rnd(45),10,10) end
  if tap and gate==0 then
   level=min(5,level+1)
   select_course()
  end
 elseif state=="select" then
  if btnp(0) then level=max(1,level-1) end
  if btnp(1) then level=min(5,level+1) end
  if tap and gate==0 and level<=unlocked then
   start_run(btn(5))
  end
 end
end
-->8
-- scenery
function sun(x,y,r,c)
 circfill(x,y,r,c)
 for i=0,r,3 do
  local w=sqrt(r*r-i*i)
  line(x-w,y+i,x+w,y+i,bg)
 end
end

function cog(x,y,r,t,c)
 circ(x,y,r,c)
 circ(x,y,r-1,c)
 for j=1,8 do
  local a=t+j/8
  local dx=cos(a)
  local dy=sin(a)
  line(x,y,x+dx*r,y+dy*r,c)
  local xx=x+dx*(r+1)
  local yy=y+dy*(r+1)
  rectfill(xx-1,yy-1,xx+1,yy+1,c)
 end
 circfill(x,y,3,c)
 pset(x,y,bg)
end

function scenery(d)
 local pal=colors[level]
 ink,glow,shade,bg=unpack(pal)
 cls(bg)
 for i=1,35 do
  local x=(i*37-d/9)%128
  local sy=(i*73)%103
  pset(x,sy,i%4==0 and glow or shade)
 end
 if level==1 then
  sun(91,40,22,14)
  for i=0,9 do
   local x=(i*16-d/5)%160-16
   local top=52+i*23%36
   rectfill(x,top,x+15,110,0)
   line(x,top,x+15,top,13)
   line(x+2,top,x+2,top-5,0)
   for j=0,3 do
    local h=top+4+j*5
    line(x+4,h,x+8,h,j==i%5 and 12 or 1)
   end
  end
  rectfill(0,90,127,127,1)
  for i=1,18 do
   local x=(i*47-d/3)%136
   line(x,90+i%10,x+6,90+i%10,i%4==0 and 14 or 13)
  end
 elseif level==2 then
  circfill(90,33,17,10)
  for i=0,7 do
   local x=(i*24-d/5)%192-29
   local sy=35+i*19%26
   rectfill(x,sy,x+17,100,3)
   rectfill(x+14,sy,x+20,100,12)
   for j=0,3 do
    local h=sy+(clock/2+j*19)%60
    line(x+15+j,h,x+15+j,h+4,7)
   end
   circfill(x+5,sy,10,3)
   circfill(x+11,sy-4,7,3)
  end
  for i=0,6 do
   local x=(i*28-d/3)%196-26
   circfill(x,94+i%3*3,17,0)
   circfill(x+12,91,9,0)
   line(x,0,x,23+i%3*7,3)
   circfill(x,21+i%3*7,3,3)
  end
 elseif level==3 then
  for i=0,5 do
   local x=(i*34-d/4)%204-35
   rectfill(x,0,x+5,110,0)
   line(x+6,0,x+6,110,4)
   cog(x+2,41+29*(i%2),17,clock/400*(i%2*2-1),4)
  end
  rectfill(0,92,127,127,8)
  for i=1,17 do
   local x=(i*23-d/3)%140
   line(x,92+i%7,x+7,92+i%7,9)
   pset(x,93-(clock/2+i*17)%55,9)
  end
 elseif level==4 then
  for x=0,127,2 do
   local h=20+8*sin(x/83+clock/350)
   line(x,h,x,h+17+7*sin(x/63),13)
   line(x,h,x,h+5,12)
  end
  for i=0,5 do
   local x=(i*39-d/6)%234-45
   local h=38+i*13%24
   for j=0,37 do
    line(x-j,h+j,x+j,h+j,13)
    if j<9 then line(x-j,h+j,x+j,h+j,6) end
   end
   rectfill(x-30,h+38,x+30,100,13)
  end
 else
  circfill(85,43,25,2)
  circfill(79,38,21,13)
  oval(43,36,122,54,14)
  oval(41,34,124,56,2)
  circfill(69,33,4,2)
  circfill(80,28,2,2)
  for i=1,11 do
   local x=(i*37-d/3)%150
   local h=i*29%90
   line(x,h,x+5,h,13)
   pset(x,h,12)
  end
 end
end

function trackline(gy,g,scroll)
 rectfill(0,gy,127,gy+g*28,0)
 line(0,gy,127,gy,ink)
 line(0,gy+g,127,gy+g,7)
 line(0,gy+g*4,127,gy+g*4,shade)
 for i=0,8 do
  local x=i*16-scroll%16
  line(x,gy+g*5,x-6,gy+g*11,shade)
  line(x+3,gy+g*6,x+7,gy+g*6,ink)
 end
end

function gem(x,y,c)
 for i=-4,4 do
  local w=3-abs(i)*0.75
  line(x-w,y+i,x+w,y+i,c)
 end
 line(x-1,y,x,y-2,7)
end

function platform(deck,x)
 local top=ground-grav*deck.h
 local right=x+2*speed-1
 local base=top+grav*18
 if deck.h>18 then
  rectfill(x+6,ground,right-6,base,0)
  rect(x+6,ground,right-6,base,8)
 end
 for u=x+9,right-8,7 do
  line(u-3,base,u,base-9*grav,8)
  line(u,base-9*grav,u+3,base,14)
 end
 rectfill(x,top,right,top+grav*5,0)
 line(x,top,right,top,7)
 line(x,top+grav,right,top+grav,ink)
 for u=x+3,right-4,8 do
  line(u,top+grav*4,u+3,top+grav*4,ink)
 end
end

function hazard(e,x)
 local k=e.k
 local g=grav
 local h=ground
 if k=="*" then
  gem(x,e.y,10)
 elseif flying then
  for sign=-1,1,2 do
   local tip=e.y+27*sign
   rectfill(x-6,tip,x+6,tip+sign*85,0)
   rect(x-6,tip,x+6,tip+sign*85,shade)
   line(x-5,tip,x+5,tip,glow)
   line(x-5,tip+sign*2,x+5,tip+sign*2,7)
   line(x,tip+sign*6,x,tip+sign*13,ink)
  end
 elseif k=="p" then
  rectfill(x-7,h,x+7,h-g*3,11)
  line(x-4,h-g*5,x,h-g*8,11)
  line(x+4,h-g*5,x,h-g*8,11)
 elseif k=="o" then
  local cy=h-24*g
  circ(x,cy,8,10)
  circ(x,cy,6,7)
  circfill(x,cy,3,10)
 elseif k=="wall" then
  local top=h-g*e.h
  rectfill(x-6,h,x+6,top,0)
  rect(x-6,h,x+6,top,8)
  line(x-6,top,x+6,top,7)
  for j=4,e.h-3,6 do
   line(x-3,h-j*g,x+3,h-(j+3)*g,2)
  end
 elseif k=="s" then
  local cy=h-g*e.h
  line(x,h,x,cy,0)
  circfill(x,cy,6,0)
  cog(x,cy,5,pos/40,8)
  pset(x,cy,7)
 else
  local count=k=="w" and 2 or 1
  for j=1,count do
   local u=x+j*8-4*(count+1)
   for i=0,4 do
    line(u-i,h-(10-i*2)*g,u+i,h-(10-i*2)*g,8)
   end
   line(u-4,h,u,h-10*g,7)
   line(u+4,h,u,h-10*g,14)
   line(u-2,h-g,u+2,h-g,0)
  end
 end
end

function pilot(x,py,a,fly)
 if fly then
  for i=-4,4 do
   line(x-4,py+i,x+6-abs(i)*3,py+i,abs(i)>2 and ink or 7)
  end
  line(x-2,py,x+2,py,1)
  line(x-5,py,x-8-clock%4,py,9)
 else
  for j=0,3 do
   local u=a+j/4
   local ax=x+cos(u)*5
   local ay=py+sin(u)*5
   local bx=x+cos(u+0.25)*5
   local by=py+sin(u+0.25)*5
   line(ax,ay,bx,by,7)
  end
  circfill(x,py,3,ink)
  circfill(x,py,2,0)
  line(x,py-1,x+1,py-1,7)
 end
end
-->8
-- menus and hud
function center(str,y,c)
 local x=64-#str*2
 print(str,x,y+1,0)
 print(str,x,y,c)
end

function panel(x,y,w,h,c)
 rectfill(x,y,x+w,y+h,0)
 rect(x,y,x+w,y+h,c)
end

function logo(word,y,c)
 local glyphs={
  p="u h h u g g g",u="h h h h h h e",
  l="g g g g g g v",s="f g g e 1 1 u",
  e="v g g u g g v",h="h h h v h h h",
  i="v 4 4 4 4 4 v",f="v g g u g g g",
  t="v 4 4 4 4 4 4"}
 for k=1,#word do
  local rows=split(glyphs[sub(word,k,k)]," ",false)
  for j=1,7 do
   local bits=ord(rows[j])-48
   if bits>9 then bits-=39 end
   for i=0,4 do
    if band(bits,16>>i)>0 then
     local x=11+(k-1)*21+i*3+(7-j)
     local sy=y+j*3
     rectfill(x,sy+2,x+2,sy+4,0)
     rectfill(x,sy,x+2,sy+2,j<3 and 7 or c)
    end
   end
  end
 end
end

function shards(sy)
 for i=0,2 do
  local collected=band(dget(level+5),1<<i)>0
  gem(52+i*12,sy,collected and 10 or 5)
 end
end

function title()
 scenery(clock/2)
 trackline(98,1,clock)
 rectfill(5,5,122,58,0)
 line(6,3,43,3,12)
 line(84,60,121,60,14)
 for j=0,2 do
  line(3,9+j*5,3,11+j*5,12)
  line(124,47+j*5,124,49+j*5,14)
 end
 logo("pulse",5,12)
 logo("shift",32,14)
 local py=89-abs(sin(clock/104))*18
 pilot(64,py,clock/54,false)
 center("z / x   start",111,clock%52<38 and 7 or ink)
end

function picker()
 scenery(clock/3)
 panel(12,10,103,35,1)
 center("course "..level.." / 5",16,6)
 center(names[level],28,ink)
 if level>1 then print("<",16,28,7) end
 if level<5 then print(">",109,28,7) end
 panel(12,72,103,48,1)
 rectfill(22,55,105,65,0)
 center("<  choose course  >",58,7)
 if level>unlocked then
  center("locked",84,14)
  center("clear "..names[level-1],101,7)
 else
  center("best "..dget(level).."%",78,7)
  shards(91)
  if dget(level+10)>1 then
   center("z   checkpoint "..dget(level+10),101,11)
   center("x   start over",111,6)
  else
   center("z / x   play",105,11)
  end
 end
 for i=1,5 do
  circfill(37+i*9,39,2,i==level and ink or 5)
 end
end

function course()
 local d=pos*speed/26
 scenery(d)
 if flying then
  trackline(14,-1,d)
  trackline(114,1,d)
 else
  trackline(ground,grav,d)
 end
 local finish_x=25+24*speed-d
 if finish_x<132 then
  for j=1,14 do
   local x=finish_x+j%2*4
   rectfill(x,13+j*6,x+3,18+j*6,7)
   rectfill(x+4,13+j*6,x+7,18+j*6,ink)
  end
 end
 for deck in all(decks) do
  local x=flr(25+deck.x-d)
  if x<128 and x+2*speed>0 then platform(deck,x) end
 end
 for e in all(events) do
  local x=flr(25+e.x-d)
  if x>=-12 and x<=140 and not e.used then hazard(e,x) end
 end
 if state!="crash" then
  pilot(25,y,spin+0.125,flying)
  if armor or guard>0 then circ(25,y,8,11) end
 end
 if grav==1 and not flying then
  center(names[level],117,ink)
 end
 rectfill(0,0,127,10,0)
 print(level.."-"..section,2,3,7)
 rectfill(20,4,103,6,5)
 local pc=(section-1)*20+pos*20/624
 rectfill(20,4,20+pc*0.83,6,ink)
 for i=1,4 do line(20+i*17,3,20+i*17,7,0) end
 print(flr(pc).."%",109,3,7)
 local sy=grav==-1 and 115 or 12
 local hint=""
 if pos<98 then
  hint="tap z / x to jump"
  if level==1 and section==2 then hint="jump onto the ledges" end
  if level==1 and section==4 then hint="jump again for step two" end
  if level==1 and section==3 then hint="jump for gold shards" end
  if level==2 then hint="green pads launch you" end
  if level==3 then hint="jump + hold for rings" end
  if grav==-1 then hint="inverted! tap to jump" end
  if flying then hint="hold to rise, let go to dip" end
  if armor then hint="shield! one free hit" end
 elseif pos>552 and section<5 then
  local nextlane=sub(maps[level][section+1],1,1)
  hint=nextlane=="f" and "next: flight" or
   (nextlane=="u" and "next: ceiling" or "next: floor")
 end
 if hint!="" then
  local w=#hint*2+2
  rectfill(64-w,sy-1,64+w,sy+6,0)
  center(hint,sy,7)
 end
 if state=="crash" then
  panel(27,52,74,19,8)
  center("retry "..level.."-"..section,59,7)
 end
end

function finish()
 scenery(clock/3)
 panel(10,28,107,75,ink)
 center(level==5 and "all courses clear!" or "course clear!",36,10)
 center(names[level],48,7)
 shards(64)
 center("retries "..falls,75,6)
 center("z / x   courses",91,ink)
end

function _draw()
 if state=="title" then title()
 elseif state=="select" then picker()
 elseif state=="win" then finish()
 else course() end
 for p in all(dust) do
  rectfill(p.x,p.y,p.x+1,p.y+1,p.c)
 end
 if wipe>0 then
  local edge=wipe*14
  rectfill(0,0,edge,127,0)
  line(edge,0,edge,127,ink)
 end
end
__sfx__
000300001e02022020250250000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0004000014035120350e0350a03507035000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000500001f03524035280352b03500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00030000200251d025220251a02500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000d0000180451c0351f03524035280451f0352403528035180451c0351f03524035280451f0352403528035180451a035210352603529045210352603529035180451a035210352603529045210352603529035
000d00000c0400c0351f525000000c0400c0351f525000000c0400c0351f525000000c0400c0351f525000000c0400c03521525000000c0400c03521525000000c0400c03521525000000c0400c0352152500000
000d0000245351f5252452528525245351f5251c5251f525245351f5252452528525245351f5251c5251f5252453521525265252952526535215251a525215252453521525265252952526535215251a52521525
000d0000170451a0351f03526035290451f0352603529035170451a0351f03526035290451f0352603529035180451c0351f03524035280451f0352403528035180451c0351f03524035280451f0352403528035
000d00000b0400b0351f525000000b0400b0351f525000000b0400b0351f525000000b0400b0351f525000000c0400c0351f525000000c0400c0351f525000000c0400c0351f525000000c0400c0351f52500000
000d0000235351f5252652529525265351f5251a5251f525235351f5252652529525265351f5251a5251f525245351f5252452528525245351f5251c5251f525245351f5252452528525245351f5251c5251f525
000d0000180451c03521035280352d04521035280352d035180451c03521035280352d04521035280352d035180451a0351e03521035260451e0352103526035180451a0351e03521035260451e0352103526035
000d00000c0400c03521525000000c0400c03521525000000c0400c03521525000000c0400c03521525000000c0400c0351e525000000c0400c0351e525000000c0400c0351e525000000c0400c0351e52500000
000d00002453521525285252d52528535215251c525215252453521525285252d52528535215251c52521525245351e5252152526525215351e5251a5251e525245351e5252152526525215351e5251a5251e525
000d0000170451a0351f035260352b0451f035260352b035170451a0351f035260352b0451f035260352b03517045180351c0351f035240451c0351f0352403517045180351c0351f035240451c0351f03524035
000d00000b0400b0351f525000000b0400b0351f525000000b0400b0351f525000000b0400b0351f525000000b0400b0351c525000000b0400b0351c525000000b0400b0351c525000000b0400b0351c52500000
000d0000235351f525265252b525265351f5251a5251f525235351f525265252b525265351f5251a5251f525235351c5251f525245251f5351c525185251c525235351c5251f525245251f5351c525185251c525
000d000015045180351c0351f035240451c0351f0352403515045180351c0351f035240451c0351f035240350e045150351a0351e035240451a0351e035240350e045150351a0351e035240451a0351e03524035
000d000009040090351c5250000009040090351c5250000009040090351c5250000009040090351c5250000002040020351a5250000002040020351a5250000002040020351a5250000002040020351a52500000
000d0000215351c5251f525245251f5351c525185251c525215351c5251f525245251f5351c525185251c5251a5351a5251e525245251e5351a525155251a5251a5351a5251e525245251e5351a525155251a525
000d000013045170351a0351f035230451a0351f0352303513045170351a0351f035230451a0351f0352303513045160351c0351f035250451c0351f0352503513045160351c0351f035250451c0351f03525035
000d000007040070351a5250000007040070351a5250000007040070351a5250000007040070351a5250000007040070351c5250000007040070351c5250000007040070351c5250000007040070351c52500000
000d00001f5351a5251f525235251f5351a525175251a5251f5351a5251f525235251f5351a525175251a5251f5351c5251f525255251f5351c525165251c5251f5351c5251f525255251f5351c525165251c525
000d000011045150351a03521035260451a035210352603511045150351a03521035260451a035210352603511045140351a0351d035230451a0351d0352303511045140351a0351d035230451a0351d03523035
000d000005040050351a5250000005040050351a5250000005040050351a5250000005040050351a5250000005040050351a5250000005040050351a5250000005040050351a5250000005040050351a52500000
000d00001d5351a5252152526525215351a525155251a5251d5351a5252152526525215351a525155251a5251d5351a5251d525235251d5351a525145251a5251d5351a5251d525235251d5351a525145251a525
000d00001004513035180351f03524045180351f035240351004513035180351f03524045180351f03524035100451103515035180351d04515035180351d035100451103515035180351d04515035180351d035
000d00000404004035185250000004040040351852500000040400403518525000000404004035185250000004040040351552500000040400403515525000000404004035155250000004040040351552500000
000d00001c535185251f525245251f5351852513525185251c535185251f525245251f5351852513525185251c53515525185251d525185351552511525155251c53515525185251d52518535155251152515525
000d00000e0451103515035180351d04515035180351d0350e0451103515035180351d04515035180351d03513045170351a0351d035230451a0351d0352303513045170351a0351d035230451a0351d03523035
000d00000204002035155250000002040020351552500000020400203515525000000204002035155250000007040070351a5250000007040070351a5250000007040070351a5250000007040070351a52500000
000d00001a53515525185251d525185351552511525155251a53515525185251d525185351552511525155251f5351a5251d525235251d5351a525175251a5251f5351a5251d525235251d5351a525175251a525
000d00000c0451003513035180351c04513035180351c0350c0451003513035180351c04513035180351c0350c0451303516035180351c04516035180351c0350c0451303516035180351c04516035180351c035
000d00000004000035135250000000040000351352500000000400003513525000000004000035135250000000040000351652500000000400003516525000000004000035165250000000040000351652500000
000d00001853513525185251c525185351352510525135251853513525185251c525185351352510525135251853516525185251c525185351652513525165251853516525185251c52518535165251352516525
000d00001104515035180351d03521045180351d035210351104515035180351d03521045180351d0352103512045180351b03521035240451b035210352403512045180351b03521035240451b0352103524035
000d00000504005035185250000005040050351852500000050400503518525000000504005035185250000006040060351b5250000006040060351b5250000006040060351b5250000006040060351b52500000
000d00001d535185251d525215251d5351852515525185251d535185251d525215251d5351852515525185251e5351b5252152524525215351b525185251b5251e5351b5252152524525215351b525185251b525
000d000014045180351d03523035260451d035230352603514045180351d03523035260451d035230352603513045170351a0351f035230451a0351f0352303513045170351a0351f035230451a0351f03523035
000d000008040080351d5250000008040080351d5250000008040080351d5250000008040080351d5250000007040070351a5250000007040070351a5250000007040070351a5250000007040070351a52500000
000d0000205351d5252352526525235351d525185251d525205351d5252352526525235351d525185251d5251f5351a5251f525235251f5351a525175251a5251f5351a5251f525235251f5351a525175251a525
000d000013045180351c0351f035240451c0351f0352403513045180351c0351f035240451c0351f0352403513045180351d03521035240451d035210352403513045180351d03521035240451d0352103524035
000d000007040070351c5250000007040070351c5250000007040070351c5250000007040070351c5250000007040070351d5250000007040070351d5250000007040070351d5250000007040070351d52500000
000d00001f5351c5251f525245251f5351c525185251c5251f5351c5251f525245251f5351c525185251c5251f5351d5252152524525215351d525185251d5251f5351d5252152524525215351d525185251d525
000d000013045170351d0351f035260451d0351f0352603513045170351d0351f035260451d0351f0352603513045180351c0351f035240451c0351f0352403513045180351c0351f035240451c0351f03524035
000d000007040070351d5250000007040070351d5250000007040070351d5250000007040070351d5250000007040070351c5250000007040070351c5250000007040070351c5250000007040070351c52500000
000d00001f5351d5251f525265251f5351d525175251d5251f5351d5251f525265251f5351d525175251d5251f5351c5251f525245251f5351c525185251c5251f5351c5251f525245251f5351c525185251c525
000d000013045180351d03521035240451d035210352403513045180351d03521035240451d035210352403513045170351d0351f035260451d0351f0352603513045170351d0351f035260451d0351f03526035
000d000007040070351d5250000007040070351d5250000007040070351d5250000007040070351d5250000007040070351d5250000007040070351d5250000007040070351d5250000007040070351d52500000
000d00001f5351d5252152524525215351d525185251d5251f5351d5252152524525215351d525185251d5251f5351d5251f525265251f5351d525175251d5251f5351d5251f525265251f5351d525175251d525
000d00000c04513035180351c0351f045180351c0351f0350c04513035180351c0351f045180351c0351f0350c04513035180351c03524045180351c035240350c04513035180351c03524045180351c03524035
000d00000004000035185250000000040000351852500000000400003518525000000004000035185250000000040000351852500000000400003518525000000004000035185250000000040000351852500000
000d000018535185251c5251f5251c53518525135251852518535185251c5251f5251c53518525135251852518535185251c525245251c53518525135251852518535185251c525245251c535185251352518525
000d00000803300000000000000014025000000000000000080330000000000000001402500000000000000008033000000000000000140250000000000000000803300000000000000014025000000000000000
000d00000803300000000002601514025000000000026015080330000000000260151402500000000002601508033000000000026015140250000000000260150803300000000002601514025000000000026015
__music__
01 04053444
00 07083444
00 0a0b3444
00 0d0e3444
00 10113444
00 13143444
00 16173444
00 191a3444
00 1c1d3444
00 1f203444
00 22233444
00 25263444
00 28293444
00 2b2c3444
00 2e2f3444
00 31323444
00 06053544
00 09083544
00 0c0b3544
00 0f0e3544
00 12113544
00 15143544
00 18173544
00 1b1a3544
00 1e1d3544
00 21203544
00 24233544
00 27263544
00 2a293544
00 2d2c3544
00 302f3544
02 33323544
