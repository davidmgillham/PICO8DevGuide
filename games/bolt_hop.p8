pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- bolt hop
function _init()
 y=96
 vy=0
 spark=128
 score=0
 crashed=false
end

function _update()
 if crashed then
  if btnp(4) then _init() end
  return
 end

 -- jump from the floor
 if btnp(4) and y==96 then
  vy=-4.5
 end
 vy=vy+0.5
 y=min(96,y+vy)
 if y==96 then vy=0 end

 -- slide the spark past the robot
 spark=spark-2
 if spark+7<20 then
  score=score+1
  spark=128
 end

 -- did the two boxes touch?
 if spark<=27 and spark+7>=20 and y>88 then
  crashed=true
 end
end

function _draw()
 cls(1)
 rectfill(0,104,127,127,5)
 line(0,104,127,104,6)

 -- robot
 rectfill(20,y,27,y+7,12)
 rectfill(24,y+2,26,y+3,7)
 pset(25,y+2,0)

 -- electric spark
 rectfill(spark,96,spark+7,103,8)
 line(spark+5,96,spark+2,100,10)
 line(spark+2,100,spark+5,100,10)
 line(spark+5,100,spark+2,103,10)

 print("cleared "..score,4,4,7)
 if crashed then
  print("zzap! z to retry",32,50,10)
 end
end
