local W={}
local layers={"Phone","Battery","Cameras","Socket","Speaker","Ribbon"}
local M=require(game.ReplicatedStorage:WaitForChild("Mill"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local base=C(0,100,0)
local function lamp(parent,pos,col,power,range)
 local src=Instance.new("Part")
 src.Name="Practical"
 src.Transparency=1 src.Anchored=true src.CanCollide=false
 src.Size=V(.1,.1,.1)
 src.CFrame=base*C(pos*5)
 local l=Instance.new("PointLight")
 l.Color=col l.Range=range l.Brightness=power l.Shadows=true l.Parent=src
 src.Parent=parent
end
function W.camera()
 local c=workspace.CurrentCamera
 c.CameraType=Enum.CameraType.Scriptable
 local size=c.ViewportSize
 c.FieldOfView=math.deg(2*math.atan(math.max(.326,.546*size.Y/math.max(1,size.X))))
 c.CFrame=base*CFrame.lookAt(V(.69,1.96,3.29)*5,V(.16,1.11,0)*5)
 c.Focus=base*C(0,5,0)
end
local function actor(root,variant)
 local actor=Instance.new("Model")
 local body=M.place(actor,"Visitor",C())
 local tones={"ffffff","ffcd9d","d2c4ff","bbdbff","f2bcaa","ccffce","d6d2b6"}
 for _,p in body:GetChildren() do p.Color=Color3.fromHex(tones[variant%#tones+1]) end
 local legs={}
 for i=1,2 do
  local x=(i-1.5)*1.17
  local leg=M.place(actor,"Leg",C(x,0,0))
  legs[i]={leg,leg:GetPivot()}
 end
 local pivot=body:GetPivot()
 actor.WorldPivot=C()
 actor.Name="Visitor"
 actor.Parent=root
 return function(cf,t)
  body:PivotTo(cf*C(0,.055*math.abs(t),0)*pivot)
  for i,v in legs do v[1]:PivotTo(cf*C(0,4.55,0)*A((i==1 and 1 or -1)*t*.31,0,0)*C(0,-4.55,0)*v[2]) end
 end
end
function W.build(b,order)
 local old=workspace:FindFirstChild("MillStreet")
 if old then old:Destroy() end
 local light=game:GetService("Lighting")
 light.Ambient=Color3.fromRGB(103,96,97)
 light.OutdoorAmbient=Color3.fromRGB(143,143,149)
 light.ClockTime=14.2 light.Brightness=2
 local root=Instance.new("Model") root.Name="MillStreet"
 for _,name in {"Room","Street","Bench","Station"} do M.place(root,name,base) end
 if b[2] then M.place(root,"Storefront",base) end
 if b[3] then M.place(root,"Shelves",base*C(-1.14,0,-1.8)) end
 if b[4] then M.place(root,"LED",base*C(-.86,-.51,0)) lamp(root,V(-.4,2,0),Color3.fromRGB(255,239,207),1.55,9) end
 if b[5] then actor(root,3)(base*C(-8.76,0,-.84)*A(0,.4,0),0) end
 if b[6] then
  local cat=M.place(root,"Mochi",base*C(4,4,-.035))
  local start=cat:GetPivot()
  task.defer(function()
   while root.Parent do
    cat:PivotTo(start*C(0,.03*math.sin(os.clock()*3),0)*A(0,.17*math.sin(os.clock()),0))
    task.wait(.045)
   end
  end)
 end
 lamp(root,V(.365,1.467,-.136),Color3.fromRGB(255,200,138),1.55,5.8)
 lamp(root,V(-.81,1.75,.11),Color3.fromRGB(255,230,194),.55,7)
 local phone=Instance.new("Model") phone.Name="Aster"
 for _,name in layers do M.place(phone,name,C()) end
 M.place(phone,"Glass",C())
 local home=base*phone:GetPivot()
 phone:PivotTo(home) phone.Parent=root
 local walk=actor(root,order)
 local door=base*C(7.05,0,-2.11)*A(0,-.24,0)
 walk(C(0,-50,0),0)
 root.Parent=workspace
 local serial=0
 return function(stage)
  serial+=1
  local token=serial
  local enter=stage=="Arriving" or stage=="Returning"
  local leave=stage=="Repair" or stage=="Home"
  if not (enter or leave) then return end
  local start=os.clock()
  task.spawn(function()
   while root.Parent and token==serial do
    local t=math.min(1,(os.clock()-start)/(enter and 2.23 or 1.3))
    local d=enter and 1-t or t
    local cf=door*C(0,0,-d*10)*A(0,leave and math.pi or 0,0)
    walk(cf,math.sin(t*math.pi*6))
    if stage=="Arriving" or stage=="Home" then phone:PivotTo(cf*C(-1.56,4.62,.77)*A(1.17,0,0)) end
    if stage=="Repair" then phone:PivotTo((door*C(-1.56,4.62,.77)*A(1.17,0,0)):Lerp(home,math.min(1,t*3))) end
    if t>=1 then break end
    task.wait()
   end
   if leave and root.Parent and token==serial then
    walk(C(0,-50,0),0)
    if stage=="Home" then phone:PivotTo(home) end
   end
  end)
 end
end
function W.device(parent,glass)
 local frame=Instance.new("ViewportFrame")
 frame.Name="Aster 5"
 frame.Size=UDim2.fromScale(1,1)
 frame.BackgroundTransparency=1
 frame.Ambient=Color3.fromRGB(172,177,190)
 frame.LightColor=Color3.fromRGB(255,243,216)
 frame.LightDirection=V(.3,-1,.3)
 local cam=Instance.new("Camera")
 cam.FieldOfView=9
 cam.CFrame=CFrame.lookAt(V(-.43,14.47,.855),V(-.43,0,.855),V(0,0,-1))
 cam.Parent=frame frame.CurrentCamera=cam
 for _,name in layers do M.place(frame,name,C()) end
 if glass then M.place(frame,"Glass",C()) end
 frame.Parent=parent
 return frame
end
function W.tool(parent,heat)
 local f=Instance.new("ViewportFrame")
 f.BackgroundTransparency=1 f.Size=UDim2.fromOffset(186,93)
 f.LightDirection=V(-.27,-1,.4)
 f.Ambient=Color3.fromRGB(162,168,174)
 f.LightColor=Color3.fromRGB(255,238,221)
 local cam=Instance.new("Camera")
 cam.FieldOfView=9
 cam.CFrame=CFrame.lookAt(V(3.65,25.5,.55),V(3.65,0,.55),V(0,0,-1))
 cam.Parent=f f.CurrentCamera=cam
 M.place(f,heat and "HeatGun" or "Iron",C())
 f.Visible=false f.Parent=parent
 return f
end
function W.lift(view)
 local plate=view.Glass
 local hinge=C(-.82,4.3,.855)
 local rest=hinge:ToObjectSpace(plate:GetPivot())
 local start=os.clock()
 repeat
  local t=math.min(1,(os.clock()-start)/.65)
  plate:PivotTo(hinge*A(0,0,t*1.72)*rest)
  if t>=1 then break end
  task.wait()
 until not view.Parent
end
function W.swap(view,key)
 local name=({Display="Glass",Battery="Battery",["USB port"]="Socket",["Front camera"]="Cameras",Housing="Phone",Speaker="Speaker",["Power flex"]="Ribbon"})[key]
 local piece=view:FindFirstChild(name) or M.place(view,name,C())
 local rest=piece:GetPivot()
 local start=os.clock()
 repeat
  local t=math.min(1,(os.clock()-start)/.68)
  local f=math.sin(math.pi*t)
  local x=if t<.5 then -(2*t)^2 else (2-2*t)^2
  if name=="Glass" then x=(1-t)^2 end
  piece:PivotTo(C(x*1.36,f*.31,0)*rest*A(0,x*.31,0))
  if t>=1 then break end
  task.wait()
 until not view.Parent
end
return W
