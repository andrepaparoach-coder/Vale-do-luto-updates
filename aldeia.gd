extends Node3D
var espelho=SubViewport.new()
var reflexo=Camera3D.new()
var mats={}
var pecas={}
var lotes={}
var chamas=[]
var raios=[]
var cubo=BoxMesh.new()
var rocha=SphereMesh.new()
func tinta(c,t=1):
 var id=str(c,t)
 if not mats.has(id):
  var m=ShaderMaterial.new()
  m.shader=preload("res://solo.gdshader")
  m.set_shader_parameter("tinta",Color(c))
  m.set_shader_parameter("tipo",t)
  if t==0 or t==3:
   m.set_shader_parameter("espelho",espelho.get_texture())
  mats[id]=m
 return mats[id]
func obj(mesh,p,s,mat):
 var m=MeshInstance3D.new()
 m.mesh=mesh
 m.position=p
 m.scale=s
 m.material_override=mat
 add_child(m)
 return m
func lote(mesh,p,s,mat,r=Vector3.ZERO):
 var key=[mesh,mat]
 if not lotes.has(key): lotes[key]=[]
 lotes[key].append(Transform3D(Basis.from_euler(r).scaled_local(s),p))
func caixa(p,s,c,r=Vector3.ZERO):
 lote(cubo,p,s,tinta(c),r)
func finalizar():
 for k in lotes:
  var b=MultiMeshInstance3D.new()
  var m=MultiMesh.new()
  m.transform_format=MultiMesh.TRANSFORM_3D
  m.mesh=k[0]
  m.instance_count=lotes[k].size()
  for i in m.instance_count: m.set_instance_transform(i,lotes[k][i])
  b.multimesh=m
  if k[0]==rocha or k[0]==pecas.tufo_c: b.cast_shadow=0
  b.material_override=k[1]
  if k[0]!=rocha and k[0]!=pecas.tufo_c: b.layers=2
  add_child(b)
 lotes.clear()
func casa(x,z):
 var o=Vector3(x,0,z)
 var madeira="50382b"
 var pedra="817969"
 for i in [-1,1]:
  lote(pecas.muro_quebrado,o+Vector3(2*i,0,-1),Vector3(1.5,1,1),tinta(pedra),Vector3(0,PI/2,0))
  caixa(o+Vector3(i*1.39,1.37,.52),Vector3(1.5,2.7,.32),"a28a6d")
  for j in [.68,2.08]:
   caixa(o+Vector3(i*j,1.48,.76),Vector3(.17,3,.22),madeira)
  caixa(o+Vector3(i*1.36,1.61,.71),Vector3(.83,1,.1),"201d1b")
  for j in [-.23,0,.23]:
   caixa(o+Vector3(i*1.36+j,1.61,.8),Vector3(.061,1,.08),madeira)
  for j in 5:
   caixa(o+Vector3(i*1.36,.14+j*.22,.78),Vector3(1.24,.21,.27),pedra)
  for j in 7:
   var h=(j+.5)*.31
   caixa(o+Vector3(i*h,2.77+(2.2-h)*.45,.52),Vector3(.31,(2.2-h)*.9,.25),"987c60")
  for j in [-3,-1,.95]:
   caixa(o+Vector3(i*1.15,3.72,j),Vector3(3.46,.2,.21),madeira,Vector3(0,0,-i*.73))
  for j in 10:
   for k in 12:
    if (j-5.0)**2+(k-7.0)**2<randf_range(4,16) or randf()<.08: continue
    caixa(o+Vector3(i*(.12+j*.25),4.83-j*.225,k*.36-3.15+(j%2)*.13),Vector3(.43,.095,.35),["45434a","545258","3b3c42"].pick_random(),Vector3(0,0,-i*.56))
 caixa(o+Vector3(0,1.45,-1.3),Vector3(4,2.9,2.9),"302925")
 caixa(o+Vector3(0,2.8,.81),Vector3(4.5,.24,.27),madeira)
 caixa(o+Vector3(0,3.7,.81),Vector3(.2,2,.22),madeira)
 chamine(o,pedra)
 lote(pecas.entulho,o+Vector3(-1,0,1.3),Vector3.ONE,tinta(pedra))
func chamine(o,c):
 for j in 14: caixa(o+Vector3(1.49,j*.375,-2),Vector3(.65,.36,.72),c)
func halo(p,cor,l):
 var q=QuadMesh.new()
 q.size=Vector2.ONE*l
 var m=ShaderMaterial.new()
 m.shader=preload("res://aura.gdshader")
 m.set_shader_parameter("cor",Vector3(cor.r,cor.g,cor.b))
 var o=obj(q,p,Vector3.ONE,m)
 o.cast_shadow=0
 return o
func lamp(x,z):
 caixa(Vector3(x,1,z),Vector3(.13,2,.13),"452e1d")
 for y in [1.8,2.29]: caixa(Vector3(x,y,z),Vector3(.41,.105,.41),"38291e")
 var m=StandardMaterial3D.new()
 m.shading_mode=0
 m.albedo_color=Color("ffdc87")
 obj(cubo,Vector3(x,2.06,z),Vector3(.24,.44,.24),m).layers=2
 var l=OmniLight3D.new()
 l.position=Vector3(x,1.91,z+.21)
 l.light_color=Color("ff9d43")
 l.omni_range=4.6
 add_child(l)
 chamas.append(l)
 halo(Vector3(x,2.06,z+.18),Color("ff8125"),2.29)
func _ready():
 espelho.size=Vector2i(512,288)
 espelho.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 add_child(espelho)
 reflexo.cull_mask=2
 reflexo.projection=Camera3D.PROJECTION_ORTHOGONAL
 espelho.add_child(reflexo)
 seed(789)
 rocha.radial_segments=7
 rocha.rings=3
 for file in ["ruinas","arvore0","capim"]:
  var n=load("res://arte/"+file+".glb").instantiate()
  for m in n.find_children("*","MeshInstance3D"): pecas[str(m.name)]=m.mesh
  n.free()
 var e=Environment.new()
 e.background_mode=Environment.BG_COLOR
 e.background_color=Color("8196a0")
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color("899db6")
 e.ambient_light_energy=.39
 e.fog_enabled=true
 e.fog_light_color=Color("637d88")
 e.fog_density=.010
 var we=WorldEnvironment.new()
 we.environment=e
 add_child(we)
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-39,-44,0)
 sun.light_color=Color("bed9ec")
 sun.light_energy=.78
 sun.shadow_enabled=true
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 sun.directional_shadow_max_distance=40
 sun.shadow_blur=1
 add_child(sun)
 for z in [11,-25]:
  obj(cubo,Vector3(0,-.62,z),Vector3(60,1.2,30),tinta("ffffff",0))
 obj(cubo,Vector3(0,-1.21,-7),Vector3(60,.2,7),tinta("ffffff",3))
 for j in 14:
  for k in 6:
   caixa(Vector3(-3.25+.5*k,-.15,-10.25+j*.5),Vector3(.481,.32,.481),"867e72")
 for i in [-1,1]:
  for j in 12:
   var z=-10.3+j*.6
   for h in 3:
    caixa(Vector3(-2+i*1.52,.11+h*.219,z),Vector3(.37,.211,.563),"726f69")
   caixa(Vector3(-2+i*1.52,.7,z),Vector3(.44,.1,.594),"988d79")
   for k in 4:
    if abs(z+7)>1.95-.23*k*k: caixa(Vector3(-2+i*1.34,-1.1+k*.28,z),Vector3(.63,.27,.59),"625f58")
  lamp(-2+i*1.65,-3.65)
  lamp(-2+i*1.65,-10.48)
 for p in [Vector2(-7,-3.3),Vector2(8,-3.7),Vector2(-6,-13),Vector2(3,-12),Vector2(9,-15),Vector2(-1,-19),Vector2(-12,1),Vector2(13,1)]:
  casa(p.x,p.y)
 for x in [-6,6]:
  lamp(x*1.22,3.36)
  for j in 4:
   lote(pecas.muro_baixo,Vector3(x+sign(x)*j*1.9,0,3.7),Vector3.ONE,tinta("797468"))
 for j in 2800:
  var x=randf_range(-16,16)
  var z=randf_range(-18,10)
  if z< -4 and z> -10:
   if abs(z+7)>2.35 and abs(x+2)>1.9:
    lote(rocha,Vector3(x,-.71,z),Vector3(randf_range(.4,1.6),randf_range(.5,1.5),1),tinta("565754"))
   continue
  if minf(abs(x+2),abs(z+.52*x))<randf_range(1.,2.4):
   lote(rocha,Vector3(x,-.047,z),Vector3(randf_range(.21,.71),randf_range(.07,.17),randf_range(.15,.43)),tinta(["756b5d","897d69","5f5d56"].pick_random()),Vector3(0,randf(),0))
  elif abs(x)>4 or z< -2.7 or z>2.8:
   lote(pecas.tufo_c,Vector3(x,0,z),Vector3.ONE*randf_range(.5,1.75),tinta(["69602f","585932","454726"].pick_random(),2),Vector3(0,randf()*6,0))
 for j in 16:
  var x=randf_range(-18,18)
  var z=randf_range(-24,-15)
  if j<8:
   x=[-10,-8,5,10,-12,10,5,-11][j]
   z=[2,-3,-3,1,6,6,-11,-11][j]
  var s=randf_range(.7,1.42)
  var r=Vector3(0,randf()*6,0)
  lote(pecas.arvore0_tronco,Vector3(x,0,z),Vector3.ONE*s,tinta("423831",4),r)
 # Cruzes de pedra e lápides inclinadas junto às ruínas.
 for p in [Vector3(-6,0,-1),Vector3(-5.2,0,-1.4),Vector3(3,0,-3),Vector3(4,0,-3.5),Vector3(-8,0,3)]:
  var r=Vector3(0,.38,.14*sin(p.x))
  caixa(p+Vector3.UP*.24,Vector3(.62,.5,.33),"676766",r)
  caixa(p+Vector3.UP*.88,Vector3(.15,.94,.18),"89847c",r)
  caixa(p+Vector3.UP*1.07,Vector3(.64,.15,.18),"89847c",r)
 for j in 18:
  var m=ShaderMaterial.new()
  m.shader=preload("res://nevoa.gdshader")
  var q=obj(QuadMesh.new(),Vector3(randf_range(-10,10),randf_range(.25,1.6),randf_range(-14,2)),Vector3(15,3,1),m)
  q.cast_shadow=0
 for x in [-7.1,-5.4,-4.8,2.5,4.,6.3,7.4]:
  var m=ShaderMaterial.new()
  m.shader=preload("res://oficina/raios.gdshader")
  m.set_shader_parameter("astro",Vector3(.61,.76,-.23))
  m.set_shader_parameter("cor",Vector3(1,.87,.64))
  m.set_shader_parameter("forca",.38)
  var q=obj(QuadMesh.new(),Vector3(x,7,-2),Vector3.ONE,m)
  q.extra_cull_margin=14
  q.cast_shadow=0
  raios.append(m)
 clareira()
 finalizar()
func clima(t,p):
 for marca in marcas:
  var mat=marca.material_override
  var idade=mat.get_shader_parameter("idade")+get_process_delta_time()
  mat.set_shader_parameter("idade",idade)
  marca.visible=idade<23.
 for l in chamas: l.light_energy=2.4+.23*sin(t*11+l.position.x)+.19*sin(t*17)
 for m in raios: m.set_shader_parameter("jogador",p)

func atualizar_espelho(cam):
 # Reflete a câmera ortográfica em y=0. O shader corrige a altura do rio.
 reflexo.size=cam.size
 reflexo.rotation=Vector3(-cam.rotation.x,cam.rotation.y,0)
 reflexo.position=cam.position*Vector3(1,-1,1)

var ultimas={}
var passos=[1,-1,1]
var marcas=[]
var indice=0
func pisar(i,p):
 if not ultimas.has(i):
  ultimas[i]=p
  return
 var rumo=p-ultimas[i]
 if rumo.length()<.49: return
 ultimas[i]=p
 if rumo.length()>1.6: return
 var marca
 if marcas.size()<60:
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://pegada.gdshader")
  marca=obj(PlaneMesh.new(),p,Vector3(.088,1,.176),mat)
  marca.cast_shadow=0
  marcas.append(marca)
 else:
  marca=marcas[indice]
  indice=(indice+1)%marcas.size()
 passos[i]*=-1
 marca.visible=true
 marca.position=p+rumo.normalized().cross(Vector3.UP)*.116*passos[i]
 marca.position.y=.026 if p.z< -4 and p.z> -10 else -.009
 marca.rotation.y=atan2(rumo.x,rumo.z)
 marca.material_override.set_shader_parameter("idade",0.)

func clareira():
 var luz=SpotLight3D.new()
 luz.position=Vector3(1,8,-1)
 luz.rotation_degrees.x=-90
 luz.spot_range=13
 luz.spot_angle=43
 luz.spot_angle_attenuation=1.6
 luz.light_color=Color("ffe1ac")
 luz.light_energy=10.
 luz.spot_attenuation=.62
 add_child(luz)
 # Folhas caídas e afloramentos nas margens da clareira.
 var folha=SphereMesh.new()
 folha.radial_segments=5
 folha.rings=2
 for j in 1350:
  var x=randf_range(-9,9)
  var z=randf_range(-3.95,6)
  if abs(z)<2.4 and abs(x)<5 and randf()<.82: continue
  lote(folha,Vector3(x,-.009,z),Vector3(.075,.019,.17)*randf_range(.5,1.3),tinta(["884932","9b6b3b","59412d","594f2c"].pick_random()),Vector3(.07,randf()*6.,.11))
 for centro in [Vector3(5.3,0,-3.5),Vector3(-6,0,4.6),Vector3(6,0,4.8),Vector3(1.6,0,-4.25)]:
  for j in 14:
   var p=centro+Vector3(randf_range(-1.,1.),-.16,randf_range(-.44,.44))
   lote(rocha,p,Vector3(1,.91,.85)*randf_range(.45,1.65),tinta("535847"),Vector3(randf(),randf(),randf()))
 # Barris de aduelas com aros de ferro ao lado das casas.
 var aro=CylinderMesh.new()
 aro.height=.045
 aro.top_radius=.406
 aro.bottom_radius=.406
 aro.radial_segments=18
 var tampa=CylinderMesh.new()
 tampa.height=.048
 tampa.top_radius=.36
 tampa.bottom_radius=.36
 for p in [Vector3(-4.85,0,-2.5),Vector3(-5.78,0,-2.1),Vector3(5.98,0,-2.4),Vector3(6.85,0,-2.1),Vector3(5.65,0,-2.96)]:
  for j in 18:
   var ang=j*TAU/18.
   var radial=Vector3(sin(ang),0,cos(ang))
   caixa(p+Vector3.UP*.51+radial*.365,Vector3(.125,1.02,.062),["543924","68482d","795436"].pick_random(),Vector3(0,ang,0))
  for y in [.11,.3,.78,.95]:
   lote(aro,p+Vector3.UP*y,Vector3.ONE,tinta("343133"))
  lote(tampa,p+Vector3.UP*.98,Vector3.ONE,tinta("62472e"))
