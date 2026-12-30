extends Control
var g
var ouro=Color("e9c68b")
var claro=Color("fff1d4")
var preto=Color("10151af1")
var fonte=ThemeDB.fallback_font
var atlas=preload("res://arte/herois.webp")
var hit=-1
var valor=""
var instante=0.
func dano(i,n):
 hit=i
 instante=g.t
 valor=str(-n) if n>0 else ("+"+str(-n) if n<0 else "Guarda")
func txt(x,y,s,tam=16,c=Color.WHITE,w=0):
 var p=Vector2(x,y)
 var a=HORIZONTAL_ALIGNMENT_CENTER if w else HORIZONTAL_ALIGNMENT_LEFT
 draw_string_outline(fonte,p,s,a,w,tam,4,Color("100e0dc0"))
 draw_string(fonte,p,s,a,w,tam,c)
func painel(r,borda=Color("907653")):
 draw_rect(r,preto)
 draw_rect(r,borda,false,1)
 for p in [r.position,r.end]: draw_rect(Rect2(p-Vector2(2,2),Vector2(4,4)),ouro)
func botao(i): return Rect2(505+i*187,642,178,55)
func barra(x,y,v,total,cor,l):
 draw_rect(Rect2(x-1,y-1,l+2,8),Color("110f0e"))
 draw_rect(Rect2(x,y,l,6),Color("382f29"))
 draw_rect(Rect2(x,y,float(v)*l/total,6),Color(cor))
func _draw():
 var b=g.b
 var hp=b.hp if g.vida_anterior.is_empty() else g.vida_anterior
 var fase=g.fase
 var luta=fase in ["turno","acao"]
 for i in 3:
  if not luta and i>0: break
  var x=19+i*157
  var y=626 if luta else 19
  painel(Rect2(x,y,151,75),ouro if b.vez()==i else Color("70614c"))
  var p=[Vector2(233,47),Vector2(734,55),Vector2(1208,56)][i]
  draw_texture_rect_region(atlas,Rect2(x+5,y+5,51,65),Rect2(p,Vector2(115,147)))
  txt(x+59,y+20,b.NOMES[i],14,claro)
  barra(x+61,y+29,hp[i],b.MAXIMO[i],"bb4435",80)
  barra(x+61,y+40,b.mp[i],20,"498eca",80)
  txt(x+60,y+64,"%d PV  %d PM"%[hp[i],b.mp[i]],12)
 if fase=="livre":
  painel(Rect2(923,22,334,64))
  txt(923,48,"V A L E   D O   L U T O",17,ouro,334)
  txt(923,72,("Margem alcançada" if g.grupo[0].position.z< -10.65 else "Atravesse a ponte") if g.ganhou else "Enfrente a patrulha junto ao rio",15,claro,334)
  txt(0,691,"W A S D    /    Setas     ·     Explorar                       R     ·     Reiniciar",15,claro,1280)
 if luta:
  var fila=[]
  var ordem=g.fila_visual if fase=="acao" else b.fila
  for k in ordem: fila.append(b.NOMES[k])
  painel(Rect2(292,17,696,62))
  txt(292,40,"RODADA   %d"%(g.rodada_visual if fase=="acao" else b.rodada),14,ouro,696)
  txt(292,65,"      ›      ".join(fila),17,claro,696)
  for i in 5:
   if hp[i]<=0: continue
   var p=g.cam.unproject_position(g.grupo[i].position)
   var cor=ouro if i<3 else Color("ff735b")
   if i==g.alvo or (i==b.vez() and fase=="turno"):
    var pts=PackedVector2Array()
    for j in 49: pts.append(p+Vector2(cos(j*PI/24)*46,sin(j*PI/24)*15))
    draw_polyline(pts,cor,2,true)
   if i>=3:
    var y=p.y-g.grupo[i].altura*75-18
    barra(p.x-39,y,hp[i],b.MAXIMO[i],"be4434",78)
    txt(p.x-64,y-7,b.NOMES[i]+"  "+str(hp[i]),14,claro,128)
   elif b.guarda[i]: txt(p.x-44,p.y+29,"Guarda",14,ouro,88)
  var ativo=fase=="turno" and b.vez()<3 and b.vez()>=0
  var i=clampi(b.vez(),0,2)
  for k in 4:
   var r=botao(k)
   painel(r,ouro if ativo and r.has_point(get_local_mouse_position()) else Color("75644d"))
   txt(r.position.x,665,["1   Atacar","2   "+b.PODER[i],"3   Defender","4   Poção"][k],16,claro if ativo else Color.GRAY,178)
   txt(r.position.x,687,["Sem custo","10 PM","+5 PM","Cura 45  ·  ×"+str(b.pocoes)][k],13,ouro,178)
  txt(0,606,g.texto if g.texto else ("Vez de "+b.NOMES[i]+"    ·    Tab ou clique para escolher o alvo" if ativo else "Turno inimigo"),18,claro,1280)
  if hit>=0 and g.t-instante<.84:
   var pos=g.cam.unproject_position(g.grupo[hit].position)
   txt(pos.x-70,pos.y-100-64*(g.t-instante),valor,29,ouro,140)
 if fase in ["vitoria","derrota"]:
  painel(Rect2(425,240,430,103))
  txt(425,285,"V I T Ó R I A" if fase=="vitoria" else "D E R R O T A",29,ouro,430)
  txt(425,320,"A passagem está livre" if fase=="vitoria" else "Pressione R para tentar de novo",17,claro,430)
