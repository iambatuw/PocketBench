# Additional figures, kept in separate collections for articulated animation.
from pathlib import Path
source=(Path(ROOT)/'art/workshop.py').read_text()
exec(source[:source.index("s=bpy.data.scenes")])
s=bpy.context.scene
exec(source[source.index("ink='202930'"):source.index('group("Room")')])
def ball(n,p,d,c,r=(0,0,0),k=16):
 v=[(d[0]*cos(2*pi*i/k)*sin(pi*j/10),d[1]*sin(2*pi*i/k)*sin(pi*j/10),d[2]*cos(pi*j/10)) for j in range(11) for i in range(k)]
 f=[(j*k+i,(j+1)*k+i,(j+1)*k+(i+1)%k,j*k+(i+1)%k) for i in range(k) for j in range(10)]
 return mesh(n,p,v,f,c,r)
skin='bc7b55';hair='332224'
group('Visitor')
B('Work shirt',(0,0,1.152),(.477,.32,.591),jade,.117)
B('Bib',(0,-.157,1.105),(.342,.031,.451),blue,.015)
B('Pocket',(0,-.183,1.105),(.231,.024,.152),ink,.011)
T('PB',(0,-.198,1.121),.061,white)
D('Collar',(0,0,1.435),.136,.064,green)
D('Neck',(0,0,1.486),.097,.094,skin)
ball('Face',(0,-.018,1.682),(.219,.196,.228),skin)
ball('Hair',(0,.018,1.8),(.233,.209,.17),hair)
ball('Fringe',(-.078,-.161,1.825),(.153,.055,.063),hair,(0,-.35,0))
ball('Nose',(0,-.217,1.644),(.021,.024,.018),'ad6648')
wire('Smile',[(-.05,-.189,1.603),(0,-.193,1.584),(.05,-.189,1.603)],.006,hair)
for h in [-1,1]:
 ball('Ear',(h*.212,0,1.655),(.039,.035,.05),skin)
 ball('Eye',(h*.083,-.201,1.689),(.017,.014,.03),black)
 ball('Catchlight',(h*.083+.004,-.215,1.701),(.005,.004,.006),white)
 rod('Brow',(h*.05,-.205,1.748),(h*.117,-.185,1.754),.009,hair)
 D('Sleeve',(h*.271,0,1.274),.093,.274,jade,(0,-h*.15,0))
 rod('Forearm',(h*.293,0,1.21),(h*.312,-.071,.899),.062,skin)
 ball('Hand',(h*.312,-.071,.887),(.065,.061,.082),skin)
 B('Strap',(h*.137,-.15,1.365),(.053,.041,.172),blue)
 B('Buckle',(h*.137,-.174,1.302),(.035,.012,.03),sun)
D('Beanie',(0,0,1.878),.243,.077,rust)
ball('Beanie',(0,.017,1.909),(.237,.221,.107),rust)
B('Badge',(0,-.244,1.879),(.067,.012,.043),white)
group('Leg')
D('Denim',(0,0,.528),.082,.84,ink,top=.119)
D('Cuff',(0,0,.165),.095,.058,blue)
B('Trainer',(0,-.058,.082),(.182,.312,.135),white,.053)
B('Sole',(0,-.058,.029),(.183,.315,.045),ink,.016)
for i in range(3):B('Laces',(0,-.088-i*.027,.149),(.094,.012,.008),rust)
group('Mochi')
ball('Body',(0,0,.114),(.102,.13,.114),sun)
ball('Head',(0,-.057,.239),(.135,.11,.113),sun)
for h in [-1,1]:
 D('Ear',(h*.085,-.061,.338),.055,.108,rust,(0,h*.33,0),9,.003)
 ball('Paw',(h*.066,-.083,.031),(.045,.063,.031),white)
 ball('Muzzle',(h*.024,-.16,.219),(.031,.018,.026),white)
 ball('Eye',(h*.054,-.157,.253),(.012,.009,.019),black)
ball('Nose',(0,-.182,.229),(.012,.008,.009),hair)
wire('Tail',[(.077,.05,.054),(.177,.007,.079),(.206,.002,.188),(.18,0,.228)],.017,rust)
for k in ['Visitor','Leg','Mochi']: groups[k].hide_render=True;groups[k].hide_viewport=True
bpy.ops.wm.save_as_mainfile(filepath=str(out/'MillStreet.blend'),copy=True,compress=True)
