"""Pocket Bench / Mill Street. Blender 5.3, metres. Build in a fresh scene."""
import bpy, math, random, os, struct, json
from math import sin, cos, pi, radians as rad
from mathutils import Vector, Euler
from pathlib import Path
rng=random.Random(58)
out=Path(ROOT)/'art'
s=bpy.data.scenes.new('Mill Street | Service lab')
bpy.context.window.scene=s
s.world=bpy.data.worlds.new("North daylight")
s.world.color=(.32,.39,.52)
s.render.engine='CYCLES'
s.cycles.samples=10
s.cycles.use_denoising=True
s.cycles.max_bounces=4
s.render.resolution_percentage=100
s.view_settings.view_transform='AgX'
s.view_settings.look='AgX - Medium High Contrast'
s.view_settings.exposure=.3
s.render.image_settings.file_format='PNG'
s.render.image_settings.color_mode='RGBA'
ink='202930';coal='10161b';black='080b10';white='e9e6d9';steel='a8b4bb';silver='d7dfe2';rust='e85c26';sun='ffaf36';oak='b77043';maple='e3a769';blue='143f52';mint='55d9be';green='144b3e';jade='18877a';glow='ffedc3';sky='acd6ea'
mats={}; groups={}
def mat(c):
 if c in mats:return mats[c]
 m=bpy.data.materials.new('PB / '+c)
 rgb=tuple((int(c[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
 m.diffuse_color=rgb;m.use_nodes=True
 bs=m.node_tree.nodes.get('Principled BSDF').inputs
 bs['Base Color'].default_value=rgb
 bs['Roughness'].default_value=.24 if c in (steel,silver,black) else .49
 bs['Metallic'].default_value=.78 if c in (silver,steel) else .06
 if c in (glow,sky,mint):
  bs['Emission Color'].default_value=rgb;bs['Emission Strength'].default_value=3 if c!=mint else .65
 if c in (oak,maple):
  nodes=m.node_tree.nodes;link=m.node_tree.links.new
  n=nodes.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=4;n.inputs['Detail'].default_value=4
  v=nodes.new('ShaderNodeVectorMath');v.operation='MULTIPLY';v.inputs[1].default_value=(2,65,8)
  link(nodes.new('ShaderNodeTexCoord').outputs['Generated'],v.inputs[0]);link(v.outputs[0],n.inputs[0])
  ramp=nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].color=tuple(x*.48 for x in rgb[:3])+(1,);ramp.color_ramp.elements[1].color=rgb
  link(n.outputs[0],ramp.inputs[0]);link(ramp.outputs[0],bs['Base Color'])
 mats[c]=m;return m
def group(key):
 global G
 if key not in groups:
  groups[key]=bpy.data.collections.new(key);s.collection.children.link(groups[key])
 G=groups[key]
def put(name,data,p,c,r=(0,0,0)):
 o=bpy.data.objects.new(name,data);G.objects.link(o);o.location=p;o.rotation_euler=r
 if c:data.materials.append(mat(c));o['tone']=c
 return o
def mesh(n,p,v,f,c,r=(0,0,0)):
 m=bpy.data.meshes.new(n);m.from_pydata(v,[],f);m.update()
 return put(n,m,p,c,r)
def B(n,p,d,c,b=.002,r=(0,0,0)):
 x,y,z=[q/2 for q in d]
 v=[(a*x,h*y,k*z) for k in (-1,1) for a,h in ((-1,-1),(1,-1),(1,1),(-1,1))]
 o=mesh(n,p,v,[(3,2,1,0),(4,5,6,7)]+[(i,(i+1)%4,4+(i+1)%4,4+i) for i in range(4)],c,r)
 if b:
  m=o.modifiers.new('Machined edges','BEVEL');m.width=min(b,x*.85,y*.85,z*.85);m.segments=3 if b>.003 else 1
  m.harden_normals=True
 return o
def D(n,p,a,h,c,r=(0,0,0),k=20,top=None):
 v=[((top if j and top!=None else a)*cos(i*2*pi/k),(top if j and top!=None else a)*sin(i*2*pi/k),(j-.5)*h) for j in range(2) for i in range(k)]
 o=mesh(n,p,v,[tuple(reversed(range(k))),tuple(range(k,2*k))]+[(i,(i+1)%k,k+(i+1)%k,k+i) for i in range(k)],c,r)
 for face in list(o.data.polygons)[2:]:face.use_smooth=True
 return o
def rod(n,a,b,w,c,k=12):
 d=Vector(b)-Vector(a);return D(n,(Vector(a)+Vector(b))*.5,w,d.length,c,d.to_track_quat('Z','Y').to_euler(),k)
def wire(n,points,w,c):
 data=bpy.data.curves.new(n,'CURVE');data.dimensions='3D';data.resolution_u=6;data.bevel_depth=w;data.bevel_resolution=1
 sp=data.splines.new('BEZIER');sp.bezier_points.add(len(points)-1)
 for q,p in zip(sp.bezier_points,points):q.co=p;q.handle_left_type=q.handle_right_type='AUTO'
 return put(n,data,(0,0,0),c)
def T(msg,p,size,c,flat=False):
 d=bpy.data.curves.new('Lettering','FONT');d.body=msg;d.align_x='CENTER';d.align_y='CENTER';d.size=size;d.resolution_u=3
 return put(msg,d,p,c,(0 if flat else pi/2,0,0))
def light(p,target,power,size,color):
 a=bpy.data.lights.new('Softbox','AREA');a.energy=power;a.shape='DISK';a.size=size;a.color=color
 return put('Softbox',a,p,None,(Vector(target)-Vector(p)).to_track_quat('-Z','Y').to_euler())
front=(pi/2,0,0)
group("Room")
for i in range(22):
 B('Ash plank',(0,-2.8+i*.22,-.026),(8,.219,.05),('ad7855','926347','a76a41')[i%3],.001)
B('Plaster',(-1.55,.86,1.62),(4.9,.12,3.3),'dcd5bd')
B('Plaster',(3.48,.86,1.62),(1.45,.12,3.3),'96aca2')
B('West wall',(-2.32,-1,1.62),(.12,4,3.3),'92aaa2')
B('Transom',(1.83,.86,2.9),(2,.13,.8),white)
for i in range(30): B('Oak slat',(-2.19+i*.048,.774,1.43),(.034,.04,2.86),oak)
for x in (.91,2.75):B('Door casing',(x,.76,1.25),(.08,.2,2.5),green)
B('Door header',(1.83,.76,2.5),(1.95,.2,.12),green)
B('Daylight',(1,5,1),(18,.02,8),sky)
B('Pavement',(1,3,-.05),(10,5,.08),'acb2ab')
for i in range(6):
 x=-2+i*1.15
 B('Terrace',(x,4.5,1.32),(1.13,.3,2.64),('b56546','e5c499','a55f42')[i%3])
 for j in (0,1,2):
  for h in (-.24,.24):
   B('Window trim',(x+h,4.31,.56+j*.84),(.4,.08,.65),white)
   B('Glass',(x+h,4.25,.56+j*.84),(.34,.04,.59),'45738a')
   B('Sash',(x+h,4.22,.59+j*.84),(.35,.03,.023),white)
for j in range(13):
 x=.975+j*.143;c=(rust,white)[j%2]
 B('Awning',(x,1.17,2.3),(.144,.9,.04),c,.002,(-.28,0,0))
 B('Valance',(x,1.59,2.09),(.144,.04,.18),c,.012)
B('Entry rug',(1.58,.03,.009),(1.2,1.32,.018),green)
for i in range(6):B('Woven stripe',(1.58,-.56+i*.034,.019),(1.16,.012,.002),maple,0)
group("Bench")
B('Butcher block',(-.27,0,.76),(2.42,1.08,.08),oak,.014)
for x in (-1.29,.71):
 B('Powder coated pedestal',(x,.04,.37),(.36,.88,.7),ink,.02)
 for i in range(4):
  z=.13+i*.166
  B('Drawer',(x,-.411,z),(.34,.045,.156),green,.007)
  B('Pull',(x,-.45,z+.036),(.21,.043,.016),steel)
  B('Index',(x,-.436,z-.014),(.08,.006,.027),white)
B('Silicone service mat',(-.088,-.125,.807),(1.05,.72,.014),blue,.006)
B('Recess',(-.1,-.177,.815),(.995,.561,.003),'21566a')
for i in range(11):
 x=-.535+i*.089
 B('Bit well',(x,.165,.815),(.081,.096,.003),'102e3d')
 if i%3:
  for h in range(3): D('M1 bit',(x-.015+h*.016,.162,.821),.005,.012,steel,k=8)
for i in range(50):B('Scale',(-.57+i*.019,-.468,.816),(.001,.017 if i%5==0 else .009,.001),white,0)
T('PB    /    ESD   01',(.284,-.425,.818),.021,white,True)
# Monitor, desk application and keyboard
B('Aluminium base',(-.94,.234,.814),(.38,.24,.025),steel,.009)
B('Upright',(-.94,.278,.966),(.086,.04,.31),steel)
B('Monitor',(-.94,.21,1.179),(.803,.052,.482),ink,.019)
B('LCD',(-.94,.18,1.187),(.774,.009,.433),'102735')
T('Pocket Bench',(-.946,.17,1.249),.084,white)
T('M I L L    S T R E E T     /     S E R V I C E',(-.94,.169,1.168),.019,mint)
B('Status pill',(-.94,.17,1.07),(.26,.006,.053),jade)
T('OPEN   FOR   REPAIRS',(-.94,.165,1.069),.018,white)
D('Power',(-.588,.18,.96),.004,.006,mint,front)
B('Keyboard',(-.99,-.134,.82),(.562,.214,.037),ink,.012)
for j in range(5):
 for i in range(14):
  if j==0 and 4<=i<=9:continue
  B('PBT key',(-1.239+i*.038,-.209+j*.038,.849),(.034,.034,.023),rust if i==0 and j==4 else (steel if j in [0,4] or i in [0,13] else white),.004)
B('Space',(-.992,-.209,.849),(.225,.034,.023),maple,.005)
B('Mouse',(-.67,-.175,.837),(.088,.148,.068),white,.031)
B('Wheel',(-.67,-.145,.871),(.009,.04,.01),ink)
wire('USB lead',[(-.67,-.11,.83),(-.63,.06,.81),(-.69,.3,.812),(-.99,.57,.76)],.004,coal)
wire('Display lead',[(-.84,.25,1.08),(-.85,.38,.82),(-.72,.53,.79),(-.74,.58,.48)],.009,coal)
group("Station")
B('Walnut peg frame',(-.045,.722,1.404),(1.55,.072,1.012),oak,.015)
B('Perforated steel',(-.045,.668,1.404),(1.485,.063,.96),'234044',.009)
for j in range(12):
 for i in range(21):D('Perforation',(-.74+i*.069,.635,1.02+j*.07),.008,.002,coal,front,8)
B('Tool rail',(-.227,.58,1.39),(.675,.078,.043),steel)
for i in range(8):
 x=-.5+i*.078
 D('Spindle',(x,.548,1.329),.007,.31,steel)
 D('Grip',(x,.548,1.5),.024,.18,(rust,ink,sun,jade)[i%4])
 for j in range(4):D('Knurl',(x,.548,1.445+j*.028),.025,.009,coal)
 D('Swivel',(x,.548,1.603),.03,.02,steel)
for j in range(3):
 x=.195+j*.171
 B('Bin',(x,.526,1.167),(.158,.19,.14),('da552a','c5cbbf','eca13f')[j],.012)
 B('Lip',(x,.515,1.24),(.17,.2,.014),ink)
 B('Label',(x,.424,1.167),(.105,.009,.049),white)
 T(('M1.2','FLEX','USB-C')[j],(x,.417,1.167),.026,ink)
for i in range(2):
 x=.26+.142*i
 for h in (-1,1):
  rod('Pliers',(x+h*.05,.58,1.34),(x,.58,1.51),.019,(rust,sun)[i])
  rod('Jaw',(x,.58,1.51),(x+h*.018,.58,1.603),.012,steel)
 D('Pivot',(x,.58,1.51),.025,.052,steel,front)
B('Shelf',(-.363,.555,1.956),(2.29,.41,.056),oak,.009)
B('Strip light',(-.36,.4,1.92),(2.07,.033,.018),glow)
for i in range(6):
 x=-1.41+i*.07
 h=.27+.05*(i%3)
 B('Manual',(x,.574,1.984+h/2),(.064,.25,h),[green,white,ink,rust,blue,maple][i])
 for z in (2.03,2.05):B('Spine',(x,.446,z),(.062,.003,.005),sun)
for i in range(2):
 B('Parts carton',(-.758,.543,2.067+i*.168),(.44,.29,.161),maple,.006)
 B('Card',(-.758,.394,2.067+i*.168),(.22,.005,.062),white)
 T(('GLASS   /   01','BATTERY   /   02')[i],(-.758,.39,2.067+i*.168),.022,ink)
# Articulated task light
D('Clamp',(.79,.31,.828),.093,.057,ink)
for a,b in [((.79,.31,.86),(.83,.29,1.51)),((.83,.29,1.51),(.405,.19,1.74))]:
 for h in (-.024,.024):rod('Arm',(a[0]+h,a[1],a[2]),(b[0]+h,b[1],b[2]),.011,ink)
 D('Hinge',b,.046,.074,ink,front)
 D('Cap',(b[0],b[1]-.039,b[2]),.022,.012,steel,front)
D('Spun shade',(.405,.19,1.62),.149,.185,rust,top=.055)
D('Rim',(.405,.19,1.525),.152,.014,rust)
D('Diffuser',(.405,.19,1.514),.142,.011,glow)
# Rework station
B('Hot air station',(.218,.376,.915),(.39,.25,.218),ink,.019)
B('Face',(.218,.244,.91),(.358,.018,.186),'465458')
B('OLED',(.157,.231,.938),(.189,.008,.072),coal)
T('320  °C',(.157,.224,.94),.047,mint)
for i in range(3):D('Switch',(.091+i*.056,.226,.867),.015,.021,(rust,white,white)[i],front)
D('Encoder',(.326,.217,.912),.046,.052,steel,front)
D('Dial',(.326,.186,.912),.033,.014,coal,front)
wire('Iron cable',[(.387,.23,.87),(.51,.15,.822),(.799,-.03,.82),(.74,-.39,.835),(.582,-.365,.86)],.008,coal)
for i in range(3):
 x=.495+i*.084
 for y,l,w,c in [(-.188,.263,.032,(ink,rust,blue)[i]),(-.056,.058,.024,steel),(.057,.174,.009,steel),(.15,.03,.005,coal)]:
  D('Precision tool',(x,y,.854),w,l,c,front)
 for j in range(5):D('Insulator',(x,-.109-j*.019,.854),.033,.006,ink,front)
def plant(x,y,z,k):
 D('Stoneware',(x,y,z+.092*k),.092*k,.184*k,white,top=.121*k)
 D('Soil',(x,y,z+.185*k),.115*k,.008*k,coal)
 for i in range(21):
  ang=i*2.4;h=rng.uniform(.17,.4);w=rng.uniform(.058,.25);v=[]
  for j in range(8):
   t=j/7
   for q in (-1,0,1):
    r=w*t;u=q*.045*sin(t*pi)**.65
    v.append((r*cos(ang)+u*sin(ang),r*sin(ang)-u*cos(ang),h*t-.165*t**3*w/.25+abs(u)*.32))
  mesh('Leaf',(x,y,z+.185*k),[tuple(n*k for n in p) for p in v],[(j,j+1,j+4,j+3) for j in range(21) if j%3<2],('3d7850','659841','34604a','89ae4e')[i%4])
plant(-1.364,-.003,.8,.72);plant(.483,.554,1.984,1.04);plant(2.39,.13,0,2.57)
# Radio clock
B('Clock',(-.125,.5,2.102),(.47,.185,.232),ink,.04)
B('LCD',(-.125,.405,2.102),(.427,.01,.18),coal)
T('09 : 41',(-.125,.396,2.101),.115,glow)
group('Storefront')
B('Counter',(1.46,-.136,.478),(1.04,.45,.956),green,.02)
B('Countertop',(1.46,-.136,.973),(1.085,.49,.05),maple,.011)
T('Pocket Bench',(1.456,-.373,.744),.114,white)
for i in range(21):B('Flute',(.98+i*.048,-.373,.301),(.023,.042,.602),oak)
group('Shelves')
for j in range(3):
 z=1.14+j*.32
 B('Merchandise',(2.362,.023,z),(.72,.299,.033),maple)
 for i in range(5):
  x=2.09+i*.132
  B('Phone case',(x,.007,z+.134),(.117,.029,.227),[blue,rust,green,white,sun][i],.014)
  B('Camera recess',(x-.025,-.013,z+.2),(.043,.013,.058),ink,.005)
group('LED')
for i in range(3):
 x=-1.3+i*.71
 rod('Cord',(x,.045,2.16),(x,.045,3.1),.005,ink)
 D('Pendant',(x,.045,2.145),.106,.14,green,top=.036)
 D('Bulb',(x,.045,2.073),.088,.018,glow)
group('Phone')
# Phone geometry in local coordinates. 1 unit = 100 mm.
def slab(n,x,y,z,w,d,h,a,c):
 v=[]
 for k in (-1,1):
  for j in range(4):
   for i in range(7):
    t=(j+i/6)*pi/2
    v.append(((-1 if j in [1,2] else 1)*(w/2-a)+a*cos(t),(-1 if j>=2 else 1)*(d/2-a)+a*sin(t),k*h/2))
 return mesh(n,(x,y,z),v,[tuple(reversed(range(28))),tuple(range(28,56))]+[(i,(i+1)%28,(i+1)%28+28,i+28) for i in range(28)],c)
slab('Titanium chassis',0,0,0,.76,1.52,.074,.112,steel)
slab('Seal',0,0,.038,.744,1.503,.012,.104,coal)
slab('Frame',0,0,.046,.705,1.465,.009,.094,'56636a')
for x,y in [(-.387,.35),(-.387,.16),(.387,.285)]:B('Side switch',(x,y,0),(.019,.153,.033),steel,.007)
for i in range(9):D('Port',(-.26+i*.065,-.761,0),.009,.005,ink,front)
B('USB-C',(0,-.762,0),(.132,.008,.034),coal)
slab('PCB',0,.468,.059,.649,.447,.021,.06,'103f38')
slab('PCB',.235,-.116,.059,.173,.82,.019,.023,'164e43')
for i in range(72):
 x=.19+(i%4)*.032;y=-.46+(i//4)*.058
 B('Capacitor',(x,y,.073),(.019,.031,.009),(steel,oak,black,white)[i%4],.001)
for x,y,w,d in [(.21,.46,.164,.225),(.005,.366,.164,.146),(.218,.104,.115,.201),(.245,-.216,.099,.186)]:
 slab('Shield',x,y,.083,w,d,.022,.009,steel)
 B('IC',(x,y,.098),(w*.76,d*.81,.013),ink)
 T('PB  5G',(x,y,.106),.018,silver,True)
for x,y,a in [(-.219,.553,.092),(-.219,.362,.081),(-.054,.551,.064),(.071,.658,.031)]:
 for j,c in enumerate((black,steel,ink,'0b1c31','23394c',black)):
  D('Optics',(x,y,.086+j*.004),a*(1-j*.135),.005,c,k=32)
 D('Catchlight',(x-.018,y+.022,.111),.007,.002,sky)
slab('Battery',-.09,-.134,.079,.438,.737,.046,.025,'1e232a')
T('POCKET',(-.09,-.03,.104),.063,white,True)
T('Li-ion     /     15.4 Wh',(-.09,-.107,.104),.033,silver,True)
T('3.85 V     4000 mAh',(-.09,-.157,.104),.026,silver,True)
for i in range(33):B('Barcode',(-.211+i*.0075,-.32,.105),(.002+i%3*.001,.065,.002),white,0)
T('PB - A5     0438',(-.09,-.389,.105),.024,white,True)
slab('Speaker',-.13,-.618,.084,.352,.142,.041,.02,coal)
slab('Taptic motor',.193,-.608,.084,.207,.152,.041,.019,ink)
T('HAPTIC',(.192,-.61,.107),.029,white,True)
B('Charge PCB',(0,-.657,.107),(.129,.112,.008),green)
for i in range(3):D('Solder pad',(-.045+i*.045,-.636,.113),.015,.006,maple)
B('Port assembly',(0,-.718,.114),(.145,.056,.018),steel)
for j in range(2):
 B('Flex',(.172,.23+j*.109,.105),(.159,.065,.009),'c47726')
 B('Connector',(.216,.23+j*.109,.112),(.091,.061,.008),coal)
 for i in range(8):B('Pin',(.18+i*.01,.23+j*.109,.118),(.003,.04,.002),sun,0)
for x in (-.315,.315):
 for y in (-.61,.61,.237,-.47):
  D('Phillips',(x,y,.108),.017,.009,silver)
  for r in (0,pi/2):B('Slot',(x,y,.114),(.024,.004,.002),ink,0,(0,0,r))
group('Glass')
slab('Lens',0,0,.124,.758,1.518,.012,.111,black)
slab('OLED',0,0,.133,.716,1.476,.009,.096,'102b40')
slab('Notch',0,.678,.14,.214,.055,.008,.026,black)
D('Front lens',(.074,.678,.147),.014,.002,blue)
T('09:41',(0,.386,.145),.158,white,True)
T('Monday, 23 March',(0,.53,.145),.038,white,True)
slab('Gesture bar',0,-.686,.143,.25,.01,.002,.004,white)
group('Photography')
light((-1.4,-1.6,3.2),(0,0,.86),95,2.5,(1,.85,.68))
light((1.65,.48,2.38),(-.72,-.3,.5),130,1.4,(.79,.89,1))
light((.391,.181,1.48),(.04,-.11,.81),8,.32,(1,.75,.43))
cam=put('Studio camera',bpy.data.cameras.new('Lens'),(0,0,0),None);s.camera=cam
def look(p,q):
 cam.location=p;cam.rotation_euler=(Vector(q)-Vector(p)).to_track_quat('-Z','Y').to_euler()
def room():
 cam.data.type='PERSP';cam.data.lens=38;look((.69,-3.29,1.95),(.14,0,1.126))
 s.render.resolution_x=1440;s.render.resolution_y=810;s.render.film_transparent=False
room()
for key in ['Storefront','Shelves','LED']:groups[key].hide_render=True;groups[key].hide_viewport=True
for key in ['Phone','Glass']:
 for o in groups[key].objects:
  o.location=Vector((-.086,-.171,.832))+o.location*.207;o.scale=(.207,)*3
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  area.spaces.active.region_3d.view_perspective='CAMERA'
  area.spaces.active.overlay.show_overlays=False
  area.spaces.active.shading.color_type='MATERIAL'
s.render.filepath=str(out/'render/room.png')
bpy.ops.wm.save_as_mainfile(filepath=str(out/'MillStreet.blend'),copy=True,compress=True)
print('Built',len(s.objects),'objects')
