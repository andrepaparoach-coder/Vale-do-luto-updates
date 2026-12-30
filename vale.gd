extends Node3D
var mapa=preload("res://aldeia.gd").new()
var b=preload("res://turnos.gd").new()
var cam=Camera3D.new()
var grupo=[]
var t=0.
var fase="livre"
var alvo=3
var partida=Vector3(-4.7,0,1.6)
var origem
var giro=0.
var tempo=0.
var inicial=[]
var destino=[Vector3(-2.75,0,.25),Vector3(-4.49,0,-1.63),Vector3(-4.17,0,2.18),Vector3(4.02,0,-1.28),Vector3(2.63,0,1.94)]
var demo="demo" in OS.get_cmdline_user_args()
var perda="perda" in OS.get_cmdline_user_args()
var acao=0
var vida_anterior=[]
var fila_visual=[]
var rodada_visual=1
var ganhou=false
var texto=""
var u
func _ready():
 add_child(mapa)
 add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.current=true
 for i in 5:
  var a=preload("res://ator.gd").new()
  add_child(a)
  a.montar(i)
  a.position=partida+[Vector3.ZERO,Vector3(-1.52,0,.42),Vector3(-.38,0,1.6)][i] if i<3 else Vector3.ZERO
  a.lado=1 if i<3 else -1
  grupo.append(a)
 origem=partida
 var borda=ColorRect.new()
 borda.material=ShaderMaterial.new()
 borda.material.shader=preload("res://borda.gdshader")
 borda.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(borda)
 borda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 u=preload("res://painel.gd").new()
 u.g=self
 add_child(u)
 u.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 u.mouse_filter=Control.MOUSE_FILTER_IGNORE
 camera()
func camera():
 var rotacao=smoothstep(0.,1.,giro)
 var foco=grupo[0].position.lerp(Vector3(0,.67,0),rotacao) if fase=="livre" else origem.lerp(Vector3(0,.67,0),rotacao)
 foco+=Vector3(.84,1.1,-1.1)*(1.-rotacao)
 cam.size=lerpf(11.7,9.65,rotacao)
 cam.rotation_degrees=Vector3(lerpf(-44.,-30.,rotacao),lerpf(-39.,0.,rotacao),0)
 cam.position=foco+cam.basis.z*17.
 mapa.atualizar_espelho(cam)
var ultimo=Vector3.ZERO
var fim_demo=0.
var duracao=1.85
func livre(p):
 if p.z>2.8 and abs(p.x)>4.92: return false
 if p.x< -9 or p.x>9 or p.z>6.5 or p.z< -15: return false
 if p.z< -3.55 and p.z> -10.65: return abs(p.x+2)<1.12
 if p.z<= -10.65: return abs(p.x+2)<1.9 or (p.z> -11.2 and abs(p.x+2)<5)
 if p.z< -1.35 and (p.x< -4.35 or p.x>4.25): return false
 if abs(p.x)>5.15 and p.z>2.48: return false
 if abs(p.x)>8.2 and p.z<3: return false
 return true
func explorar(d):
 var v=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 v+=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 var dir=Vector3(v.x,0,v.y).limit_length().rotated(Vector3.UP,deg_to_rad(-39))
 var h=grupo[0]
 if demo or perda:
  dir=Vector3.ZERO
  if t>2.3: dir=h.position.direction_to(Vector3(1,0,.1))
  if ganhou:
   dir=h.position.direction_to(Vector3(-2,0,-13))
   if h.position.z< -12: dir=Vector3.ZERO
 ultimo=ultimo.move_toward(dir*3.45,d*17)
 for passo in [Vector3(ultimo.x,0,0),Vector3(0,0,ultimo.z)]:
  if livre(h.position+passo*d): h.position+=passo*d
 if abs(ultimo.dot(cam.basis.x))>.1: h.lado=sign(ultimo.dot(cam.basis.x))
 for i in [1,2]:
  var offset=[Vector3.ZERO,Vector3(-1.52,0,.42),Vector3(-.38,0,1.6)][i]
  if h.position.z< -2.4: offset=Vector3(0,0,i*1.47)
  if h.position.z> -3 and h.position.z< -2.4 and abs(h.position.x+2)>1.25: offset=Vector3(-1.4*i,0,1.2)
  var ponto=h.position+offset
  if not livre(ponto):
   ponto=h.position+Vector3(.3 if i==1 else -.3,0,1.35*i)
   if not livre(ponto): ponto=h.position-Vector3(0,0,1.26*i)
  grupo[i].position=grupo[i].position.move_toward(ponto,d*4.6)
  grupo[i].lado=h.lado
 if ganhou: return
 grupo[3].position=Vector3(1.57+sin(t*.94)*1.38,0,-.87)
 grupo[4].position=Vector3(.38+cos(t*1.24),0,1.1+sin(t*1.24)*.5)
 for i in [3,4]:
  if h.position.distance_to(grupo[i].position)<2.42:
   origem=h.position
   inicial=grupo.map(func(a):return a.position)
   fase="entrada"
   ultimo=Vector3.ZERO
   print("Encontro ",origem)
   break
func _process(d):
 t+=d
 tempo+=d
 var antes=grupo.map(func(a):return a.position)
 mapa.clima(t,grupo[0].position)
 match fase:
  "livre": explorar(d)
  "entrada","volta":
   giro=clampf(giro+d/duracao*(1 if fase=="entrada" else -1),0.,1.)
   var k=smoothstep(0.,1.,giro)
   for i in 5:
    grupo[i].position=inicial[i].lerp(destino[i],k)
    grupo[i].lado=1 if i<3 else -1
   if giro==1. and fase=="entrada":
    fase="turno"
    tempo=0.
    print("Combate")
   if giro==0. and fase=="volta":
    assert(grupo[0].position.distance_to(origem)<.001)
    print("Retorno ",grupo[0].position)
    ganhou=true
    fase="livre"
    fim_demo=t+5.8
  "turno":
   if b.vez()>=3 and tempo>.56: executar(0)
   elif (demo or perda) and tempo>1.12:
    if perda: executar(2)
    else:
     if acao==0: selecionar()
     executar(1 if b.mp[b.vez()]>=10 else 0)
     acao+=1
  "vitoria":
   if tempo>1.75: fase="volta"
  "derrota":
   if perda and tempo>1.: get_tree().quit()
 camera()
 for i in 5:
  if i<3 and fase=="livre": mapa.pisar(i,grupo[i].position)
  grupo[i].animar(cam,t+i,antes[i].distance_to(grupo[i].position)>.0005)
 if u: u.queue_redraw()
 if "fotos" in OS.get_cmdline_user_args() and Engine.get_process_frames() in [5,33,62,65,111,115,180,188]: foto(Engine.get_process_frames())
 if demo and ganhou and t>fim_demo:
  assert(grupo[0].position.z< -10.65)
  print("Ponte ",grupo[0].position)
  print("Fim ",t)
  get_tree().quit()
 if (demo or perda) and t>480.: get_tree().quit(2)
func selecionar():
 if b.hp[7-alvo]>0: alvo=7-alvo
func _unhandled_input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_R:
   get_tree().reload_current_scene()
   return
  if e.keycode==KEY_F3:
   var m=preload("res://oficina/medidor.gd").new()
   add_child(m)
   print(await m.medir(240))
   m.queue_free()
  if fase=="turno" and b.vez()<3:
   if e.keycode==KEY_TAB: selecionar()
   if e.keycode>=KEY_1 and e.keycode<=KEY_4: executar(e.keycode-KEY_1)
 if e is InputEventMouseButton and e.pressed and e.button_index==1 and fase=="turno" and b.vez()<3:
  for i in [3,4]:
   if b.hp[i]>0 and e.position.distance_to(cam.unproject_position(grupo[i].position)-Vector2(0,56))<88: alvo=i
  for j in 4:
   if u.botao(j).has_point(e.position): executar(j)
func executar(tipo):
 var i=b.vez()
 var a=grupo[i]
 var j=alvo
 if i>=3:
  j=(b.rodada+i)%3
  while b.hp[j]<=0: j=(j+1)%3
 fila_visual=b.fila.duplicate()
 rodada_visual=b.rodada
 vida_anterior=b.hp.duplicate()
 var r=b.agir(tipo,j)
 if r.is_empty():
  vida_anterior.clear()
  texto="Sem mana" if tipo==1 else "Vida cheia ou sem poções"
  return
 fase="acao"
 j=r.alvo
 texto=b.NOMES[i]+"   ·   "+([["Espada","Flecha","Pulso","Garras","Mordida"][i],b.PODER[mini(i,2)],"Guarda","Poção"][tipo])
 print("%.2f "%t,texto," ",b.hp)
 var vitima=grupo[j]
 var inicio=a.position
 var fim=vitima.position
 var perto=i==0 or i>=3
 var gelo=r.gelo
 var cor=Color("64dfff") if gelo or i==2 else Color("ffb15d")
 if tipo>=2: cor=Color("90ffbd")
 var luz=OmniLight3D.new()
 luz.position=inicio+Vector3(.43*a.lado,1,0)
 luz.light_color=cor
 luz.light_energy=0
 luz.omni_range=4.6
 add_child(luz)
 var aura=mapa.halo(luz.position,cor,2.1 if gelo else 1.24)
 aura.reparent(luz)
 aura.position=Vector3.ZERO
 var tw=create_tween().set_parallel()
 tw.tween_property(luz,"light_energy",4. if not perto else 1.,.41)
 tw.tween_property(a,"golpe",-.49,.35)
 if gelo: faiscas(luz.position,cor,17,false)
 await tw.finished
 tw=create_tween().set_parallel()
 tw.tween_property(a,"golpe",.94,.24)
 if perto and tipo<2:
  tw.tween_property(a,"position",fim+Vector3(-a.lado*.94,0,0),.38).set_trans(Tween.TRANS_QUART)
 elif tipo<2:
  var bola=cristal(luz.position,cor,Vector3(.47,.095,.095))
  tw.tween_property(bola,"position",fim+Vector3.UP,.49)
  tw.tween_property(luz,"position",fim+Vector3.UP,.49)
  for k in 15:
   tw.tween_callback(rastro.bind(bola,cor)).set_delay(k*.032)
  tw.chain().tween_callback(bola.queue_free)
 await tw.finished
 luz.position=fim+Vector3.UP
 luz.light_energy=14 if gelo else 4
 faiscas(luz.position,cor,42 if gelo else 15,gelo)
 if gelo:
  gelo_arco(inicio+Vector3.UP,fim+Vector3.UP)
  for k in 11:
   var estaca=cristal(fim+Vector3(randf_range(-1.,1.),.1,randf_range(-.45,.6)),cor,Vector3.ONE*.01)
   estaca.mesh=CylinderMesh.new()
   estaca.mesh.top_radius=0.
   estaca.mesh.bottom_radius=.72
   estaca.mesh.radial_segments=5
   estaca.mesh.height=1.65
   estaca.material_override.albedo_color=cor.lerp(Color.WHITE,randf()*.7)
   estaca.rotation.z=randf_range(-.95,.88)
   var anim=create_tween()
   anim.tween_property(estaca,"scale",Vector3(.21,randf_range(.65,1.7),.19),.23)
   anim.tween_property(estaca,"scale",Vector3.ONE*.001,.52).set_delay(.29)
   anim.tween_callback(estaca.queue_free)
 if r.dano>0:
  vitima.dor=1.
  vitima.position.x+=.28*a.lado
 vitima.mat.set_shader_parameter("brilho",Vector3(cor.r,cor.g,cor.b))
 vida_anterior.clear()
 u.dano(j,r.dano)
 tw=create_tween().set_parallel()
 tw.tween_property(vitima,"dor",0.,.46)
 tw.tween_property(vitima,"position",fim,.37)
 tw.tween_property(a,"golpe",0.,.39)
 if i!=j: tw.tween_property(a,"position",inicio,.48).set_delay(.1)
 tw.tween_property(luz,"light_energy",0.,.86)
 tw.tween_method(func(v):vitima.mat.set_shader_parameter("brilho",v),Vector3(cor.r,cor.g,cor.b),Vector3.ZERO,.55)
 await tw.finished
 luz.queue_free()
 if b.hp[j]==0: vitima.hide()
 if b.hp[alvo]<=0: selecionar()
 tempo=0.
 texto=""
 fase=["turno","vitoria","derrota"][b.fim()]
 if b.fim(): print(fase," ",t)
func cristal(p,c,s):
 var m=StandardMaterial3D.new()
 m.shading_mode=0
 m.albedo_color=c
 var o=mapa.obj(mapa.rocha,p,s,m)
 o.cast_shadow=0
 return o
func rastro(bola,c):
 var o=cristal(bola.position,c,Vector3.ONE*randf_range(.08,.23))
 var tw=create_tween()
 tw.tween_property(o,"scale",Vector3.ONE*.002,.29)
 tw.tween_callback(o.queue_free)
func faiscas(p,c,n,g):
 for k in n:
  var o=cristal(p,c.lerp(Color.WHITE,randf()),Vector3(.052,.17,.049))
  o.rotation.z=randf()*PI
  var tw=create_tween().set_parallel()
  tw.tween_property(o,"position",p+Vector3(randf_range(-1.45,1.45),randf_range(-1.,1.58),randf_range(-.9,.9))*(1.42 if g else .72),.53).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
  tw.tween_property(o,"scale",Vector3.ONE*.001,.57)
  tw.chain().tween_callback(o.queue_free)
func foto(n):
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_png("user://vale_%d.png"%n)
func gelo_arco(p,q):
 for j in 4:
  var anterior=p
  for k in range(1,29):
   var f=k/28.
   var proximo=p.lerp(q,f)+Vector3(0,sin(f*22.+j*2.)*(.08+j*.067)+randf_range(-.11,.11),cos(f*14.+j)*.26)*sin(PI*f)
   var seg=cristal((anterior+proximo)*.5,Color("cafaff") if j%2==0 else Color("58cfff"),Vector3.ONE)
   seg.look_at(proximo)
   seg.scale=Vector3(.038,.038,proximo.distance_to(anterior)*1.3)
   var tw=create_tween()
   tw.tween_property(seg,"scale",Vector3(.001,.001,seg.scale.z),.31).set_delay(j*.085)
   tw.tween_callback(seg.queue_free)
   anterior=proximo
