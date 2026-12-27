local rs=game:GetService("ReplicatedStorage")
local pl=game.Players.LocalPlayer
local remote=rs:WaitForChild("Bench")
local O=require(rs:WaitForChild("Orders"))
local W=require(rs:WaitForChild("Workshop"))
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local tween=game:GetService("TweenService")
local P=UDim2.fromOffset
local ink,paper,yellow,teal,mint,red,grey="102525","fcf5e5","ffac55","126056","88e3ba","ff773e","445c5a"
pcall(function() game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
local gui=Instance.new("ScreenGui")
gui.Name="PocketBench"
gui.ResetOnSpawn=false
gui.Parent=pl:WaitForChild("PlayerGui")
local function tint(c) return Color3.fromHex(c) end
local function move(o,d,props,style)
 local t=tween:Create(o,TweenInfo.new(d,style or Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props)
 t:Play()
 return t
end
local function box(p,x,y,w,h,c,r,kind)
 local a=Instance.new(kind or "Frame")
 a.Position=P(x,y) a.Size=P(w,h)
 a.BorderSizePixel=0
 if c then a.BackgroundColor3=tint(c) else a.BackgroundTransparency=1 end
 if r then Instance.new("UICorner",a).CornerRadius=UDim.new(0,r) end
 a.Parent=p
 return a
end
local function txt(p,x,y,w,h,str,size,c,left)
 local t=box(p,x,y,w,h,nil,nil,"TextLabel")
 t.Font=Enum.Font.GothamBold
 t.TextColor3=tint(c or ink)
 t.TextSize=if gui.AbsoluteSize.Y<460 then math.min(size+3,math.max(size,22)) else size
 t.Text=str t.TextWrapped=true
 if left then t.TextXAlignment=Enum.TextXAlignment.Left end
 return t
end
local function button(p,x,y,w,h,str,cb,c)
 box(p,x,y+4,w,h,ink,12)
 local a=box(p,x,y,w,h,c or yellow,12,"TextButton")
 a.Name=str a.Text=str a.Font=Enum.Font.GothamBlack a.TextSize=if gui.AbsoluteSize.Y<460 then 20 else 18
 a.TextColor3=tint(ink)
 a.Activated:Connect(cb)
 a.MouseEnter:Connect(function() move(a,.13,{Position=P(x,y-3)}) end)
 a.MouseLeave:Connect(function() move(a,.13,{Position=P(x,y)}) end)
 return a
end
local shade=Instance.new("ScreenGui")
shade.Name="Shade"
shade.ScreenInsets=Enum.ScreenInsets.None
shade.ResetOnSpawn=false
shade.DisplayOrder=-1
shade.Parent=gui.Parent
local bg=box(shade,0,0,0,0,ink)
bg.Size=UDim2.fromScale(1,1)
local canvas=box(gui,0,0,960,540)
canvas.AnchorPoint=Vector2.new(.5,.5)
canvas.Position=UDim2.fromScale(.5,.5)
local scale=Instance.new("UIScale",canvas)
local page=box(canvas,0,0,960,540)
local function resize()
 local size=gui.AbsoluteSize
 scale.Scale=math.min(size.X/960,size.Y/540)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local s,guest,menu,reward,waiting
local draw
local function send(cmd,i)
 if waiting then return end
 waiting=true
 remote:FireServer(cmd,i,s.rev)
end
local function nextAction() send("next") end
local function open(m) menu=m draw() end
local function pop(a)
 local pos=a.Position
 a.Position=pos+P(0,22)
 move(a,.32,{Position=pos})
end
local function hud()
 local bar=box(page,18,12,228,58,ink,14)
 txt(bar,14,5,100,31,"$"..s.cash,24,yellow,true)
 txt(bar,114,5,110,31,"LV "..O.level(s).."   "..(s.xp%100).." XP",14,paper)
 box(bar,15,40,198,6,grey,3)
 box(bar,15,40,1+197*(s.xp%100)/100,6,mint,3)
 if s.stage=="Home" then button(page,778,13,162,48,"Upgrades",function() open("store") end,paper) end
end
local function store()
 local f=box(page,155,4,650,529,paper,19)
 pop(f)
 txt(f,26,10,365,48,"Workshop upgrades",28,ink,true)
 txt(f,402,10,130,48,"$"..s.cash,23,teal)
 button(f,553,10,78,39,"Back",function() open() end,mint)
 for i,v in O.items do
  local y=61+(i-1)*65
  box(f,24,y,602,2,"e3d5b8")
  txt(f,26,y+4,417,30,v[1],20,ink,true)
  txt(f,26,y+31,435,26,v[3],15,grey,true)
  local can=O.buyable(s,i)
  local text=if s.owned[i] then "Owned" elseif i>=3 and i<=5 and not s.owned[2] then "Shop only" elseif i==2 and O.level(s)<3 then "Lv 3 • $350" else "$"..v[2]
  button(f,465,y+9,158,42,text,function() if can then send("buy",i) end end,can and yellow or "dddccb")
 end
end
local function hatch()
 local f=box(page,260,48,440,443,paper,24)
 pop(f)
 local title=txt(f,10,23,420,64,"Someone’s inside…",27,ink)
 local egg=box(f,150,130,140,172,yellow,70)
 for i=1,3 do box(egg,19+i*21,42+i%2*40,30,30,red,15) end
 task.spawn(function()
  for i=1,6 do
   move(egg,.1,{Rotation=i%2==0 and 16 or -16})
   task.wait(.11)
  end
  if not egg.Parent then return end
  egg:Destroy()
  local cat=box(f,136,158,168,134,yellow,55)
  for _,x in {16,99} do box(cat,x,-8,53,53,yellow,8).Rotation=45 end
  for _,x in {43,108} do box(cat,x,50,16,24,ink,8) end
  box(cat,75,79,18,11,red,6)
  move(cat,.46,{Position=P(136,119)},Enum.EasingStyle.Back)
  title.Text="Meet Mochi!"
  txt(f,15,274,410,44,"Your new helper earns $10 per pickup.",17,teal)
  button(f,45,344,350,58,"Back to the bench",function() open() end)
 end)
end
local function laptop()
 local post=s.stage=="Home"
 local f=box(page,189,79,582,382,ink,17)
 if gui.AbsoluteSize.Y<460 then f.Position=P(131,41) Instance.new("UIScale",f).Scale=1.2 end
 pop(f)
 local paperSheet=box(f,12,12,558,340,paper,14)
 box(f,32,72,518,1,"d4cdbd")
 txt(f,32,23,400,38,post and "LOCAL LISTINGS   /   NEW" or "INBOX   /   "..O.job(s)[1]:upper(),16,teal,true)
 button(f,472,24,75,36,"Back",function() open() end,mint)
 txt(f,32,87,510,52,post and "Phone repairs from $95" or "Your phone is ready!",30,ink,true)
 local str=if post then "Screens, batteries, charging ports and more.\nDrop off your phone at my "..(s.owned[2] and "shop." or "home workshop.") else "Hi "..O.job(s)[1]..", your "..O.job(s)[4].." passed the final test.\nYou can pick it up today. Total due: $"..O.pay(s).."."
 txt(f,32,142,510,87,str,19,grey,true)
 txt(f,32,224,510,24,post and "MILL STREET    /    LOCAL PICKUP" or "DELIVERY    /    DIRECT MESSAGE",14,teal,true)
 button(f,31,267,520,57,post and "Post listing" or "Send message",function() menu=nil nextAction() end)
 box(f,245,362,92,6,grey,3)
end
local hints={
 Heat="Hold and sweep over every orange strip. Missed spots stay stuck.",
 Lift="Lift the glass with the suction cup.",
 Unscrew="Remove the four shield screws.",
 Disconnect="Unplug the battery before touching the board.",
 Desolder="Hold the iron on each old joint.",
 Solder="Hold the iron on all three new pads.",
 Transfer="Move the camera, board and battery to the new shell.",
 Replace="Tap the marked part to swap it for a new one.",
 Reconnect="Snap the battery flex back in.",
 Tighten="Secure the shield screws.",
 Seal="Press down all four edges.",
 Test="Power on and run diagnostics.",
}
local heat,press,targets,progress,tool,caption
local function repair()
 local job=O.job(s)
 local steps=O.steps(s)
 local name,n=unpack(steps[s.step])
 local f=box(page,96,7,768,526,"132f32",26)
 for i=0,18 do box(f,18+i*21,23,1,480,"204144") end
 for i=0,22 do box(f,18,23+i*21,382,1,"204144") end
 local ticket=box(f,426,25,318,476,paper,8)
 for j=1,16 do box(ticket,6+(j-1)*19,469,12,12,"132f32",6) end
 box(ticket,21,345,276,1,"c6cabd")
 txt(ticket,21,16,282,32,"#"..string.format("%03d",s.count+1).."    /    "..job[4]:upper(),16,teal,true)
 txt(ticket,21,50,278,64,job[2],25,ink,true)
 for i=1,#steps do box(ticket,21+(i-1)*276/#steps,121,276/#steps-3,6,i<=s.step and teal or "d7d6c1",3) end
 txt(ticket,21,148,280,32,"STEP "..s.step.." OF "..#steps,15,grey,true)
 txt(ticket,20,179,285,55,name=="Heat" and "Soften glue" or name,32,ink,true)
 txt(ticket,21,240,275,91,hints[name],19,grey,true)
 caption=txt(ticket,20,351,278,52,"",22,teal,true)
 txt(ticket,21,413,280,41,job[1].."   /   $"..O.pay(s),18,ink,true)
 local phone=box(f,81,24,244,478,"090f1e",36)
 local glass=name=="Heat" or name=="Lift" or name=="Seal" or name=="Test"
 phone.BackgroundTransparency=1
 local view=W.device(phone,glass)
 if glass then
  if s.step<=2 and job[3]~="Display" then
   local faults={Battery="2% remaining",["USB port"]="Charger offline",["Front camera"]="Camera error",Housing="Case damage",Speaker="No audio",["Power flex"]="Key jammed"}
   local warning=box(phone,42,177,160,65,ink,12)
   txt(warning,4,0,152,65,faults[job[3]],16,paper)
  end
  if s.count%#O.jobs==0 and s.step<=2 then
   for i=1,10 do
    local angle=i*2.4
    local d=35+i*5
    local x,y=122+math.cos(angle)*d,254+math.sin(angle)*d
    box(phone,(122+x-d)/2,(254+y)/2,d,1,paper).Rotation=math.deg(angle)
    local r=angle+math.sin(i)*.8
    box(phone,x-12+math.cos(r)*12,y+math.sin(r)*12,25,1,paper).Rotation=math.deg(r)
    if i%2==0 then box(phone,x-8+math.cos(r-1)*8,y+math.sin(r-1)*8,17,1,paper).Rotation=math.deg(r-1) end
   end
  end
 end
 targets={} heat={}
 local function target(i,x,y,w,h,str)
  local a=box(phone,x,y,w,h,red,math.min(14,w/2,h/2),"TextButton")
  if name~="Heat" then
   local edge=Instance.new("UIStroke",a)
   edge.Color=tint(yellow) edge.Thickness=2 edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
   if name=="Replace" or name=="Transfer" then a.BackgroundTransparency=.44 end
   if name=="Tighten" or name=="Unscrew" then a.BackgroundTransparency=.35 a.UICorner.CornerRadius=UDim.new(1,0) end
  end
  if name=="Heat" then
   local side=i<=10
   local mark=box(a,side and (i<=5 and 5 or 20) or 11,side and 7 or (i<=12 and 6 or 21),side and 8 or 64,side and 62 or 8,red,4)
   mark.Name="Adhesive"
   a.BackgroundTransparency=1
  end
  a.Name="Pad"..i a.Text=str or "" a.Font=Enum.Font.GothamBlack a.TextSize=if gui.AbsoluteSize.Y<460 then 20 else 18 a.TextColor3=tint(ink) a.AutoButtonColor=false
  targets[i]=a
  if name~="Heat" and name~="Solder" and name~="Desolder" then
   a.Activated:Connect(function()
    if not table.find(s.done,i) then
     if name=="Tighten" or name=="Unscrew" then move(a,.19,{Rotation=225})
     elseif name=="Lift" then
      if a:GetAttribute("Busy") then return end
      a:SetAttribute("Busy",true)
      for _,v in phone:GetChildren() do if v:IsA("GuiObject") and v~=view then v.Visible=false end end
      W.lift(view)
     elseif name=="Test" then a.Text="PASS" a.BackgroundColor3=tint(mint) task.wait(.42)
     elseif name=="Replace" then
      if a:GetAttribute("Busy") then return end
      a:SetAttribute("Busy",true)
      a.Visible=false
      W.swap(view,job[3])
      task.wait(.05)
     end
     send("hit",i)
    end
   end)
  end
 end
 if name=="Heat" then
  for i=1,5 do for k=0,1 do target(i+5*k,1+209*k,43+(i-1)*79,33,76) end end
  for i=1,2 do for k=0,1 do target(10+i+k*2,34+(i-1)*89,4+435*k,86,34) end end
 elseif name=="Seal" then
  target(1,28,3,188,44) target(2,28,431,188,44) target(3,0,52,43,374) target(4,201,52,43,374)
 elseif name=="Unscrew" or name=="Tighten" then
  for i=0,3 do target(i+1,2+i%2*194,30+math.floor(i/2)*371,45,45,"+") end
 elseif name=="Solder" or name=="Desolder" then
  for i=1,3 do target(i,36+i*43,411,40,42,"•") end
 elseif name=="Transfer" then target(1,22,44,45,95,"1") target(2,82,45,118,95,"2") target(3,26,168,132,218,"3")
 elseif name=="Disconnect" or name=="Reconnect" then target(1,146,132,71,47,"Flex")
 elseif name=="Replace" then
  local loc=({Display={29,196,186,65},Battery={26,168,132,218},["USB port"]={66,402,116,51},["Front camera"]={90,14,115,55},Housing={36,182,171,66},Speaker={25,398,102,47},["Power flex"]={176,195,50,140}})[job[3]]
  target(1,loc[1],loc[2],loc[3],loc[4],job[3]=="Power flex" and "Key" or job[3])
 else target(1,57,205,130,73,name=="Test" and "Power" or "Lift") end
 if name=="Solder" or name=="Desolder" or name=="Heat" then tool=W.tool(page,name=="Heat") end
 progress=function()
  caption.Text=if n==1 then "Tap orange to continue" else #s.done.." / "..n.." complete"
  for _,i in s.done do
   local a=targets[i]
   local mark=a:FindFirstChild("Adhesive") or a
   mark.BackgroundColor3=tint(mint)
   a.Text=if a:FindFirstChild("Adhesive") then "" else "✓"
  end
 end
 progress()
end
local function home()
 local stage=s.stage
 local j=O.job(s)
 local action={Home="Open computer",Dropoff="Take phone",Ready="Open inbox",Collect="Collect  $"..O.pay(s)}
 local title={Home=s.owned[2] and "Your shop" or "Home workshop",Arriving=j[1].." is on the way",Dropoff=j[1].."  /  "..j[2],Ready="Repair complete",Returning="Pickup in progress",Collect=j[1].." is here"}
 local sub={Home="Post a listing to find your next customer.",Arriving="Listing matched  •  "..j[4],Dropoff=j[6],Ready="Let "..j[1].." know the phone is ready.",Returning=j[1].." got your message.",Collect="Hand over the "..j[4].." and get paid."}
 local f=box(page,110,419,740,107,paper,13)
 box(f,0,13,6,81,teal,3)
 pop(f)
 txt(f,23,9,470,38,title[stage],24,ink,true)
 txt(f,23,45,465,50,sub[stage],16,grey,true)
 if action[stage] then
  button(f,505,22,215,60,action[stage],function()
   if stage=="Home" or stage=="Ready" then open("desktop") else nextAction() end
  end)
 else txt(f,510,26,210,50,"•••",33,teal) end
 if reward then
  local a=box(page,312,18,336,52,mint,14)
  txt(a,0,0,336,52,reward,20,ink)
  pop(a) reward=nil
  task.delay(3,function() if a.Parent then a:Destroy() end end)
 end
end
draw=function()
 page:ClearAllChildren()
 progress=nil targets=nil tool=nil
 bg.BackgroundTransparency=if menu or s.stage=="Repair" then .19 else 1
 if menu=="hatch" then hatch() elseif menu=="store" then store() elseif menu=="desktop" then laptop()
 elseif s.stage=="Repair" then repair() else hud() home() end
end
remote.OnClientEvent:Connect(function(new)
 local prev=s
 s=new waiting=false
 if prev and not prev.owned[6] and s.owned[6] then menu="hatch" end
 if prev and s.stage=="Repair" and prev.stage=="Repair" and prev.step==s.step then progress() return end
 if prev and s.count>prev.count then reward="+$"..(s.cash-prev.cash).."    +"..(s.xp-prev.xp).." XP" end
 if not guest or (prev and prev.stage=="Home" and s.stage=="Home") or (s.stage=="Arriving") then guest=W.build(s.owned,s.count) end
 if not prev or prev.stage~=s.stage then
  if s.stage~="Home" or prev then guest(s.stage) end
 end
 draw()
end)
input.InputBegan:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then press=i end
end)
input.InputEnded:Connect(function(i) if press==i then press=nil end end)
run.RenderStepped:Connect(function(dt)
 if not tool then return end
 tool.Visible=false
 if not press or not s or not targets then return end
 local name=O.steps(s)[s.step][1]
 if name~="Heat" and name~="Solder" and name~="Desolder" then return end
 local pos=if press.UserInputType==Enum.UserInputType.Touch then Vector2.new(press.Position.X,press.Position.Y) else input:GetMouseLocation()
 if press.UserInputType~=Enum.UserInputType.Touch then pos-=game:GetService("GuiService"):GetGuiInset() end
 local localPos=(pos-page.AbsolutePosition)/scale.Scale
 tool.Position=P(localPos.X-8,localPos.Y-34) tool.Visible=true
 for i,a in targets do
  local d=pos-a.AbsolutePosition
  if d.X>=-3 and d.Y>=-3 and d.X<=a.AbsoluteSize.X+3 and d.Y<=a.AbsoluteSize.Y+3 and not table.find(s.done,i) then
   heat[i]=math.min(1,(heat[i] or 0)+dt/(name=="Heat" and (s.owned[1] and .15 or .25) or .5))
   local mark=a:FindFirstChild("Adhesive") or a
   mark.BackgroundColor3=tint(red):Lerp(tint(yellow),heat[i])
   if heat[i]>=1 and not waiting then send("hit",i) end
   break
  end
 end
end)
W.camera()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(W.camera)
pl.CharacterAdded:Connect(function() task.defer(W.camera) end)
task.delay(1,W.camera)
remote:FireServer("sync")
