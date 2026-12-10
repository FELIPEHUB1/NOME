extends Control

# ===== DADOS DE TESTE =====
var nick := "teste 1"
var id_jogador := "123456789"
var ouro := 583
var diamantes := 5000
var tem_sakura := false
var tem_angelical := false
var giros := 0
const CHANCE_ANGELICAL := 0.05
const CUSTO_GIRO := 50
const PRECO_SAKURA := 2100

var lbl_ouro: Label
var lbl_diamantes: Label
var popup: PanelContainer
var musica := AudioStreamPlayer.new()
var sfx := AudioStreamPlayer.new()


func _ready() -> void:
	add_child(musica)
	add_child(sfx)
	_montar_fundo()
	_montar_personagem()
	_montar_topo()
	_montar_esquerda()
	_montar_direita()
	_montar_baixo()
	_montar_start()
	_tocar_musica()


# ===== AUXILIARES =====
func _carregar(pasta: String, nome: String) -> Resource:
	for ext in ["png", "jpg", "jpeg", "ogg", "mp3", "wav"]:
		var caminho := "res://assets/%s/%s.%s" % [pasta, nome, ext]
		if ResourceLoader.exists(caminho):
			return load(caminho)
	return null


func _ancorar(no: Control, preset: int, margem: int = 16) -> void:
	add_child(no)
	no.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, margem)


func _label(texto: String, tam: int = 20) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	return l


func _botao(texto: String, tam: Vector2, cor: Color = Color(0.18, 0.2, 0.24)) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = tam
	for estado in ["normal", "hover", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = cor if estado != "pressed" else cor.darkened(0.3)
		sb.border_color = Color(0.75, 0.78, 0.82)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(4)
		b.add_theme_stylebox_override(estado, sb)
	b.pressed.connect(_tocar_sfx.bind("clique"))
	return b


func _atualizar_topo() -> void:
	lbl_ouro.text = "Ouro: %d" % ouro
	lbl_diamantes.text = "Diamantes: %d" % diamantes


# ===== SOM =====
func _tocar_musica() -> void:
	var s := _carregar("sounds", "musica_lobby")
	if s:
		if "loop" in s:
			s.loop = true
		musica.stream = s
		musica.play()


func _tocar_sfx(nome: String) -> void:
	var s := _carregar("sounds", nome)
	if s:
		sfx.stream = s
		sfx.play()


# ===== MONTAGEM DA TELA =====
func _montar_fundo() -> void:
	var img := _carregar("images", "lobby_bg")
	if img:
		var t := TextureRect.new()
		t.texture = img
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		add_child(t)
		t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		var c := ColorRect.new()
		c.color = Color(0.05, 0.25, 0.4)
		add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _montar_personagem() -> void:
	var caixa := VBoxContainer.new()
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	var img := _carregar("images", "alok")
	if img:
		var t := TextureRect.new()
		t.texture = img
		t.custom_minimum_size = Vector2(300, 520)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		caixa.add_child(t)
	else:
		var corpo := ColorRect.new()
		corpo.color = Color(0.95, 0.8, 0.1)
		corpo.custom_minimum_size = Vector2(150, 420)
		caixa.add_child(corpo)
	var nome := _label("ALOK", 24)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(nome)
	_ancorar(caixa, Control.PRESET_CENTER, 0)


func _montar_topo() -> void:
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 12)

	barra.add_child(_botao("Perfil", Vector2(80, 80)))

	var perfil := VBoxContainer.new()
	perfil.add_child(_label(nick, 24))
	perfil.add_child(_label("ID: " + id_jogador, 16))
	var selo := _label("VERIFICADO", 16)
	selo.add_theme_color_override("font_color", Color(0.3, 0.7, 1.0))
	var tw := create_tween().set_loops()
	tw.tween_property(selo, "modulate:a", 0.3, 0.8)
	tw.tween_property(selo, "modulate:a", 1.0, 0.8)
	perfil.add_child(selo)
	barra.add_child(perfil)

	var espaco := Control.new()
	espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.add_child(espaco)

	lbl_ouro = _label("", 20)
	lbl_diamantes = _label("", 20)
	barra.add_child(lbl_ouro)
	barra.add_child(lbl_diamantes)

	var g := _botao("Guilda", Vector2(90, 64))
	g.pressed.connect(_pagina_simples.bind("Guilda", "Em breve."))
	barra.add_child(g)
	var m := _botao("Mensagens", Vector2(110, 64))
	m.pressed.connect(_pagina_simples.bind("Mensagens", "Em breve."))
	barra.add_child(m)
	var a := _botao("Amigos", Vector2(90, 64))
	a.pressed.connect(_pagina_simples.bind("Amigos", "Em breve."))
	barra.add_child(a)
	var cfg := _botao("Config", Vector2(90, 64))
	cfg.pressed.connect(_abrir_config)
	barra.add_child(cfg)

	_ancorar(barra, Control.PRESET_TOP_WIDE)
	_atualizar_topo()


func _montar_esquerda() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	var itens := {
		"Loja": _abrir_loja,
		"Luck Royale": _abrir_luck,
		"Passe": _abrir_passe,
		"Missoes": _pagina_simples.bind("Missoes", "Em breve."),
		"Eventos": _abrir_eventos,
	}
	for nome in itens:
		var b := _botao(nome, Vector2(150, 56))
		b.pressed.connect(itens[nome])
		col.add_child(b)
	_ancorar(col, Control.PRESET_CENTER_LEFT)


func _montar_direita() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.add_child(_label("Jogadores", 18))
	for i in 4:
		var b := _botao("+ Convidar", Vector2(150, 56))
		b.pressed.connect(_pagina_simples.bind("Amigos", "Lista de jogadores adicionados. Em breve."))
		col.add_child(b)
	_ancorar(col, Control.PRESET_CENTER_RIGHT)


func _montar_baixo() -> void:
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 10)
	var itens := {
		"Cofre": _abrir_cofre,
		"Armas": _pagina_simples.bind("Armas", "Em breve."),
		"Personagem": _pagina_simples.bind("Personagem", "Alok (primeiro personagem)."),
		"Lab": _pagina_simples.bind("Lab", "Em breve."),
		"Chat": _pagina_simples.bind("Chat e emotes", "Em breve."),
	}
	for nome in itens:
		var b := _botao(nome, Vector2(130, 56))
		b.pressed.connect(itens[nome])
		barra.add_child(b)
	_ancorar(barra, Control.PRESET_BOTTOM_LEFT)


func _montar_start() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var modo := _botao("BR-RANKED  |  Mapa aleatorio", Vector2(320, 50))
	modo.pressed.connect(_abrir_mapas)
	col.add_child(modo)
	var s := _botao("START", Vector2(320, 90), Color(1.0, 0.55, 0.0))
	s.add_theme_font_size_override("font_size", 36)
	s.pressed.connect(_abrir_mapas)
	col.add_child(s)
	_ancorar(col, Control.PRESET_BOTTOM_RIGHT)


# ===== JANELAS =====
func _abrir_popup(titulo: String) -> VBoxContainer:
	if is_instance_valid(popup):
		popup.queue_free()
	popup = PanelContainer.new()
	popup.custom_minimum_size = Vector2(620, 260)
	add_child(popup)
	popup.set_anchors_preset(Control.PRESET_CENTER)
	popup.grow_horizontal = Control.GROW_DIRECTION_BOTH
	popup.grow_vertical = Control.GROW_DIRECTION_BOTH
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 12)
	popup.add_child(caixa)
	caixa.add_child(_label(titulo, 28))
	var conteudo := VBoxContainer.new()
	conteudo.add_theme_constant_override("separation", 8)
	caixa.add_child(conteudo)
	var fechar := _botao("Fechar", Vector2(160, 52))
	fechar.pressed.connect(_fechar_popup)
	caixa.add_child(fechar)
	return conteudo


func _fechar_popup() -> void:
	if is_instance_valid(popup):
		popup.queue_free()


func _pagina_simples(titulo: String, texto: String) -> void:
	var c := _abrir_popup(titulo)
	c.add_child(_label(texto, 20))


# ===== LOJA =====
func _abrir_loja() -> void:
	var c := _abrir_popup("Loja")
	c.add_child(_label("Pacotes de teste (gratis por enquanto)", 20))
	var b1 := _botao("+1000 diamantes", Vector2(300, 52))
	b1.pressed.connect(_dar_diamantes.bind(1000))
	c.add_child(b1)
	var b2 := _botao("+500 ouro", Vector2(300, 52))
	b2.pressed.connect(_dar_ouro.bind(500))
	c.add_child(b2)


func _dar_diamantes(qtd: int) -> void:
	diamantes += qtd
	_atualizar_topo()


func _dar_ouro(qtd: int) -> void:
	ouro += qtd
	_atualizar_topo()


# ===== LUCK ROYALE / EVENTOS / ANGELICAL =====
func _abrir_luck() -> void:
	_pagina_simples("Luck Royale", "Em breve.")


func _abrir_eventos() -> void:
	var c := _abrir_popup("Eventos")
	var b := _botao("Angelical Azul", Vector2(300, 56))
	b.pressed.connect(_abrir_angelical)
	c.add_child(b)


func _abrir_angelical() -> void:
	var c := _abrir_popup("Evento Angelical Azul")
	c.add_child(_label("Chance de 5%% por giro. Custo: %d diamantes." % CUSTO_GIRO, 20))
	var res := _label("Giros: %d" % giros, 20)
	c.add_child(res)
	var b := _botao("Girar", Vector2(200, 56))
	b.pressed.connect(_girar.bind(res))
	c.add_child(b)


func _girar(res: Label) -> void:
	if diamantes < CUSTO_GIRO:
		res.text = "Diamantes insuficientes."
		return
	diamantes -= CUSTO_GIRO
	giros += 1
	if randf() < CHANCE_ANGELICAL:
		tem_angelical = true
		res.text = "Giro %d: GANHOU o Angelical Azul! Veja no Cofre." % giros
	else:
		res.text = "Giro %d: nao saiu. Tente de novo." % giros
	_atualizar_topo()


# ===== PASSE SAKURA =====
func _abrir_passe() -> void:
	var c := _abrir_popup("Passe Sakura")
	if tem_sakura:
		c.add_child(_label("Passe Sakura ativo.", 22))
	else:
		c.add_child(_label("Passe Sakura - %d diamantes" % PRECO_SAKURA, 22))
		var b := _botao("Comprar", Vector2(200, 56))
		b.pressed.connect(_comprar_sakura)
		c.add_child(b)


func _comprar_sakura() -> void:
	if diamantes >= PRECO_SAKURA:
		diamantes -= PRECO_SAKURA
		tem_sakura = true
		_atualizar_topo()
		_abrir_passe()
	else:
		var c := _abrir_popup("Passe Sakura")
		c.add_child(_label("Diamantes insuficientes.", 22))


# ===== COFRE =====
func _abrir_cofre() -> void:
	var c := _abrir_popup("Cofre")
	c.add_child(_label("Roupa padrao do Alok", 20))
	if tem_angelical:
		c.add_child(_label("Angelical Azul", 20))
	if tem_sakura:
		c.add_child(_label("Conjunto Sakura", 20))


# ===== CONFIGURACOES =====
func _abrir_config() -> void:
	var c := _abrir_popup("Configuracoes")
	var abas := TabContainer.new()
	abas.custom_minimum_size = Vector2(560, 140)
	var fps := HBoxContainer.new()
	fps.name = "FPS"
	for v in [30, 60, 120]:
		var b := _botao("%d FPS" % v, Vector2(150, 56))
		b.pressed.connect(_set_fps.bind(v))
		fps.add_child(b)
	var gr := HBoxContainer.new()
	gr.name = "Graficos"
	for g in ["Baixo", "Medio", "Alto", "Ultra"]:
		var b := _botao(g, Vector2(120, 56))
		b.pressed.connect(_set_grafico.bind(g))
		gr.add_child(b)
	abas.add_child(fps)
	abas.add_child(gr)
	c.add_child(abas)


func _set_fps(v: int) -> void:
	Engine.max_fps = v


func _set_grafico(nivel: String) -> void:
	var vp := get_viewport()
	match nivel:
		"Baixo":
			vp.scaling_3d_scale = 0.6
			vp.msaa_3d = Viewport.MSAA_DISABLED
		"Medio":
			vp.scaling_3d_scale = 0.8
			vp.msaa_3d = Viewport.MSAA_DISABLED
		"Alto":
			vp.scaling_3d_scale = 1.0
			vp.msaa_3d = Viewport.MSAA_2X
		"Ultra":
			vp.scaling_3d_scale = 1.0
			vp.msaa_3d = Viewport.MSAA_4X


# ===== MAPA / START =====
func _abrir_mapas() -> void:
	var c := _abrir_popup("Escolha o mapa")
	for m in ["Bermuda", "Purgatorio", "Kalahari"]:
		var b := _botao(m, Vector2(300, 52))
		b.pressed.connect(_iniciar_partida.bind(m))
		c.add_child(b)


func _iniciar_partida(mapa: String) -> void:
	musica.stop()
	_tocar_sfx("start")
	var c := _abrir_popup("Partida")
	c.add_child(_label("Entrando em %s... (o mapa sera feito depois)" % mapa, 20))
