extends Control

const M := 40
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
const AZUL := Color(0.3, 0.75, 1.0)

var lbl_ouro: Label
var lbl_diamantes: Label
var popup: Control
var pivo: Node3D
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


func _process(delta: float) -> void:
	if pivo:
		pivo.rotate_y(delta * 0.5)


# ===== AUXILIARES =====
func _carregar(pasta: String, nome: String) -> Resource:
	for ext in ["png", "jpg", "jpeg", "ogg", "mp3", "wav"]:
		var caminho := "res://assets/%s/%s.%s" % [pasta, nome, ext]
		if ResourceLoader.exists(caminho):
			return load(caminho)
	return null


func _ancorar(no: Control, preset: int, margem: int = M) -> void:
	add_child(no)
	no.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, margem)


func _label(texto: String, tam: int = 20) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	return l


func _estilo(cor: Color, borda: Color, raio: int = 10, borda_esq: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = cor
	sb.border_color = borda
	sb.set_border_width_all(2)
	if borda_esq > 0:
		sb.border_width_left = borda_esq
	sb.set_corner_radius_all(raio)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 6
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _painel(cor: Color = Color(0.05, 0.07, 0.1, 0.85), borda: Color = AZUL) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _estilo(cor, borda, 12))
	return p


func _botao(texto: String, tam: Vector2, acento: Color = AZUL, cor: Color = Color(0.07, 0.09, 0.13, 0.88), larg: int = 8) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = tam
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_stylebox_override("normal", _estilo(cor, acento, 10, larg))
	b.add_theme_stylebox_override("hover", _estilo(cor.lightened(0.15), acento, 10, larg))
	b.add_theme_stylebox_override("pressed", _estilo(cor.darkened(0.3), acento, 10, larg))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(_tocar_sfx.bind("clique"))
	return b


func _pilula(cor: Color) -> Label:
	var p := _painel(Color(0.05, 0.07, 0.1, 0.85), cor)
	var l := _label("", 22)
	l.add_theme_color_override("font_color", cor)
	p.add_child(l)
	return l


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


# ===== FUNDO =====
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


# ===== PERSONAGEM 3D (ALOK, estilo simplificado) =====
func _montar_personagem() -> void:
	var caixa := VBoxContainer.new()
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	var nome := _painel()
	var ln := _label("ALOK", 26)
	ln.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.add_child(ln)
	caixa.add_child(nome)

	var cont := SubViewportContainer.new()
	cont.stretch = true
	cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cont.custom_minimum_size = Vector2(420, 500)
	var vp := SubViewport.new()
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	cont.add_child(vp)

	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-35, 30, 0)
	luz.light_energy = 1.2
	vp.add_child(luz)

	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.75, 0.85)
	env.ambient_light_energy = 0.8
	var cam := Camera3D.new()
	cam.environment = env
	cam.fov = 40
	cam.position = Vector3(0, 1.0, 3.8)
	vp.add_child(cam)

	pivo = Node3D.new()
	vp.add_child(pivo)
	_montar_alok(pivo)

	caixa.add_child(cont)
	_ancorar(caixa, Control.PRESET_CENTER, 0)


func _caixa3d(raiz: Node3D, tam: Vector3, pos: Vector3, cor: Color, metal: float = 0.0, rot: Vector3 = Vector3.ZERO) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.metallic = metal
	mat.roughness = 0.5
	m.material_override = mat
	m.position = pos
	m.rotation_degrees = rot
	raiz.add_child(m)


func _esfera3d(raiz: Node3D, raio: float, pos: Vector3, cor: Color) -> void:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = raio
	s.height = raio * 2.0
	m.mesh = s
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 0.6
	m.material_override = mat
	m.position = pos
	raiz.add_child(m)


func _montar_alok(raiz: Node3D) -> void:
	# Se voce colocar um modelo 3D em assets/models/alok.glb, ele e usado no lugar.
	if ResourceLoader.exists("res://assets/models/alok.glb"):
		var cena: PackedScene = load("res://assets/models/alok.glb")
		raiz.add_child(cena.instantiate())
		return
	var casaco := Color(0.13, 0.14, 0.17)
	var ouro_c := Color(0.85, 0.65, 0.15)
	var jeans := Color(0.1, 0.1, 0.12)
	var bota := Color(0.2, 0.14, 0.1)
	var pele := Color(0.85, 0.65, 0.5)
	var cabelo := Color(0.25, 0.15, 0.1)
	for lado in [-1.0, 1.0]:
		_caixa3d(raiz, Vector3(0.2, 0.6, 0.22), Vector3(0.13 * lado, 0.4, 0), jeans)
		_caixa3d(raiz, Vector3(0.22, 0.3, 0.32), Vector3(0.13 * lado, 0.15, 0.04), bota)
		_caixa3d(raiz, Vector3(0.14, 0.7, 0.16), Vector3(0.4 * lado, 1.15, 0), casaco, 0.3, Vector3(0, 0, -8 * lado))
	_caixa3d(raiz, Vector3(0.12, 0.14, 0.14), Vector3(-0.46, 0.72, 0), Color(0.05, 0.05, 0.05))
	_caixa3d(raiz, Vector3(0.12, 0.14, 0.14), Vector3(0.46, 0.72, 0), pele)
	_caixa3d(raiz, Vector3(0.56, 0.95, 0.3), Vector3(0, 1.05, 0), casaco, 0.3)
	_caixa3d(raiz, Vector3(0.34, 0.2, 0.32), Vector3(0, 1.58, 0), casaco, 0.3)
	_caixa3d(raiz, Vector3(0.58, 0.06, 0.32), Vector3(0, 0.98, 0), ouro_c, 0.6)
	_caixa3d(raiz, Vector3(0.04, 0.8, 0.02), Vector3(0.1, 1.05, 0.16), ouro_c, 0.6)
	_caixa3d(raiz, Vector3(0.025, 0.3, 0.02), Vector3(-0.08, 1.25, -0.155), ouro_c, 0.6, Vector3(0, 0, 25))
	_caixa3d(raiz, Vector3(0.025, 0.3, 0.02), Vector3(0.08, 1.25, -0.155), ouro_c, 0.6, Vector3(0, 0, -25))
	_esfera3d(raiz, 0.14, Vector3(0, 1.78, 0), pele)
	_caixa3d(raiz, Vector3(0.28, 0.1, 0.3), Vector3(0, 1.9, -0.01), cabelo)
	_caixa3d(raiz, Vector3(0.26, 0.05, 0.04), Vector3(0, 1.78, 0.13), Color(0.9, 0.5, 0.15))
	_caixa3d(raiz, Vector3(0.2, 0.1, 0.06), Vector3(0, 1.68, 0.1), cabelo.darkened(0.3))


# ===== TOPO =====
func _montar_topo() -> void:
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 10)

	var perfil := _painel()
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	perfil.add_child(linha)
	var av := _botao("Perfil", Vector2(74, 74), AZUL, Color(0.12, 0.15, 0.2, 0.9), 2)
	av.pressed.connect(_pagina.bind("Perfil", ["Nick: " + nick, "ID: " + id_jogador]))
	linha.add_child(av)
	var tx := VBoxContainer.new()
	tx.add_child(_label(nick, 24))
	tx.add_child(_label("ID: " + id_jogador, 16))
	var selo := _label("VERIFICADO", 16)
	selo.add_theme_color_override("font_color", AZUL)
	var tw := create_tween().set_loops()
	tw.tween_property(selo, "modulate:a", 0.3, 0.8)
	tw.tween_property(selo, "modulate:a", 1.0, 0.8)
	tx.add_child(selo)
	linha.add_child(tx)
	barra.add_child(perfil)

	var espaco := Control.new()
	espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.add_child(espaco)

	lbl_ouro = _pilula(Color(1.0, 0.8, 0.2))
	lbl_diamantes = _pilula(Color(0.4, 0.85, 1.0))
	barra.add_child(lbl_ouro.get_parent())
	barra.add_child(lbl_diamantes.get_parent())

	var topo := [
		["Guilda", _pagina.bind("Guilda", ["Voce nao esta em uma guilda."])],
		["Mensagens", _pagina.bind("Mensagens", ["Nenhuma mensagem."])],
		["Amigos", _pagina.bind("Amigos", ["Nenhum amigo adicionado."])],
		["Config", _abrir_config],
	]
	for it in topo:
		var b := _botao(it[0], Vector2(120, 64), AZUL, Color(0.07, 0.09, 0.13, 0.88), 3)
		b.pressed.connect(it[1])
		barra.add_child(b)

	_ancorar(barra, Control.PRESET_TOP_WIDE)
	_atualizar_topo()


# ===== LADO ESQUERDO =====
func _montar_esquerda() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var itens := [
		["Loja", Color(1.0, 0.6, 0.1), _abrir_loja],
		["Luck Royale", Color(0.7, 0.4, 1.0), _pagina.bind("Luck Royale", ["Em breve."])],
		["Passe", Color(1.0, 0.5, 0.7), _abrir_passe],
		["Missoes", Color(0.4, 0.9, 0.5), _pagina.bind("Missoes", ["Jogue 1 partida BR Ranqueado - 0/1", "Elimine 3 bots - 0/3", "Sobreviva 5 minutos - 0/1"])],
		["Eventos", AZUL, _abrir_eventos],
	]
	for it in itens:
		var b := _botao(it[0], Vector2(190, 58), it[1])
		b.pressed.connect(it[2])
		col.add_child(b)
	_ancorar(col, Control.PRESET_CENTER_LEFT)


# ===== LADO DIREITO =====
func _montar_direita() -> void:
	var p := _painel()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.add_child(_label("Jogadores", 20))
	for i in 4:
		var b := _botao("+ Convidar", Vector2(200, 50), Color(0.5, 0.55, 0.65), Color(0.1, 0.12, 0.16, 0.9), 3)
		b.pressed.connect(_pagina.bind("Amigos", ["Convide amigos para a equipe. Em breve."]))
		col.add_child(b)
	p.add_child(col)
	_ancorar(p, Control.PRESET_CENTER_RIGHT)


# ===== BARRA DE BAIXO =====
func _montar_baixo() -> void:
	var p := _painel()
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 8)
	var itens := [
		["Cofre", _abrir_cofre],
		["Armas", _pagina.bind("Armas", ["Pistola", "Submetralhadora", "Rifle de assalto", "Sniper"])],
		["Personagem", _pagina.bind("Personagem", ["Alok - personagem inicial"])],
		["Lab", _pagina.bind("Lab", ["Campo de treino. Em breve."])],
		["Chat", _pagina.bind("Chat e emotes", ["Em breve."])],
	]
	for it in itens:
		var b := _botao(it[0], Vector2(120, 56), AZUL, Color(0.1, 0.12, 0.16, 0.9), 3)
		b.pressed.connect(it[1])
		barra.add_child(b)
	p.add_child(barra)
	_ancorar(p, Control.PRESET_BOTTOM_LEFT)


# ===== START =====
func _montar_start() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var modo := _painel()
	var lm := _label("BR-RANKED  |  Mapa aleatorio", 22)
	lm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modo.add_child(lm)
	col.add_child(modo)
	var s := _botao("START", Vector2(340, 96), Color(1.0, 0.85, 0.2), Color(1.0, 0.5, 0.0), 3)
	s.add_theme_font_size_override("font_size", 40)
	s.pressed.connect(_iniciar_partida)
	var tw := create_tween().set_loops()
	tw.tween_property(s, "modulate", Color(1.2, 1.15, 1.0), 0.7)
	tw.tween_property(s, "modulate", Color.WHITE, 0.7)
	col.add_child(s)
	_ancorar(col, Control.PRESET_BOTTOM_RIGHT)


func _iniciar_partida() -> void:
	musica.stop()
	_tocar_sfx("start")
	var c := _abrir_popup("BR Ranqueado")
	c.add_child(_label("Carregando partida... (a proxima fase monta os jogadores e o aviao)", 20))


# ===== JANELAS =====
func _abrir_popup(titulo: String) -> VBoxContainer:
	_fechar_popup()
	popup = Control.new()
	add_child(popup)
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.6)
	popup.add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(700, 300)
	painel.add_theme_stylebox_override("panel", _estilo(Color(0.07, 0.09, 0.13, 0.97), AZUL, 14))
	popup.add_child(painel)
	painel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	painel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	painel.grow_vertical = Control.GROW_DIRECTION_BOTH

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 14)
	painel.add_child(caixa)
	caixa.add_child(_label(titulo, 30))
	caixa.add_child(HSeparator.new())
	var conteudo := VBoxContainer.new()
	conteudo.add_theme_constant_override("separation", 10)
	conteudo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caixa.add_child(conteudo)
	var fechar := _botao("Fechar", Vector2(180, 54), Color(1.0, 0.4, 0.4))
	fechar.pressed.connect(_fechar_popup)
	caixa.add_child(fechar)
	return conteudo


func _fechar_popup() -> void:
	if is_instance_valid(popup):
		popup.queue_free()
	popup = null


func _pagina(titulo: String, linhas: Array) -> void:
	var c := _abrir_popup(titulo)
	for l in linhas:
		c.add_child(_label(str(l), 22))


# ===== LOJA =====
func _abrir_loja() -> void:
	var c := _abrir_popup("Loja")
	c.add_child(_label("Pacotes de teste (gratis por enquanto)", 20))
	var b1 := _botao("+1000 diamantes", Vector2(320, 56), Color(0.4, 0.85, 1.0))
	b1.pressed.connect(_dar_diamantes.bind(1000))
	c.add_child(b1)
	var b2 := _botao("+500 ouro", Vector2(320, 56), Color(1.0, 0.8, 0.2))
	b2.pressed.connect(_dar_ouro.bind(500))
	c.add_child(b2)


func _dar_diamantes(qtd: int) -> void:
	diamantes += qtd
	_atualizar_topo()


func _dar_ouro(qtd: int) -> void:
	ouro += qtd
	_atualizar_topo()


# ===== EVENTOS / ANGELICAL =====
func _abrir_eventos() -> void:
	var c := _abrir_popup("Eventos")
	var b := _botao("Angelical Azul", Vector2(320, 58), AZUL)
	b.pressed.connect(_abrir_angelical)
	c.add_child(b)


func _abrir_angelical() -> void:
	var c := _abrir_popup("Evento Angelical Azul")
	c.add_child(_label("Chance de 5%% por giro. Custo: %d diamantes." % CUSTO_GIRO, 20))
	var res := _label("Giros: %d" % giros, 22)
	c.add_child(res)
	var b := _botao("Girar", Vector2(220, 58), Color(0.7, 0.4, 1.0))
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
		c.add_child(_label("Passe Sakura ativo.", 24))
	else:
		c.add_child(_label("Passe Sakura - %d diamantes" % PRECO_SAKURA, 24))
		var b := _botao("Comprar", Vector2(220, 58), Color(1.0, 0.5, 0.7))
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
		c.add_child(_label("Diamantes insuficientes.", 24))


# ===== COFRE =====
func _abrir_cofre() -> void:
	var c := _abrir_popup("Cofre")
	c.add_child(_label("Roupa padrao do Alok", 22))
	if tem_angelical:
		c.add_child(_label("Angelical Azul", 22))
	if tem_sakura:
		c.add_child(_label("Conjunto Sakura", 22))


# ===== CONFIGURACOES =====
func _abrir_config() -> void:
	var c := _abrir_popup("Configuracoes")
	var abas := TabContainer.new()
	abas.custom_minimum_size = Vector2(620, 130)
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
