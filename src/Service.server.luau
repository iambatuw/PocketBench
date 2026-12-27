local rs=game:GetService("ReplicatedStorage")
local players=game:GetService("Players")
local O=require(rs.Orders)
local store=not game:GetService("RunService"):IsStudio() and game:GetService("DataStoreService"):GetDataStore("PocketBench1")
local sessions={}
local remote=Instance.new("RemoteEvent")
remote.Name="Bench"
local function save(p)
 local a=sessions[p]
 if not store or not a or not a.state then return end
 while a.busy do task.wait() end
 if not a.dirty then return end
 a.busy=true
 a.dirty=false
 local s=a.state
 local list={}
 for i,v in s.owned do if v then table.insert(list,i) end end
 local data={xp=s.xp,cash=s.cash,count=s.count,items=list}
 local ok,err=pcall(function()
  store:UpdateAsync("user_"..p.UserId,function(old)
   if old and old.count>data.count then return nil end
   return data
  end)
 end)
 if not ok then warn(err) a.dirty=true end
 a.busy=false
end
remote.OnServerEvent:Connect(function(p,cmd,i,revision)
 local a=sessions[p]
 if cmd=="sync" and not a then
  a={last=0}
  sessions[p]=a
  local s=O.fresh()
  if store then
   local ok,data=pcall(function() return store:GetAsync("user_"..p.UserId) end)
   if not ok then p:Kick("Could not load your workshop. Please reconnect.") return end
   if data then
    s.cash,s.count,s.xp=data.cash,data.count,data.xp
    for _,id in data.items do s.owned[id]=true end
   end
  end
  s.rev=0
  a.state=s
 end
 if not a or not a.state then return end
 local s=a.state
 if cmd=="sync" then remote:FireClient(p,s) return end
 if revision~=s.rev or (cmd~="hit" and cmd~="next" and cmd~="buy") then return end
 if os.clock()-a.last<0.045 then remote:FireClient(p,s) return end
 if not O.act(s,cmd,i) then remote:FireClient(p,s) return end
 a.last=os.clock()
 s.rev+=1
 remote:FireClient(p,s)
 if s.stage=="Home" then a.dirty=true task.spawn(save,p) end
 if s.stage=="Returning" or s.stage=="Arriving" then
  task.delay(2.4,function()
   if sessions[p]==a and O.act(s,"arrive") then s.rev+=1 remote:FireClient(p,s) end
  end)
 end
end)
remote.Parent=rs
players.PlayerRemoving:Connect(function(p) save(p) sessions[p]=nil end)
game:BindToClose(function()
 local pending=0
 for p in sessions do pending+=1 task.spawn(function() save(p) pending-=1 end) end
 while pending>0 do task.wait() end
end)

