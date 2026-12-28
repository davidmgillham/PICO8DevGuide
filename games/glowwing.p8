pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- glowwing
-- a little moth in the sunshine

function _init()
 best=0
 tick=0
 reset()
 -- petzold: minuet in g, bwv anh.114
 -- after waldersee (1894), both sections repeated
 music(0,400,3)
end

function reset()
 state="ready"
 y=64
 vy=0
 distance=0
 score=0
 gates={{x=144,mid=64,half=22}}
end

function flap()
 vy=-2.65
 sfx(0,2)
end

function crash()
 state="over"
 wait=12
 best=max(best,score)
 sfx(2,2)
end

function _update()
 tick+=1
 local tap=btnp(4) or btnp(5)
 if state=="over" then
  wait=max(0,wait-1)
  if tap and wait==0 then reset() end
  return
 end
 if state=="ready" then
  y=64+3*sin(tick/48)
  if not tap then return end
  state="fly"
 end
 if tap then flap() end
 vy=min(3,vy+0.22)
 y+=vy
 if y<4 or y>123 then
  crash()
  return
 end

 local speed=1.35+min(score,12)*0.05
 distance+=speed
 for g in all(gates) do
  g.x-=speed
  local left=flr(g.x)
  if left<=33 and left+15>=25 and
   (y-3<g.mid-g.half or y+3>=g.mid+g.half) then
   crash()
   return
  end
  if left+15<25 and not g.passed then
   g.passed=true
   score+=1
   sfx(1,3)
  end
  if left< -16 then del(gates,g) end
 end
 local last=gates[#gates]
 if last.x<66 then
  local next_y=mid(33,last.mid+flr(rnd(49))-24,95)
  add(gates,{x=last.x+72,mid=next_y,
   half=22-min(6,flr(score/2))})
 end
end

function tree(x,base,h)
 local top=base-h
 rectfill(x-1,top+6,x+1,base,4)
 line(x-1,base,x-4,base,4)
 line(x+1,base,x+3,base,4)
 line(x,base-4,x-6,top+6,4)
 line(x,base-6,x+5,top+5,4)
 for i=-1,1 do
  local cx=x+i*5
  local cy=top+abs(i)*3
  circfill(cx,cy+3,5,3)
  circfill(cx-1,cy,4,11)
  line(cx-3,cy-2,cx,cy-2,10)
  pset(cx-2,cy-3,10)
 end
end

function sky()
 cls(12)
 rectfill(0,78,127,127,6)
 circfill(103,22,13,7)
 circfill(103,22,11,10)
 for i=0,3 do
  local x=(i*51-distance/6)%204-32
  local sy=16+i*19
  rectfill(x,sy,x+26,sy+3,7)
  circfill(x+7,sy,5,7)
  circfill(x+15,sy-2,7,7)
  circfill(x+22,sy,4,7)
 end
 for x=0,127 do
  local u=x+distance/4
  line(x,97+9*sin(u/88)+5*sin(u/39),x,127,13)
  line(x,108+6*sin(u/47),x,127,11)
 end
 for i=0,5 do
  local x=(i*29-distance/2)%174-12
  tree(x,123,17+i%3*4)
 end
 for x=0,127 do
  line(x,121+3*sin((x+distance/2)/47),x,127,3)
 end
end

function trunk(x,tip,dir)
 local edge=dir==1 and 0 or 127
 rectfill(x,edge,x+15,tip,2)
 rectfill(x+1,edge,x+13,tip,4)
 line(x+2,edge,x+2,tip,9)
 line(x+12,edge,x+12,tip,2)
 for k=7,abs(edge-tip),12 do
  local sy=tip-dir*k
  local groove=x+5+flr(k/12)%3
  line(groove,sy,groove,sy+dir*5,2)
  line(groove+1,sy+dir*5,groove+1,sy+dir*7,2)
  line(x+10,sy,x+10,sy-dir*4,9)
  if k%36==19 then
   ovalfill(x+5,sy-4,x+10,sy+4,2)
   ovalfill(x+6,sy-3,x+9,sy+3,9)
   ovalfill(x+7,sy-2,x+8,sy+2,2)
  end
 end
 -- rings on the cut face, inside the hit box
 ovalfill(x,tip-dir*6,x+15,tip,2)
 ovalfill(x+1,tip-dir*5,x+14,tip-dir,15)
 oval(x+3,tip-dir*4,x+12,tip-dir*2,9)
 line(x+7,tip-dir*3,x+8,tip-dir*3,4)
end

function moth()
 local py=flr(y)
 local wing=tick%10<5 and -1 or 1
 circfill(28,py,5,1)
 circfill(27,py+wing*3,4,1)
 for i=1,7 do
  pset(24-i*2,py+sin((tick+i*3)/24)*2,i<4 and 10 or 9)
 end
 circfill(27,py+wing*3,3,12)
 circfill(27,py+wing*3,2,7)
 circfill(28,py,3,9)
 circfill(30,py,3,10)
 pset(31,py-1,0)
 line(31,py-3,33,py-5,7)
 pset(34,py-5,14)
end

function label(text,sy,color)
 local x=64-#text*2
 print(text,x,sy+1,0)
 print(text,x,sy,color)
end

function _draw()
 sky()
 for g in all(gates) do
  local x=flr(g.x)
  trunk(x,g.mid-g.half-1,1)
  trunk(x,g.mid+g.half,-1)
 end
 moth()
 if state=="ready" then
  label("glowwing",24,1)
  label("z or x to flutter",88,7)
 elseif state=="over" then
  rectfill(21,40,106,85,1)
  rect(21,40,106,85,13)
  label("lights out!",46,14)
  label("score "..score.."  best "..best,59,10)
  label("z or x to retry",73,7)
 else
  label(tostr(score),6,7)
 end
end
__sfx__
000400001c0502005024050280402b0302e0200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000600001c0500000024050000002b050000003005000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0005000024340213401e3401b3401833015330123200f310000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000f000026530265251f53521535235352453526530265251f5301f5251f5301f52528530285252453526535285352a5352b5302b5251f5301f5251f5301f5252453024525265352453523535215352353023525
000f00001302013025130201302500000000001302013020130201302500000000001502015020150201502500000000001702017020170201702500000000001502015025120201202500000000001302013020
000f00002453523535215351f5351e5301e5251e53521535235351f535215302152021520215251a5301a52526530265251f53521535235352453526530265251f5301f5251f5301f52528530285252453526535
000f0000130201302500000000000e0200e0200e0200e0251302013025120201202510020100250e0200e02513020130251302013025000000000013020130201302013025000000000015020150201502015025
000f0000285352a5352b5302b5251f5301f5251f5301f52524530245252653524535235352153523530235252453523535215351f535215351f5351e5351c5351f5351e5351f5301f5201f5201f5250000000000
000f0000000000000017020170201702017025000000000015020150251202012025000000000013020130250b0200b02500000000000c0200c0250e0200e0250e0200e025130201302013020130250000000000
000f000023530235251f53521535235351f53521530215251a5351c5351e5351a5351f5301f5251c5351e5351f5351a53519535175351953515530155201552521535235352553526535285352a5352b5352a535
000f00001302013020130201302013020130251202012020120201202012020120251002010020100201002010020100251502015020150201502513020130251202012020120201202012020120251302013025
000f0000285352a535215352553526535215351e535215302152021525265302652026520265202652026525265351f5351e5351f5352153523535245352353521535235351f5301f5252453523535215351f535
000f0000150201502015020150250e0200e0200e0200e0200e0200e0250e0200e0250c0200c0250b0200b0250b0200b0200b0200b0200b0200b02513020130201302013020130201302515020150201502015020
000f00001e5351c5351a5351c5351e5351f53521535235352453523535215351f53523535215351f5351e5351f535215351e5351c5351a5351c5351e5351f53521535235351f5301f5201f5201f5201f5201f525
000f000015020150251702017020170201702017020170251802018020180201802513020130251802018020180201802515020150250e0200e0200e0200e0200e0200e025130201302013020130201302013025
__music__
01 03044243
00 05064243
00 07084243
00 03044243
00 05064243
00 07084243
00 090a4243
00 0b0c4243
00 0d0e4243
00 090a4243
00 0b0c4243
02 0d0e4243
