pico-8 cartridge // http://www.lexaloffle.com
version 42
__lua__
-- comet patrol

function wave()
 enemies={}
 shots={}
 bolts={}
 for row=0,2 do
  for col=0,6 do
   local x=16+col*16
   local y=20+row*11
   add(enemies,{x=x,y=y,home=x,row=row,
    color=({14,9,11})[row+1]})
  end
 end
 diver=nil
 delay=45
end

function _init()
 ship=64
 score=0
 lives=3
 stage=1
 tick=0
 reload=0
 shield=0
 mode="ready"
 wave()
end

function move_enemies()
 local sway=sin(tick/150)*10
 for e in all(enemies) do
  if e==diver then
   e.x=mid(4,e.x+mid(-1,ship-e.x,1),123)
   e.y+=min(3,1.4+stage/5)
   if e.y>132 then
    diver=nil
    delay=20
   end
  else
   e.x=e.home+sway
   e.y=20+e.row*11+sin(tick/90+e.home/128)*3
  end
 end
 delay-=1
 if not diver and delay<=0 then
  diver=rnd(enemies)
  delay=max(15,45-stage*3)
 end
 if tick%max(12,38-stage*3)==0 then
  local e=rnd(enemies)
  add(bolts,{x=e.x,y=e.y+4})
 end
end

function hit()
 if shield>0 then return end
 lives-=1
 if lives==0 then
  mode="over"
 else
  shield=75
  ship=64
  bolts={}
 end
end

function _update()
 if mode!="play" then
  if btnp(4) or btnp(5) then
   if mode=="over" then _init() end
   mode="play"
  end
  return
 end
 tick+=1
 shield=max(0,shield-1)
 if btn(0) then ship-=3 end
 if btn(1) then ship+=3 end
 ship=mid(5,ship,122)
 reload=max(0,reload-1)
 if (btn(4) or btn(5)) and reload==0 then
  add(shots,{x=ship,y=109})
  reload=6
 end

 move_enemies()
 for s in all(shots) do
  s.y-=5
  if s.y<10 then del(shots,s) end
  for e in all(enemies) do
   if abs(s.x-e.x)<=5 and abs(s.y-e.y)<=5 then
    score+=10
    if e==diver then
     score+=20
     diver=nil
    end
    del(enemies,e)
    del(shots,s)
    break
   end
  end
 end
 if #enemies==0 then
  stage+=1
  score+=100
  wave()
  shield=45
  return
 end
 if diver and abs(diver.x-ship)<8 and abs(diver.y-116)<7 then
  hit()
 end
 for b in all(bolts) do
  b.y+=2
  if b.y>127 then del(bolts,b) end
  if abs(b.x-ship)<5 and abs(b.y-116)<5 then
   del(bolts,b)
   hit()
  end
 end
end

function _draw()
 cls(0)
 for i=1,48 do
  pset((i*37)%128,11+(i*23+flr(tick/3))%117,5)
 end
 print("wave "..stage,2,2,12)
 print(score,54,2,7)
 print("x"..lives,114,2,11)
 line(0,9,127,9,1)
 for e in all(enemies) do
  local x,y=flr(e.x),flr(e.y)
  local c=e.color
  line(x-4,y-2,x,y+3,c)
  line(x+4,y-2,x,y+3,c)
  rectfill(x-2,y-2,x+2,y+1,c)
  line(x-4,y-2,x-4,y+2,c)
  line(x+4,y-2,x+4,y+2,c)
  pset(x,y,7)
  if e==diver then line(x,y-4,x,y-3,8) end
 end
 for s in all(shots) do
  line(s.x,s.y,s.x,s.y+3,10)
 end
 for b in all(bolts) do
  circfill(b.x,b.y,1,8)
  pset(b.x,b.y,7)
 end
 if shield%6<3 then
  line(ship,111,ship-5,119,12)
  line(ship,111,ship+5,119,12)
  rectfill(ship-2,115,ship+2,118,7)
  line(ship,112,ship,117,6)
  line(ship,119,ship,121,9)
 end
 if mode!="play" then
  rectfill(15,55,112,91,1)
  rect(15,55,112,91,12)
  if mode=="ready" then
   print("comet patrol",40,61,10)
   print("left/right to move",28,72,7)
   print("hold z or x to fire",26,81,11)
  else
   print("game over",46,64,8)
   print("z or x to retry",34,78,7)
  end
 end
end
