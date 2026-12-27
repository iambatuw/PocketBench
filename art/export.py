import bpy,struct,math,json
from mathutils import Vector
from pathlib import Path
s=bpy.context.scene
dest=Path(ROOT)/'art'
records={}
for g in s.collection.children:
 if g.name.split('.')[0]=='Photography':continue
 visible=g.hide_viewport;g.hide_viewport=False
 graph=bpy.context.evaluated_depsgraph_get()
 segments=[]
 for o in g.objects:
  if 'tone' not in o:continue
  # Keep full bevels in the source. Use low-poly silhouettes for detail below 5 mm.
  simple=o.type=='MESH' and len(o.modifiers) and (g.name=='Street' or o.modifiers[0].width <=.004 or o.name.startswith(('PBT','Manual','Window','Awning','Sash','Phone case','Label','Card','PCB')))
  obj=o if simple else o.evaluated_get(graph)
  m=obj.to_mesh()
  if not m:continue
  m.calc_loop_triangles()
  if len(m.loop_triangles):
   v=bytearray()
   for p in m.vertices:
    x,y,z=obj.matrix_world@p.co
    v+=struct.pack('<hhh',max(-32768,min(32767,round(x*5000))),round(z*5000),round(-y*5000))
   tri=b''.join(struct.pack('<HHH',*t.vertices) for t in m.loop_triangles)
   target=segments
  if g.name.split('.')[0]=='Phone':
   kind=o.name.split('.')[0]
   part=None
   if kind in ('Battery','Barcode') or o.type=='FONT' and o.location.x<-.09:part='Battery'
   if kind in ('Port assembly','Charge PCB','Solder pad','USB-C'):part='Socket'
   if kind in ('Optics','Catchlight'):part='Cameras'
   if kind=='Speaker':part='Speaker'
   if kind in ('Flex','Connector','Pin','Side switch'):part='Ribbon'
   if part:target=records.setdefault(part,[])
  target.append(struct.pack('<HH',len(m.vertices),len(m.loop_triangles))+bytes.fromhex(o['tone'])+v+tri)
  obj.to_mesh_clear()
 records[g.name.split('.')[0]]=b''.join(segments)
 g.hide_viewport=visible
for name,data in records.items():
 if type(data)==list:data=b''.join(data)
 (dest/(name+'.bin')).write_bytes(data)
 print(name,len(data))




