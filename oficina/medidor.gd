class_name Medidor
extends Node
## MEDIDOR: diz quantos FPS o jogo faz, quanto cada item pesa, onde trava, e deixa tudo como estava antes.
## Nao conhece o jogo: quem usa entrega as cenas, os itens e a lista do que guardar.
##   var m := Medidor.new(); m.cenas = [["dia", func(): ..., true]]; m.itens = [["sem capim", func(liga): ...]]; m.estado = [[self, ["hora", "chuva"]]]
##   m.a_cada_quadro = func(): atualizar(0.0); m.aviso = func(t): texto.text = t; add_child(m); var resultado = await m.comparar()
## Sessao longa (10 a 15 min jogando de verdade): m.sessao(10.0). Media de um minuto nao mostra travada; a sessao mostra.
var cenas := []            # [nome, func(), mede_itens]
var itens := []            # [nome, func(ligado: bool), so_nesta_cena = ""]
var estado := []           # [[objeto, [propriedades]]]: guardado antes e devolvido depois
var ao_terminar := func() -> void: pass
var a_cada_quadro := func() -> void: pass
var aviso := func(_t: String) -> void: pass
var titulo := ""
var linhas: PackedStringArray = []
var lento := false         # sem placa de video: conta trabalho do processador em vez de tempo
var gravando := false
var _guardado := []
var _q := PackedFloat32Array(); var _p := PackedFloat32Array(); var _t0 := 0; var _tq := 0; var _fim := 0.0; var _mem0 := 0.0; var _comp0 := 0; var _travas: PackedStringArray = []

func _ready() -> void: process_priority = 10; RenderingServer.viewport_set_measure_render_time(_v(), true)
func _v() -> RID: return get_tree().root.get_viewport_rid()

func guardar() -> void:
	_guardado.clear()
	for e in estado: for n in e[1]: _guardado.append([e[0], n, e[0].get(n)])
func devolver() -> void:
	for g in _guardado: if is_instance_valid(g[0]): g[0].set(g[1], g[2])
	ao_terminar.call()

func _quadros(n: int) -> void:
	for i in n: await get_tree().process_frame   # nao usar frame_post_draw: fechar o jogo durante a espera derruba o Godot

## ordena e resume: media, p95, p99, pior e quantos quadros passaram do dobro da media (travada que se sente)
static func resumo(q: PackedFloat32Array) -> Dictionary:
	if q.is_empty(): return {"media": 0.0, "p50": 0.0, "p95": 0.0, "p99": 0.0, "pior": 0.0, "piores": [], "travas": 0, "acima16": 0.0}
	var o := q.duplicate(); o.sort(); var n := o.size(); var s := 0.0; var tr := 0; var ac := 0
	for x in q: s += x
	var med := o[n / 2]
	for x in q: tr += int(x > maxf(med * 2.0, 25.0)); ac += int(x > 16.7)
	var em := func(f: float) -> float: return o[clampi(ceili(n * f) - 1, 0, n - 1)]
	return {"media": s / n, "p50": med, "p95": em.call(0.95), "p99": em.call(0.99), "pior": o[n - 1], "piores": Array(o.slice(maxi(n - 5, 0))), "travas": tr, "acima16": 100.0 * ac / n}

func medir(n_quadros := 240) -> Dictionary:
	if not lento: await _quadros(40)
	var n := 2 if lento else n_quadros; var g := 0.0; var c := 0.0; var qs := PackedFloat32Array(); var tq := Time.get_ticks_usec(); var c0 := _trabalho()
	for i in n:
		await _quadros(1); g += RenderingServer.viewport_get_measured_render_time_gpu(_v()); c += RenderingServer.viewport_get_measured_render_time_cpu(_v()) + RenderingServer.get_frame_setup_time_cpu()
		var ta := Time.get_ticks_usec(); qs.append((ta - tq) / 1000.0); tq = ta
	var r := resumo(qs); var info := func(tipo: int, q: int) -> int: return RenderingServer.viewport_get_render_info(_v(), tipo, q)
	r.ms = (_trabalho() - c0) / n if lento else r.media; r.gpu = g / n; r.cpu = c / n
	r.tv = info.call(0, 1); r.ts = info.call(1, 1); r.dv = info.call(0, 2); r.ds = info.call(1, 2)
	r.video = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0; r.ram = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	return r

## sem placa de video: trabalho do processador em ms por quadro, que nao muda se outro programa rodar junto (so Linux)
func _trabalho() -> float:
	if not lento: return 0.0
	var f := FileAccess.open("/proc/self/stat", FileAccess.READ); if f == null: return Time.get_ticks_msec()
	var c := f.get_line().get_slice(") ", 1).split(" "); return (float(c[11]) + float(c[12])) * 10.0

func _cabeca() -> void:
	linhas = [("MEDIDA %s | %s | %s | %s | %s | Godot %s" % [titulo, RenderingServer.get_video_adapter_name(), OS.get_processor_name(), get_tree().root.size, OS.get_name(), Engine.get_version_info().string])]

func _linha(t: String) -> void:
	linhas.append(t); if lento: print(t)

## mede cada cena e, nas marcadas, quanto se ganha tirando cada item
func comparar() -> String:
	guardar(); _cabeca()
	# sem placa de video? decide uma vez, pelo quadro mais rapido de seis: uma travada isolada nao engana
	var melhor := 1e9
	for i in 6: var t0 := Time.get_ticks_usec(); await _quadros(1); melhor = minf(melhor, Time.get_ticks_usec() - t0)
	lento = melhor > 400000 or RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_CPU   # no motor de celular os primeiros quadros saem vazios e pareceriam rapidos
	for c in cenas:
		aviso.call("Medindo %s..." % c[0]); c[1].call(); await _quadros((12 if c == cenas[0] else 3) if lento else 60)
		var b: Dictionary = await medir()
		if lento: _linha("(sem placa de video: ms = trabalho do processador, nao serve como FPS; triangulos e desenhos sao exatos)")
		_linha("\n== %s: %.1f FPS | quadro %.2f ms, p95 %.2f, p99 %.2f, pior %.2f, travadas %d | placa %.2f ms | processador %.2f ms (desenho)" % [c[0], 1000.0 / maxf(b.ms, 0.01), b.ms, b.p95, b.p99, b.pior, b.travas, b.gpu, b.cpu])
		_linha("   triangulos %.2f mi na imagem + %.2f mi nas sombras | desenhos %d + %d | memoria de video %.0f MB, comum %.0f MB" % [b.tv / 1e6, b.ts / 1e6, b.dv, b.ds, b.video, b.ram])
		if not c[2]: continue
		for t in itens:
			if t.size() > 2 and t[2] != "" and not String(c[0]).contains(t[2]): continue
			aviso.call("Medindo %s: %s..." % [c[0], t[0]])
			t[1].call(false); var m: Dictionary = await medir(120); t[1].call(true)
			_linha("%-30s economiza %7.2f ms (%5.1f%%) | placa %6.2f ms | triangulos %6.2f mi | desenhos %d" % [t[0], b.ms - m.ms, 100.0 * (b.ms - m.ms) / b.ms, b.gpu - m.gpu, (b.tv + b.ts - m.tv - m.ts) / 1e6, b.dv + b.ds - m.dv - m.ds])
	devolver(); var tx := "\n".join(linhas); _salvar(tx); return tx

func _salvar(t: String) -> void: var f := FileAccess.open("user://medida.txt", FileAccess.WRITE); if f: f.store_string(t)

## grava os tempos enquanto a pessoa joga. Chamar de novo encerra antes da hora.
func sessao(minutos := 10.0) -> void:
	if gravando: _encerrar(); return
	_cabeca(); _q.clear(); _p.clear(); _travas.clear(); _t0 = Time.get_ticks_usec(); _tq = _t0; _fim = minutos * 60.0; _mem0 = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	_comp0 = preload("res://oficina/aquecedor.gd").no_desenho(); gravando = true
signal sessao_pronta(texto: String)
func _encerrar() -> void:
	gravando = false; var r := resumo(_q); var g := resumo(_p); var seg := (Time.get_ticks_usec() - _t0) / 1e6; var pior_min := 0.0; var soma := 0.0; var ini := 0
	for i in _q.size():                                         # o pior minuto, e nao so a media
		soma += _q[i]
		if soma >= 60000.0: pior_min = maxf(pior_min, soma / (i - ini + 1)); soma = 0.0; ini = i + 1
	linhas.append("SESSAO de %.1f min, %d quadros: media %.1f FPS | pior minuto %.1f FPS" % [seg / 60.0, _q.size(), 1000.0 / maxf(r.media, 0.01), 1000.0 / maxf(pior_min if pior_min > 0.0 else r.media, 0.01)])
	linhas.append("quadro: metade ate %.2f ms, p95 %.2f, p99 %.2f, cinco piores %s | acima de 16,7 ms: %.2f%% | travadas %d" % [r.p50, r.p95, r.p99, r.piores.map(func(x): return snappedf(x, 0.1)), r.acima16, r.travas])
	linhas.append("placa: media %.2f ms, p99 %.2f | sombreadores montados no meio do jogo: %d | memoria de video %.0f -> %.0f MB" % [g.media, g.p99, preload("res://oficina/aquecedor.gd").no_desenho() - _comp0, _mem0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	if not _travas.is_empty(): linhas.append("travadas (min:seg, ms, o que estava acontecendo): " + " | ".join(_travas))
	var t := "\n".join(linhas); _salvar(t); sessao_pronta.emit(t)

var situacao := func() -> String: return ""
func _process(_d: float) -> void:
	a_cada_quadro.call()
	if not gravando: return
	var ta := Time.get_ticks_usec(); var ms := (ta - _tq) / 1000.0; _tq = ta; _q.append(ms); _p.append(RenderingServer.viewport_get_measured_render_time_gpu(_v()))
	var s := (ta - _t0) / 1000000
	if ms > 50.0 and _travas.size() < 40: _travas.append("%d:%02d %.0f %s" % [s / 60, s % 60, ms, situacao.call()])
	if (ta - _t0) / 1e6 >= _fim: _encerrar()

## fechou o jogo no meio da gravacao: salva o que ja tinha
func _exit_tree() -> void:
	if gravando: _encerrar()

