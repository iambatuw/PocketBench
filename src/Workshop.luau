local W={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local function rgb(x) return Color3.fromHex(x) end
local ink,white,teal,orange,gold,wood,green="253047","fff2cc","148684","fb603c","ffbb32","c47749","68bd60"
local colors={orange,gold,"78ccec",green,"c199ed",teal}
local function animate(o,t,props)
 game:GetService("TweenService"):Create(o,TweenInfo.new(t,Enum.EasingStyle.Sine),props):Play()
end
function W.camera()
 local c=workspace.CurrentCamera
 c.CameraType=Enum.CameraType.Scriptable
 c.FieldOfView=36
 c.CFrame=CFrame.lookAt(V(0,108.1,16),V(0,103,-1))
 c.Focus=C(0,103,-1)
end
function W.build(b,order)
 local old=workspace:FindFirstChild("PocketBench")
 if old then old:Destroy() end
 local light=game:GetService("Lighting")
 light.Ambient=rgb("9690aa")
 light.OutdoorAmbient=rgb("b5afbf")
 light.ClockTime=14
 local root=Instance.new("Model")
 root.Name="PocketBench"
 local shop=b[2]
 local parent=root
 local function box(name,x,y,z,w,h,d,col,rot,shape)
  local p=Instance.new("Part")
  p.Name=name
  p.Anchored=true
  p.CanCollide=false
  p.Size=V(w,h,d)
  p.CFrame=C(x,y+100,z)*(rot or C())
  p.Color=rgb(col)
  p.Material=Enum.Material.SmoothPlastic
  if shape then p.Shape=shape end
  p.Parent=parent
  return p
 end
 local function ball(x,y,z,w,h,d,col,r)
  local p=box("Round",x,y,z,w,h,d,col,r) local m=Instance.new("SpecialMesh",p) m.MeshType=Enum.MeshType.Sphere return p
 end
 local function cyl(x,y,z,w,h,col,r)
  return box("Cylinder",x,y,z,h,w,w,col,r or A(0,0,math.pi/2),Enum.PartType.Cylinder)
 end
 local function label(part,str,col)
  local gui=Instance.new("SurfaceGui")
  gui.Face=Enum.NormalId.Back
  gui.CanvasSize=Vector2.new(520,520*part.Size.Y/part.Size.X)
  gui.Parent=part
  local t=Instance.new("TextLabel")
  t.Size=UDim2.fromScale(.94,.86)
  t.Position=UDim2.fromScale(.03,.07)
  t.Text=str
  t.Font=Enum.Font.GothamBlack
  t.TextScaled=true
  t.TextColor3=rgb(col)
  t.BackgroundTransparency=1
  t.Parent=gui
 end
 local function plant(x,y,z,k)
  cyl(x,y+.34*k,z,.86*k,.68*k,orange)
  cyl(x,y+.65*k,z,.97*k,.16*k,"ff9762")
  cyl(x,y+.74*k,z,.8*k,.03*k,ink)
  for i=-2,2 do ball(x+i*.21*k,y+1.13*k,z+i%2*.14*k,.38*k,(1.38-math.abs(i)*.19)*k,.32*k,i%2==0 and green or "237759",A(0,0,-i*.51)) end
 end
 -- Surrounding room and sunlit street
 for i=-13,13 do box("Floor",i*1.45,-.12,0,1.44,.24,25,i%2==0 and "e4a567" or "edb574") end
 box("Wall",-6,5,-5,18,12,.34,shop and "15655f" or "63bfaf")
 box("Wall",13,5,-5,11,12,.34,"63bfaf")
 box("Lintel",5.25,10,-5,4.5,4,.35,teal)
 box("Sky",0,6,-12,55,22,.2,"9adaff")
 for i=-4,5 do
  local h=4+(i*7)%5
  box("Town",i*3,h/2,-10,2.94,h,1,i%2==0 and "f7a78b" or "e4c7a1")
  for j=1,3 do for k=-1,1 do box("Window",i*3+k*.83,h-j*1.6+.5,-9.48,.54,.9,.1,"548fa2") end end
  ball(i*3,2,-7,4,3,3,green)
 end
 for _,x in {3,7.5} do box("Door frame",x,4,-4.8,.33,8,.6,white) end
 for i=0,8 do box("Canopy",3.15+i*.53,7.65,-4.39,.53,.73,1.5,i%2==0 and orange or white,A(.15,0,0)) end
 box("Wainscot",-6,1.3,-4.76,18,2.6,.22,teal)
 box("Trim",-6,2.62,-4.62,18,.15,.22,white)
 box("Rug",5,.03,-2,4,.05,4,orange)
 for i=-1,1 do box("Stripe",5,.07,-2+i*1.5,3.9,.03,.11,gold) end
 if not b[3] then plant(8,0,-2,2.2) end
 -- Tools and storage
 box("Peg frame",-.3,5.15,-4.51,5.65,3.96,.26,white)
 box("Board",-.3,5.15,-4.32,5.4,3.7,.19,"b4673d")
 for i=-7,7 do for j=-4,4 do cyl(-.3+i*.35,5.15+j*.385,-4.21,.085,.03,"78402e",A(0,math.pi/2,0)) end end
 for i=1,6 do
  local x=-3+i*.42
  cyl(x,4.75,-4,.09,1.45,ink)
  cyl(x,5.34,-4,.25,.81,colors[i])
  cyl(x,5.04,-4,.27,.12,white)
 end
 for i=1,3 do
  local x=.1+i*.57
  box("Parts bin",x,4.3,-3.99,.52,.47,.54,colors[i])
  box("Tag",x,4.3,-3.71,.27,.14,.03,white)
 end
 label(box("Sign",1.06,5.9,-4,2.26,.95,.25,ink),"FIX IT",gold)
 box("Shelf",-5.86,5.4,-4,4.52,.22,1.4,wood)
 plant(-4.6,5.51,-4,.85)
 for i=1,5 do box("Manual",-5.35-i*.34,6.12,-4,.31,1.19+i%2*.18,.81,colors[i]) end
 if shop then
  label(box("Shop sign",-.5,8,-4.4,7,1.15,.33,ink),"POCKET BENCH",white)
  box("Counter",5,1.3,-.4,4,2.6,1.5,teal)
  box("Countertop",5,2.7,-.4,4.14,.23,1.65,white)
 end
 if b[3] then
  for j=1,3 do
   box("Rack",8.95,j*1.5,-1,2.85,.14,1.2,white)
   for i=1,4 do box("Cases",7.48+i*.57,j*1.5+.53,-1,.5,.91,.2,colors[i+j-1],A(-.15,0,0)) end
  end
 end
 if b[4] then
  for _,x in {-3,2} do
   local p=box("LED",x,7,-3,3,.14,.53,white)
   p.Material=Enum.Material.Neon
   local l=Instance.new("PointLight",p) l.Range=9 l.Brightness=1.35
  end
 end
 -- Workbench
 for _,x in {-6,2} do box("Leg",x,1.36,1,1,2.72,3.8,ink) end
 box("Desk",-2,2.85,1,10.4,.43,4.8,wood)
 box("Veneer",-2,3.08,1,10.48,.14,4.86,"ffbe75")
 box("Mat",-.7,3.18,1.42,4.95,.06,3.36,teal)
 for i=1,6 do box("Tray",-3.25+i*.61,3.22,.13,.52,.03,.4,"135863") end
 for i=1,2 do
  cyl(1+i*.26,3.32,1.64,.18,1.2,i==1 and gold or orange,A(0,math.pi/2,0))
  cyl(1+i*.26,3.32,.75,.07,.61,ink,A(0,math.pi/2,0))
 end
 box("Monitor base",-5,3.22,0,1.72,.15,1,ink)
 box("Stand",-5,3.79,0,.35,1.3,.32,ink)
 box("Computer",-5,4.68,0,3.53,2.22,.36,white)
 local screen=box("Screen",-5,4.68,.19,3.25,1.94,.04,ink)
 label(screen,"pocket\nbench",gold)
 box("Keyboard",-5,3.23,1.78,2.45,.15,.89,white)
 for i=-5,5 do for j=-1,1 do box("Key",-5+i*.211,3.33,1.78+j*.24,.186,.07,.21,i==5 and orange or "9ea6b8") end end
 ball(-3.53,3.27,1.84,.43,.28,.66,white)
 plant(2.52,3.15,.07,.96)
 local phone=box("Phone",-.79,3.31,1.59,1.08,.17,2.01,ink,A(0,-.16,0))
 local glass=box("Glass",-.79,3.404,1.59,.96,.03,1.86,"76dddf",A(0,-.16,0))
 local deskPhone=phone.CFrame
 local function person(name,x,z,col)
  parent=Instance.new("Model",root) parent.Name=name
  local skin=order%2==0 and "ffbe8b" or "b56d4e"
  for _,i in {-1,1} do
   box("Jeans",x+i*.42,.97,z,.72,1.65,.79,ink)
   box("Shoes",x+i*.42,.26,z+.16,.79,.5,1.17,white)
   box("Sleeve",x+i*1.1,2.7,z,.54,1.3,.87,col,A(0,0,i*.12))
   ball(x+i*1.2,2.04,z,.58,.62,.7,skin).Name="Hand"
  end
  box("Sweater",x,2.54,z,1.74,1.92,1.06,col)
  box("Pocket",x,2.27,z+.55,1,.39,.1,white)
  cyl(x,4.26,z,1.79,1.58,skin)
  for _,i in {-1,1} do ball(x+i*.34,4.29,z+.84,.13,.22,.13,ink) end
  for _,i in {-1,1} do box("Smile",x+i*.07,4,z+.89,.16,.045,.06,ink,A(0,0,i*.34)) end
  cyl(x,4.98,z,1.94,.54,"4e3030")
  cyl(x,5.33,z,2,.39,col)
  box("Peak",x,5.17,z+.8,1.8,.14,1.08,col)
  local m=parent parent=root return m
 end
 if b[5] then person("Assistant",-8.2,-.5,teal) end
 if b[6] then
  ball(2.42,3.69,2,1.1,1.09,1,gold)
  for _,i in {-1,1} do
   box("Ear",2.42+i*.34,4.11,2,.32,.32,.27,gold,A(0,0,.79))
   ball(2.42+i*.21,3.72,2.46,.1,.17,.11,ink)
  end
  ball(2.42,3.59,2.5,.14,.09,.08,orange)
 end
 local npc=person("Guest",5,-2.18,colors[order%6+1])
 local goal=npc:GetPivot()
 local limbs={}
 for _,p in npc:GetChildren() do
  local arm=p.Name=="Hand" or p.Name=="Sleeve"
  if arm or p.Name=="Jeans" or p.Name=="Shoes" then
   local joint=C(p.Position.X,arm and 103.3 or 101.76,-2.18)
   table.insert(limbs,{p,goal:ToObjectSpace(joint),joint:ToObjectSpace(p.CFrame),math.sign(p.Position.X-5)*(arm and -1 or 1)})
  end
 end
 npc:PivotTo(goal+CFrame.new(0,-25,0).Position)
 root.Parent=workspace
 return function(stage)
  if stage=="Home" or stage=="Arriving" or stage=="Dropoff" or stage=="Repair" then
   local target=if stage=="Repair" then deskPhone elseif stage=="Dropoff" or stage=="Home" then C(4,103.05,-.95)*A(.45,0,0) else C(4,76,0)
   if stage=="Home" or stage=="Repair" then
    animate(phone,.32,{CFrame=target})
    animate(glass,.32,{CFrame=target*C(0,.094,0)})
   else
    phone.CFrame=target glass.CFrame=target*C(0,.094,0)
   end
  end
  local arriving=stage=="Arriving" or stage=="Returning"
  local leaving=stage=="Repair" or stage=="Home"
  if not arriving and not leaving then return end
  local start=os.clock()
  local stop=if leaving then 1.1 else 2.3
  task.spawn(function()
   while root.Parent do
    local t=math.min((os.clock()-start)/stop,1)
    local u=if leaving then t else 1-t
    npc:PivotTo(goal*C(0,.16*math.abs(math.sin(t*math.pi*6)),-6*u)*A(0,leaving and math.pi or 0,.05*math.sin(t*math.pi*6)))
    local walk=math.sin(t*math.pi*6)*.45
    for _,limb in limbs do
     limb[1].CFrame=npc:GetPivot()*limb[2]*A(walk*limb[4],0,0)*limb[3]
    end
    if stage=="Home" or stage=="Arriving" then
     local hand=npc:GetPivot()*C(-1,.25,1.05)*A(.7,0,0)
     phone.CFrame=hand glass.CFrame=hand*C(0,.094,0)
    end
    if t>=1 then break end
    task.wait()
   end
   if leaving and npc.Parent then npc:PivotTo(goal*C(0,-25,0)) end
   if stage=="Home" and root.Parent then phone.CFrame=C(0,75,0) glass.CFrame=C(0,75,0) end
  end)
 end
end
return W
