from pathlib import Path
source=(Path(ROOT)/'art/workshop.py').read_text()
exec(source[:source.index("s=bpy.data.scenes")])
s=bpy.context.scene
exec(source[source.index("ink='202930'"):source.index('group("Room")')])
R=(0,pi/2,0)
for mode in ['HeatGun','Iron']:
 group(mode)
 gun=mode=='HeatGun'
 def drum(x1,x2,a,c,b=None):
  D(mode,((x1+x2)*.5,0,0),a,x2-x1,c,R,16,b)
 if gun:
  drum(0,.1,.042,steel);drum(.1,.18,.046,steel,.08)
  drum(.18,.37,.081,steel);drum(.37,.45,.092,ink,.127)
  drum(.45,.94,.127,rust);drum(.94,1.06,.125,coal,.1)
  for j in range(5):drum(.791+j*.027,.804+j*.027,.129,ink)
  B('Grip',(.77,-.23,0),(.18,.414,.154),ink,.035,(0,0,.21))
  B('Trigger',(.652,-.187,0),(.07,.118,.089),sun,.012)
  B('Display',(.6,0,.124),(.212,.086,.013),coal)
  T('320 C',(.6,0,.135),.057,mint,True)
 else:
  drum(0,.117,.003,'f19e47',.025)
  drum(.117,.341,.026,steel);drum(.341,.433,.048,ink)
  drum(.433,.891,.067,jade);drum(.891,1.063,.067,ink,.031)
  for i in range(7):drum(.442+i*.035,.451+i*.035,.071,ink)
  drum(.395,.42,.064,sun)
 wire('Lead',[(1.04,0,0),(1.14,.01,0),(1.267,-.05,0),(1.53,-.065,0)],.017,coal)
 groups[mode].hide_render=True;groups[mode].hide_viewport=True
group("Street")
for j in range(5):
 x=-2+j*1.15
 B('Street planter',(x,3.94,.236),(1.03,.57,.454),oak,.026)
 for l in range(7):
  B('Slat',(x-.45+l*.15,3.637,.23),(.136,.034,.43),maple,.007)
 for k in range(3):
  D('Shrub',(x-.32+.32*k,3.85,.484),.226,.32,('467146','6d973c','3c6437')[k],k=9,top=.132)
for j in range(7):
 B('Flagstone',(1.58,1.2+j*.361,.002),(3,.35,.015),'c5bbb1',.003)
for x in [1.02,2.492]:
 D('Bollard',(x,1.43,.322),.044,.65,ink)
 D('Reflector',(x,1.43,.591),.046,.039,sun)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'MillStreet.blend'),copy=True,compress=True)
