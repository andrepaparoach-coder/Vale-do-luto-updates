extends SceneTree
func tecla(k,pressionar=true):
 var evento=InputEventKey.new()
 evento.keycode=k
 evento.pressed=pressionar
 Input.parse_input_event(evento)
 Input.flush_buffered_events()
func clicar(p):
 for estado in [true,false]:
  var e=InputEventMouseButton.new()
  e.position=p
  e.pressed=estado
  e.button_index=MOUSE_BUTTON_LEFT
  root.push_input(e,true)
func _initialize():
 rodar.call_deferred()
func rodar():
 change_scene_to_file("res://vale.tscn")
 await scene_changed
 var jogo=current_scene
 tecla(KEY_W)
 tecla(KEY_D)
 for i in 200:
  await process_frame
  if jogo.fase!="livre": break
 tecla(KEY_W,false)
 tecla(KEY_D,false)
 assert(jogo.fase=="entrada","W+D não disparou o encontro")
 while jogo.fase!="turno": await process_frame
 var origem=jogo.grupo[0].position
 var cam=jogo.cam
 var tamanho=cam.unproject_position(origem).distance_to(cam.unproject_position(origem+cam.basis.y*1.9))/root.get_visible_rect().size.y
 print("Altura projetada do guerreiro ",tamanho)
 assert(tamanho>.18 and tamanho<.22)
 tecla(KEY_TAB)
 tecla(KEY_TAB,false)
 await process_frame
 assert(jogo.alvo==4)
 clicar(cam.unproject_position(jogo.grupo[3].position)-Vector2(0,60))
 assert(jogo.alvo==3)
 clicar(jogo.u.botao(1).get_center())
 assert(jogo.fase=="acao")
 assert(jogo.b.mp[0]==10)
 while jogo.fase!="turno": await process_frame
 tecla(KEY_3)
 tecla(KEY_3,false)
 await process_frame
 assert(jogo.b.guarda[1])
 while jogo.fase!="turno": await process_frame
 tecla(KEY_1)
 tecla(KEY_1,false)
 await process_frame
 assert(jogo.fase=="acao")
 while jogo.fase!="turno" or jogo.b.vez()!=0: await process_frame
 clicar(jogo.u.botao(0).get_center())
 while jogo.fase!="turno": await process_frame
 assert(jogo.b.vez()==1)
 tecla(KEY_4)
 tecla(KEY_4,false)
 await process_frame
 assert(jogo.b.pocoes==1)
 while jogo.fase!="turno": await process_frame
 tecla(KEY_R)
 tecla(KEY_R,false)
 await scene_changed
 assert(current_scene.fase=="livre" and current_scene.b.pocoes==2)
 print("OK movimento, gatilho, câmera, Tab, mouse, habilidade, defesa, ataque, item e reinício")
 quit()
