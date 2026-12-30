class_name Aquecedor
extends CanvasLayer
## AQUECEDOR: mostra cada situacao do jogo por alguns quadros atras de uma tela de carga, para a placa preparar os sombreadores antes.
## Sem isso, a primeira chuva ou a primeira tocha acesa engasga.
## Uso: await Aquecedor.aquecer(self, [func(): chover(), func(): acender()], func(): voltar_ao_normal())
static func aquecer(pai: Node, estados: Array, restaurar: Callable, quadros := 3, aviso := "Preparando...") -> int:
	var c := Aquecedor.new(); c.layer = 120; pai.add_child(c)
	var f := ColorRect.new(); f.color = Color(0.02, 0.025, 0.04); f.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(f)
	var t := Label.new(); t.text = aviso; t.set_anchors_preset(Control.PRESET_CENTER); t.add_theme_font_size_override("font_size", 28); c.add_child(t)
	var antes := no_desenho()
	for e: Callable in estados:
		e.call()
		for i in quadros: await pai.get_tree().process_frame
	restaurar.call()
	for i in 2: await pai.get_tree().process_frame
	c.queue_free(); return no_desenho() - antes
## quantos sombreadores a placa precisou montar na hora de desenhar (cada um e um engasgo possivel)
static func no_desenho() -> int: return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW)

