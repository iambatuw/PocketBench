-- Run in Studio's Edit command bar.
local O=require(game.ReplicatedStorage.Orders:Clone())
local jobs=0
for mode=1,3 do
 local s=O.fresh()
 assert(not O.act(s,"buy",2))
 if mode>1 then
  s.cash=3000
  assert(not O.act(s,"buy",3))
  assert(not O.act(s,"buy",2))
  s.xp=200
  for i=1,#O.items do
   if mode==3 or i~=5 then
    assert(O.act(s,"buy",i))
    assert(not O.act(s,"buy",i))
   end
  end
 end
 for i,j in O.jobs do
  local money,xp=s.cash,s.xp
  assert(O.act(s,"next") and s.stage=="Arriving")
  assert(not O.act(s,"next") and not O.act(s,"hit",1))
  assert(O.act(s,"arrive") and O.act(s,"next"))
  assert(not O.act(s,"buy",5))
  for t,step in O.steps(s) do
   assert(s.stage=="Repair" and s.step==t)
   assert(not O.act(s,"hit",step[2]+1))
   if t==1 then
    for k=1,13 do assert(O.act(s,"hit",k)) end
    assert(not O.act(s,"hit",2) and s.step==1)
   end
   for k=1,step[2] do
    if s.step~=t or s.stage~="Repair" then break end
    if not table.find(s.done,k) then assert(O.act(s,"hit",k)) end
   end
  end
  if mode~=3 then assert(s.stage=="Ready" and O.act(s,"next")) end
  assert(s.stage=="Returning" and O.act(s,"arrive"))
  assert(O.act(s,"next") and s.stage=="Home")
  assert(s.xp==xp+(mode==1 and 50 or 60))
  assert(s.cash==money+j[5]+(mode==1 and 0 or 55))
  jobs+=1
 end
end
return jobs.." orders passed"
