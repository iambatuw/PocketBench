local O = {}
O.jobs = {
 {"Mina","Cracked screen","Display","Aster 5",95,"I dropped it on the stairs. Can you fix the glass?"},
 {"Leo","Battery drain","Battery","Finch Mini",110,"It dies before lunch, even on a full charge."},
 {"June","Loose charging port","USB port","Aster 5",135,"It only charges if I hold the cable sideways.",true},
 {"Kai","Broken notch camera","Front camera","Luma Air",125,"My selfies have a purple streak."},
 {"Bea","Bent housing","Housing","Finch Mini",155,"The back popped open after a fall."},
 {"Otis","Silent speaker","Speaker","Luma Air",145,"I keep missing calls. The ringer is silent."},
 {"Nia","Stuck power key","Power flex","Aster 5",160,"The power button stopped clicking.",true},
}
O.items = {
 {"Heat gun",150,"Warm each strip 40% faster"},
 {"Storefront",350,"Level 3  /  Earn $30 more per job"},
 {"Display shelves",165,"Sell cases for $15 per pickup"},
 {"Task lights",190,"Earn 10 extra XP per repair"},
 {"Assistant",300,"Handles screws and sends texts"},
 {"Buddy egg",120,"Hatch a bench cat  /  +$10 per job"},
 {"Precision driver",110,"Remove screws in pairs"},
}
function O.fresh()
 return {cash=0,xp=0,count=0,owned=table.create(#O.items,false),stage="Home",done={},step=1}
end
function O.level(s) return 1+math.floor(s.xp/100) end
function O.job(s) return O.jobs[s.count%#O.jobs+1] end
function O.pay(s)
 local b=s.owned
 return O.job(s)[5]+(b[2] and 30 or 0)+(b[3] and 15 or 0)+(b[6] and 10 or 0)
end
function O.steps(s)
 local j=O.job(s)
 local steps={{"Heat",14},{"Lift",1}}
 if not s.owned[5] then table.insert(steps,{"Unscrew",4}) end
 table.insert(steps,{"Disconnect",1})
 if j[3]=="Housing" then table.insert(steps,{"Transfer",3}) end
 if j[7] then table.insert(steps,{"Desolder",3}) end
 table.insert(steps,{"Replace",1})
 if j[7] then table.insert(steps,{"Solder",3}) end
 table.insert(steps,{"Reconnect",1})
 if not s.owned[5] then table.insert(steps,{"Tighten",4}) end
 table.insert(steps,{"Seal",4})
 table.insert(steps,{"Test",1})
 return steps
end
function O.buyable(s,i)
 return O.items[i] and not s.owned[i] and s.cash>=O.items[i][2] and (i~=2 or O.level(s)>=3) and (i<3 or i>5 or s.owned[2])
end
local nextStage={Home="Arriving",Dropoff="Repair",Ready="Returning"}
function O.act(s,cmd,i)
 if cmd=="buy" and s.stage=="Home" and type(i)=="number" and O.buyable(s,i) then
  s.cash-=O.items[i][2]
  s.owned[i]=true
 elseif cmd=="next" and nextStage[s.stage] then s.stage=nextStage[s.stage]
 elseif cmd=="arrive" and (s.stage=="Arriving" or s.stage=="Returning") then
  s.stage=if s.stage=="Arriving" then "Dropoff" else "Collect"
 elseif cmd=="next" and s.stage=="Collect" then
  s.cash+=O.pay(s)
  s.xp+=s.owned[4] and 60 or 50
  s.count+=1
  s.stage="Home"
 elseif cmd=="hit" and s.stage=="Repair" and type(i)=="number" then
  local steps=O.steps(s)
  local name,n=unpack(steps[s.step])
  if not (i>=1 and i<=n and i%1==0) or table.find(s.done,i) then return false end
  table.insert(s.done,i)
  if (name=="Unscrew" or name=="Tighten") and s.owned[7] then table.insert(s.done,(i-1+2)%4+1) end
  if #s.done>=n then
   s.done={}
   s.step+=1
   if s.step>#steps then
    s.step=1
    s.stage=s.owned[5] and "Returning" or "Ready"
   end
  end
 else return false end
 return true
end
return O

