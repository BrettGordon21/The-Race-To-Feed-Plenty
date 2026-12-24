"""Generate original Y-up glTF 2.0 meshes. Units match the two-unit city grid."""
from pathlib import Path
from math import sin, cos, tau, sqrt
from collections import defaultdict
import json, struct, sys

OUT=Path(sys.argv[1]) if len(sys.argv)>1 else Path('game/assets/districts')
OUT.mkdir(parents=True,exist_ok=True)
surfaces=defaultdict(list)
paint=['b8b4a9','a14035','30587b','e9e9e2','597461','3a3c43','d29d49','788998']
glass='385868'
trim='c9c9bf'
dark='303338'
steel='89939b'
black='222429'
def face(points,color):
    a,b,c=points[:3]
    x,y,z=[v-u for u,v in zip(a,b)]
    i,j,k=[v-u for u,v in zip(a,c)]
    n=(y*k-z*j,z*i-x*k,x*j-y*i)
    length=sqrt(sum(v*v for v in n))
    if length<1e-12:return
    normal=tuple(v/length for v in n)
    rgb=tuple((v/255)**2.2 for v in bytes.fromhex(color))
    key='glass' if color==glass else 'metal' if color in [steel,*paint] else 'matte'
    surfaces[key].append([(p,normal,rgb) for p in points])

def loft(rings,col):
    # counterclockwise viewed along -Z
    face(rings[0][::-1],col)
    face(rings[-1],col)
    for a,b in zip(rings,rings[1:]):
        for j in range(len(a)):face([a[j-1],a[j],b[j],b[j-1]],col)

def box(x,y,z,w,h,d,col):
    loft([[(x+i*w/2,y+j*h/2,z+f*d/2) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]] for f in [-1,1]],col)

def barrel(x,y,z,r,h,col,wheel=False):
    rings=[]
    for side in [-1,1]:
        ring=[]
        for i in range(16):
            a=r*cos(tau*i/16)
            b=r*sin(tau*i/16)
            t=h*side/2
            ring.append((x+t,y+a,z+b) if wheel else (x+b,y+t,z+a))
        rings.append(ring)
    loft(rings,col)

def write(name):
    raw=bytearray()
    views=[]
    access=[]
    materials=[]
    prim=[]
    def block(values,index=False,pos=False):
        offset=len(raw)
        for row in values:raw.extend(struct.pack('<H',row) if index else struct.pack('<3f',*row))
        views.append(dict(buffer=0,byteOffset=offset,byteLength=len(raw)-offset))
        raw.extend(b'\0'*(-len(raw)%4))
        obj=dict(bufferView=len(views)-1,count=len(values),componentType=5123 if index else 5126,type='SCALAR' if index else 'VEC3')
        if pos:obj.update(min=list(map(min,zip(*values))),max=list(map(max,zip(*values))))
        access.append(obj)
        return len(access)-1
    for key,polygons in surfaces.items():
        data=[]
        indices=[]
        for polygon in polygons:
            base=len(data)
            data.extend(polygon)
            for j in range(2,len(polygon)):indices.extend([base,base+j-1,base+j])
        p,n,c=zip(*data)
        attrs=dict(POSITION=block(p,pos=True),NORMAL=block(n),COLOR_0=block(c))
        prim.append(dict(attributes=attrs,indices=block(indices,True),material=len(materials)))
        met,rough={'matte':(0,.81),'glass':(.35,.13),'metal':(.48,.32)}[key]
        materials.append(dict(name=key,pbrMetallicRoughness=dict(metallicFactor=met,roughnessFactor=rough)))
    doc=dict(asset=dict(version='2.0',generator='FeedWorld municipal kit'),buffers=[dict(byteLength=len(raw))],accessors=access,bufferViews=views,materials=materials,meshes=[dict(primitives=prim)],nodes=[dict(mesh=0,name=name)],scenes=[dict(nodes=[0])],scene=0)
    data=json.dumps(doc,separators=(',',':')).encode()
    data+=b' '*(-len(data)%4)
    (OUT/(name+'.glb')).write_bytes(struct.pack('<4sIIII',b'glTF',2,28+len(data)+len(raw),len(data),0x4e4f534a)+data+struct.pack('<II',len(raw),0x004e4942)+raw)
    surfaces.clear()

def vehicle(kind,v):
    c=paint[v%8]
    truck=kind=='cargo_truck'
    bus=kind=='transit_bus'
    l=.28 if truck else .24 if bus else .145
    def shell(rows,color):
        loft([[(-w*.88,lo,z),(w*.88,lo,z),(w,lo+.009,z),(w,hi-.009,z),(w*.87,hi,z),(-w*.87,hi,z),(-w,hi-.009,z),(-w,lo+.009,z)] for z,w,lo,hi in rows],color)
    shell([(-l,.061,.037,.083),(-l+.03,.071,.028,.092),(l-.03,.071,.028,.09),(l,.061,.034,.08)],c)
    if bus:
        box(0,.108,0,.139,.106,.47,c)
        box(0,.122,0,.141,.056,.475,glass)
        for z in range(-5,6):box(0,.122,z*.043,.143,.06,.005,dark)
        box(0,.17,.04,.093,.018,.145,steel)
        box(0,.151,-.24,.09,.014,.003,'ebba54')
        for z in [-.14,.09]:box(.071,.09,z,.004,.124,.054,dark)
    elif truck:
        box(0,.115,-.213,.141,.116,.13,c)
        box(0,.138,-.22,.144,.049,.122,glass)
        box(0,.174,-.199,.139,.037,.095,c)
        if v%3==1:
            for z in [-.07,.065,.2]:barrel(0,.153,z,.063,.14,steel)
        else:
            box(0,.139,.075,.15,.136 if v%3==0 else .093,.398,trim)
            for z in range(20):box(0,.139,-.115+z*.02,.154,.125 if v%3==0 else .084,.004,steel)
            box(0,.136,.275,.006,.081,.005,dark)
    else:
        body=v//8
        rear=[.063,.096,.032][body]
        h=[.138,.153,.128][body]
        shell([(-.087,.065,.077,.097),(-.033,.056,.078,h),(rear,.055,.079,h),(.115,.063,.077,.097)],glass)
        box(0,h,(rear-.033)*.5,.099,.005,rear+.033,c)
        box(0,.111,.024,.12,h-.089,.008,dark)
        for s in [-1,1]:
            for z in [-.048,.046]:box(s*.071,.078,z,.004,.004,.021,steel)
    for side in [-1,1]:
        for z in ([-.212,-.065,.17,.221] if truck else [-.155,.156] if bus else [-.091,.092]):
            barrel(side*.065,.036,z,.029,.024,black,True)
            barrel(side*.078,.036,z,.017,.004,steel,True)
            barrel(side*.081,.036,z,.007,.003,dark,True)
        box(side*.046,.063,-l,.026,.012,.006,'fff3c8')
        box(side*.046,.058,l,.026,.016,.005,'bf3229')
        box(side*.075,.109,-l+.05,.023,.013,.014,c)
    box(0,.058,-l,.057,.023,.006,black)
    for j in range(3):box(0,.051+j*.007,-l-.004,.055,.002,.002,steel)
    box(0,.042,l,.032,.011,.004,'e9d6a0')
    write('%s_%02d'%(kind,v))

for kind,n in [('compact_car',24),('cargo_truck',8),('transit_bus',8)]:
    for i in range(n):vehicle(kind,i)

# Modular district families, each with a distinct site program and facade.
families={
    'res_low':10,'res_mid':10,'res_tower':10,
    'market':10,'bank_branch':10,'goods':13,'electronics':12,
    'wheat':9,'produce':8,'agro_cooperative':8,'solar':8,'substation':7,
    'waterworks':6,'sewage':6,'fire':5,'shelter':5,'hospital':8,'school':7,
    'freight':10,'bus':10,'park':15}
def tree(x,z,h):
    barrel(x,h*.26,z,.018,h*.53,'684937')
    for j in range(3):
        barrel(x,h*(.52+.19*j),z,h*(.3-.07*j),h*.25,['41653e','527a46','6b8a51'][j])
def building(kind,v):
    accent=paint[v%8]
    wall=['d4cdba','af8068','b9bcb5','c6ae95','d5d6d3'][v%5]
    green='779459'
    box(0,.021,0,1.78,.042,1.78,green if kind in ['wheat','produce','park','solar','res_low'] else '9e9e95')
    if kind=='park':
        box(0,.048,0,.22,.014,1.78,'d0be9e')
        box(0,.049,0,1.78,.014,.19,'d0be9e')
        barrel(0,.087,0,.29,.07,trim)
        barrel(0,.125,0,.26,.013,'649fa5')
        barrel(0,.21,0,.034,.17,steel)
        for s in [-1,1]:
            for z in [-.64,-.39,.42,.68]:
                tree(s*(.42+.063*((v+int(z*10))%5)),z,.31+.042*((v+int(z*11))%7))
            for z in [-.53,.53]:
                box(s*.21,.096,z,.102,.037,.235,'985d37')
                box(s*.259,.144,z,.017,.105,.235,'805434')
    elif kind in ['solar','wheat','produce']:
        for j in range(8):
            x=-.76+.17*j
            if kind=='solar':
                for z in range(6):
                    box(x,.115,z*.272-.69,.162,.023,.254,'244967')
                    box(x,.082,z*.272-.69,.035,.078,.12,steel)
                    box(x,.128,z*.272-.69,.002,.006,.254,trim)
            else:
                box(x,.053,0,.155,.025,1.64,'775438')
                for z in range(12):
                    box(x,.094+.012*((v+j+z)%4),z*.135-.75,.11,.093,.121,'dcb963' if kind=='wheat' else '42662e')
        barrel(.673,.285,-.53,.158,.49,steel)
        for y in [.11,.28,.49]:barrel(.673,y,-.53,.164,.018,trim)
        box(.67,.195,.318,.33,.3,.71,wall)
        box(.67,.36,.318,.365,.04,.748,accent)
        box(.67,.153,.68,.184,.21,.018,dark)
    elif kind in ['waterworks','sewage','substation']:
        for s in [-1,1]:
            for z in [-.44,.28]:
                if kind=='substation':
                    box(s*.39,.243,z,.47,.4,.36,steel)
                    for j in range(6):box(s*.39-.195+.077*j,.25,z,.022,.33,.413,dark)
                    for j in range(3):barrel(s*.39-.14+.14*j,.53,z,.027,.19,accent)
                else:
                    barrel(s*.39,.176,z,.326,.27,trim)
                    barrel(s*.39,.315,z,.30,.013,'497d8e' if kind=='waterworks' else '77694d')
                    box(s*.39,.35,z,.653,.04,.048,accent)
                    barrel(s*.39,.376,z,.047,.074,steel)
        box(0,.231,.727,1.59,.11,.096,steel)
    else:
        depot=kind in ['goods','electronics','freight','bus','agro_cooperative','fire']
        floors={'res_tower':8+v%6,'res_mid':4+v%3,'res_low':1+v%2,'hospital':4,'bank_branch':3,'school':2}.get(kind,1)
        step=.41 if depot else .235
        w=1.18+.075*(v%4)
        d=.87+.075*((v//2)%4)
        height=step*floors
        for j in range(floors):
            y=.05+j*step
            box(0,y+step*.5,-.107,w,step,d,wall)
            box(0,y+step,-.107,w+.064,.033,d+.063,trim)
            for s in [-1,1]:
                z=-.107+s*(d*.5+.006)
                if depot:
                    for x in [-.39,0,.39]:
                        box(x,y+.149,z,.315,.298,.019,dark)
                        for stripe in range(5):box(x,y+.04+stripe*.047,z+s*.011,.29,.042,.009,steel)
                else:
                    box(0,y+.125,z,w-.07,.122,.019,glass)
                    for n in range(7):box((n-3)*(w-.07)/6,y+.125,z+s*.015,.019,.164,.024,accent if n%3==0 else trim)
                    if j>0 and kind.startswith('res'):
                        for n in [-1,1]:
                            x=n*w*.262
                            box(x,y,z+s*.06,w*.38,.026,.17,trim)
                            box(x,y+.074,z+s*.135,w*.38,.015,.014,steel)
                            for a in [-1,0,1]:box(x+a*w*.18,y+.038,z+s*.135,.011,.074,.014,steel)
                for n in range(4):box(s*w*.5,y+.127,-.107+d*(n-1.5)*.235,.024,.121,d*.17,glass)
        if kind=='res_low':
            loft([[(-w*.54,height+.05,z),(w*.54,height+.05,z),(0,height+.266,z)] for z in [-.107-d*.55,-.107+d*.55]],accent)
            box(-.32,height+.182,-.28,.094,.335,.089,'805743')
        else:
            for j in range(2+v%3):
                x=-.415+.226*j
                box(x,height+.125,-.28,.175,.108,.219,steel)
                barrel(x,height+.183,-.28,.062,.015,dark)
            box(.38,height+.155,.102,.272,.183,.249,wall)
        if not depot:
            box(0,.165,d*.5-.08,.24,.243,.045,glass)
            box(0,.298,d*.5+.021,.46,.037,.245,accent)
            for s in [-1,1]:box(s*.209,.169,d*.5+.123,.024,.25,.024,steel)
            if kind=='hospital':
                box(0,height+.075,d*.5-.068,.236,.074,.024,'c53635')
                box(0,height+.075,d*.5-.068,.074,.236,.024,'c53635')
        for s in [-1,1]:
            if depot:
                for n in range(4):box(s*(.1+.19*n),.048,.626,.012,.009,.32,trim)
            else:tree(s*.706,.599,.401+.04*(v%4))
    write('%s_%02d'%(kind,v))

assert sum(families.values())==187
for name,count in families.items():
    for index in range(count):building(name,index)
Path('game/scripts/district_models.gd').write_text('''# Generated by scripts/generate_districts.py
extends RefCounted
const COUNTS='''+json.dumps(dict(families,compact_car=24,cargo_truck=8,transit_bus=8),indent=2)+'''

static func instance(id:String,serial:int)->Node3D:
	var path="res://assets/districts/%s_%02d.glb"%[id,posmod(serial,COUNTS[id])]
	var model=load(path).instantiate()
	model.set_meta("model_id",id)
	return model
''')
