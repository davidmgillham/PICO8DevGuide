pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- gap garden
-- carry a seed across the gap
function _init()
 x=12
 y=88
 vy=0
 bridge=false
 grounded=true
 won=false
 build="build 1"
end

function floor_at(px)
 return px<46 or px>=80 or bridge
end

function _update()
 if won then
  if btnp(4) then _init() end
  return
 end
 if btn(0) then x=max(3,x-1.5) end
 if btn(1) then x=min(123,x+1.5) end
 if btnp(5) and x>=36 and x<=82 then
  bridge=true
 end
 if grounded and btnp(4) then vy=-4 end
 vy=min(vy+0.35,4)
 local ny=y+vy
 grounded=false
 if y<=88 and ny>=88 and floor_at(x) then
  ny=88
  vy=0
  grounded=true
 end
 y=ny
 if y>126 then _init() end
 if x>=110 and grounded then won=true end
end

function _draw()
 cls(1)
 for i=1,13 do
  pset((i*29)%128,17+(i*13)%45,6)
 end
 rectfill(0,92,45,127,5)
 rectfill(80,92,127,127,5)
 rectfill(0,92,45,94,3)
 rectfill(80,92,127,94,3)
 if bridge then
  rectfill(46,92,79,94,4)
  for i=46,78,5 do line(i,92,i+2,92,9) end
 end
 for i=0,3 do
  rectfill(114+i*2,88-i*2,115+i*2,94-i*2,11)
 end
 rectfill(x-3,y-3,x+3,y+3,12)
 pset(x+2,y-1,7)
 pset(x-2,y-3,10)
 print(build,3,3,6)
 if won then
  print("seed delivered!",32,50,11)
  print("jump to replay",34,59,7)
 else
  print("plant a bridge",37,68,7)
 end
end
