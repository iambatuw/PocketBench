-- Blender mesh streams. Each object has one sRGB material and its own indices.
local assets=game:GetService("AssetService")
local encoding=game:GetService("EncodingService")
local folder=game:GetService("ReplicatedStorage"):WaitForChild("Assets")
local cache={}
local M={}
local V=Vector3.new
local function source(name)
 if cache[name] then return cache[name] end
 local raw=encoding:Base64Decode(buffer.fromstring(require(folder:WaitForChild(name))))
 local b=encoding:DecompressBuffer(raw,Enum.CompressionAlgorithm.Zstd)
 local offset=0
 local parts={}
 while offset<buffer.len(b) do
  local mesh=assert(assets:CreateEditableMesh(),"Could not allocate "..name)
  local count=0
  local lo,hi=V(1e5,1e5,1e5),V(-1e5,-1e5,-1e5)
  local palette={}
  while offset<buffer.len(b) do
   local nv,nt=buffer.readu16(b,offset),buffer.readu16(b,offset+2)
   if count+nt>8500 and count>0 then break end
   count+=nt
   local rgb=Color3.fromRGB(buffer.readu8(b,offset+4),buffer.readu8(b,offset+5),buffer.readu8(b,offset+6))
   local color=palette[rgb] or mesh:AddColor(rgb,1)
   palette[rgb]=color
   local colors={color,color,color}
   offset+=7
   local ids={}
   for i=0,nv-1 do
    local p=V(buffer.readi16(b,offset),buffer.readi16(b,offset+2),buffer.readi16(b,offset+4))/1000
    lo=lo:Min(p) hi=hi:Max(p)
    ids[i]=mesh:AddVertex(p)
    offset+=6
   end
   for _=1,nt do
    local a,c,d=buffer.readu16(b,offset),buffer.readu16(b,offset+2),buffer.readu16(b,offset+4)
    local face=mesh:AddTriangle(ids[a],ids[c],ids[d])
    mesh:SetFaceColors(face,colors)
    offset+=6
   end
  end
  local origin=(lo+hi)*.5
  for _,id in mesh:GetVertices() do mesh:SetPosition(id,mesh:GetPosition(id)-origin) end
  local fixed=assets:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true})
  if fixed then mesh:Destroy() mesh=fixed end
  local p=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
  p.Name=name
  p.Color=Color3.new(1,1,1)
  p.Material=Enum.Material.SmoothPlastic
  p.DoubleSided=true
  p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
  p.Position=origin
  table.insert(parts,{part=p,mesh=mesh})
 end
 cache[name]=parts
 return parts
end
function M.place(parent,name,cf)
 local model=Instance.new("Model")
 model.Name=name
 for _,data in source(name) do
  local p=data.part:Clone()
  p.CFrame=cf*p.CFrame
  p.Parent=model
 end
 model.Parent=parent
 return model
end
return M
