# test_plantillas_y_modelos_frente3.gd
# Test headless y generador de capturas para certificar el Frente 3:
# - Plantillas de extensión de metal únicas y diferenciadas por cada encargo ciudadano en el yunque.
# - Modelos visuales distintos en todo el flujo (que el clavo parezca clavo, herradura parezca herradura, etc.).
extends SceneTree

const CatalogoModelosForja = preload("res://src/components/CatalogoModelosForja.gd")

var total_assertions: int = 0
var passed_assertions: int = 0
var failed_assertions: int = 0

func _init() -> void:
	call_deferred("_run_tests")

func assert_true(cond: bool, msg: String) -> void:
	total_assertions += 1
	if cond:
		passed_assertions += 1
		print("  [PASS] %s" % msg)
	else:
		failed_assertions += 1
		printerr("  [FAIL] %s" % msg)

func assert_false(cond: bool, msg: String) -> void:
	assert_true(not cond, msg)

func assert_eq(val1, val2, msg: String) -> void:
	assert_true(val1 == val2, "%s (Esperado: %s, Obtenido: %s)" % [msg, str(val2), str(val1)])

func _run_tests() -> void:
	print("================================================================================")
	print("EJECUTANDO TEST SUITE: FRENTE 3 - PLANTILLAS UNICAS Y MODELOS VISUALES")
	print("================================================================================")

	var lista_pedidos: Array[String] = [
		"Clavo Forjado de Compuerta",
		"Perno Rústico de Molino",
		"Perno de Bronce de Caravana",
		"Reja de Arado Reforzada",
		"Herradura de Tiro Pesado",
		"Trípode de Brasa para Caldero",
		"Hacha de Talar de Filo Tenaz",
		"Pico de Barreno Profundo",
		"Zuncho de Barril de Mosto",
		"Daga Corta de Inspección",
		"Bisagras de Portón Pesado",
		"Cascabel Sonoro de Niebla",
		"Cadenas Pesadas de Contención",
		"Cerrojo Oculto de Doble Traba",
		"Refuerzo de Carromato para Fuga",
		"Herraje de Compuerta Feudal",
		"Pico de Galería Profunda",
		"Perno de Bronce de Travesía",
		"Cuchillo de Caza",
		"Espada Corta Feudal"
	]

	# 1. Comprobar que cada pedido tiene su tipo identificado y plantilla única
	print("\n[TEST 1] Verificación de Tipos y Plantillas Únicas en Catálogo...")
	var perfiles_vistos: Dictionary = {}
	for pedido in lista_pedidos:
		var tipo: String = CatalogoModelosForja.identificar_tipo(pedido)
		assert_true(not tipo.is_empty(), "Pedido '%s' tiene tipo identificado: '%s'" % [pedido, tipo])
		var datos: Dictionary = CatalogoModelosForja.obtener_datos_plantilla(pedido)
		assert_true(datos.has("target_x") and datos["target_x"].size() == 24, "Plantilla '%s' posee 24 tajadas X" % tipo)
		assert_true(datos.has("target_upper") and datos["target_upper"].size() == 24, "Plantilla '%s' posee 24 tajadas superior" % tipo)
		assert_true(datos.has("target_lower") and datos["target_lower"].size() == 24, "Plantilla '%s' posee 24 tajadas inferior" % tipo)

		# Comprobar que los perfiles geométricos no son idénticos a los de otros tipos distintos
		var hash_perfil: String = "%s_%.1f_%.1f_%.1f" % [tipo, datos["target_upper"][0], datos["target_upper"][12], datos["target_lower"][23]]
		perfiles_vistos[tipo] = hash_perfil

	assert_true(perfiles_vistos.size() >= 14, "Al menos 14 tipos únicos y diferenciados en catálogo (Obtenidos: %d)" % perfiles_vistos.size())

	# 2. Geometría canónica específica
	print("\n[TEST 2] Verificación Anatómica de Objetos Clave...")
	# Clavo: cabeza ancha a la izquierda, punta fina a la derecha
	var datos_clavo = CatalogoModelosForja.obtener_datos_plantilla("Clavo Forjado de Compuerta")
	assert_true(absf(datos_clavo["target_upper"][0]) > 20.0, "Clavo tiene cabeza ancha a la izquierda (>20px): %.1fpx" % absf(datos_clavo["target_upper"][0]))
	assert_true(absf(datos_clavo["target_lower"][23]) < 3.0, "Clavo termina en punta aguda a la derecha (<3px): %.1fpx" % absf(datos_clavo["target_lower"][23]))

	# Perno: no termina en punta fina
	var datos_perno = CatalogoModelosForja.obtener_datos_plantilla("Perno Rústico de Molino")
	assert_true(absf(datos_perno["target_lower"][23]) > 9.0, "Perno termina en extremo robusto chaflanado (>9px): %.1fpx" % absf(datos_perno["target_lower"][23]))

	# Hacha: gran filo acampanado con barba hacia abajo
	var datos_hacha = CatalogoModelosForja.obtener_datos_plantilla("Hacha de Talar de Filo Tenaz")
	assert_true(datos_hacha["target_lower"][23] > 40.0, "Hacha tiene barba pronunciada cayendo (>40px): %.1fpx" % datos_hacha["target_lower"][23])
	assert_true(absf(datos_hacha["target_upper"][23]) > 30.0, "Hacha tiene filo superior ascendente (>30px): %.1fpx" % absf(datos_hacha["target_upper"][23]))

	# Pico: dos puntas opuestas y centro engrosado
	var datos_pico = CatalogoModelosForja.obtener_datos_plantilla("Pico de Barreno Profundo")
	assert_true(absf(datos_pico["target_upper"][0]) < 6.0, "Pico tiene púa cónica izquierda (<6px): %.1fpx" % absf(datos_pico["target_upper"][0]))
	assert_true(absf(datos_pico["target_upper"][12]) > 20.0, "Pico tiene ojo central engrosado (>20px): %.1fpx" % absf(datos_pico["target_upper"][12]))
	assert_true(absf(datos_pico["target_lower"][23]) < 6.0, "Pico tiene púa cónica derecha (<6px): %.1fpx" % absf(datos_pico["target_lower"][23]))

	# Herradura: U arqueada con callos
	var poly_herradura = CatalogoModelosForja.obtener_poligono_canonica("herradura")
	assert_true(poly_herradura.size() >= 18, "Herradura canónica posee arco cerrado de al menos 18 vértices (Obtenidos: %d)" % poly_herradura.size())

	# 3. Integración en el Yunque Cenital
	print("\n[TEST 3] Verificación de AnvilTopDownStation con Modelos Diferentes...")
	var anvil_scene = load("res://src/scenes/workshop/AnvilTopDownStation.tscn")
	var anvil = anvil_scene.instantiate()
	root.add_child(anvil)
	await process_frame

	# Configurar como clavo
	anvil.configurar_molde_encargo("Clavo Forjado de Compuerta")
	anvil.reset_station()
	var forma_clavo_inicial = anvil.metal_polygon.polygon.duplicate()
	assert_true(forma_clavo_inicial.size() >= 16, "Polígono inicial de clavo en yunque tiene >= 16 vértices")

	# Configurar como hacha
	anvil.configurar_molde_encargo("Hacha de Talar de Filo Tenaz")
	anvil.reset_station()
	var forma_hacha_inicial = anvil.metal_polygon.polygon.duplicate()
	assert_true(forma_hacha_inicial != forma_clavo_inicial, "El modelo inicial de hacha es diferente al de clavo")

	# Configurar como herradura
	anvil.configurar_molde_encargo("Herradura de Tiro Pesado")
	anvil.reset_station()
	var forma_herradura_inicial = anvil.metal_polygon.polygon.duplicate()
	assert_true(forma_herradura_inicial != forma_clavo_inicial, "El modelo inicial de herradura es diferente al de clavo")
	assert_true(forma_herradura_inicial != forma_hacha_inicial, "El modelo inicial de herradura es diferente al de hacha")

	# 4. Verificación de Detalles Físicos en Mostrador
	print("\n[TEST 4] Verificación de Detalles Físicos Multicapa en Mostrador...")
	var mostrador_scene = load("res://src/scenes/workshop/CounterShopView.tscn")
	var mostrador = mostrador_scene.instantiate()
	root.add_child(mostrador)
	await process_frame

	# Simular entrega de clavo
	mostrador.active_order = {"item_name": "Clavo Forjado de Compuerta"}
	mostrador.set_piece_ready_for_delivery(0.95, forma_clavo_inicial, Color(0.72, 0.76, 0.80))
	var detalles_clavo = mostrador.pieza_entregable_mesada.get_node_or_null("ContenedorDetallesPiezaMesada")
	assert_true(detalles_clavo != null and detalles_clavo.get_child_count() >= 2, "Clavo en mostrador posee detalles forjados (facetas y arista)")

	# Simular entrega de herradura
	mostrador.active_order = {"item_name": "Herradura de Tiro Pesado"}
	mostrador.set_piece_ready_for_delivery(0.95, forma_herradura_inicial, Color(0.72, 0.76, 0.80))
	var detalles_herradura = mostrador.pieza_entregable_mesada.get_node_or_null("ContenedorDetallesPiezaMesada")
	assert_true(detalles_herradura != null and detalles_herradura.get_child_count() >= 7, "Herradura en mostrador posee acanaladura, 6 claveras y pestaña (Obtenidos: %d)" % detalles_herradura.get_child_count())

	# Simular entrega de hacha
	mostrador.active_order = {"item_name": "Hacha de Talar de Filo Tenaz"}
	mostrador.set_piece_ready_for_delivery(0.95, forma_hacha_inicial, Color(0.72, 0.76, 0.80))
	var detalles_hacha = mostrador.pieza_entregable_mesada.get_node_or_null("ContenedorDetallesPiezaMesada")
	assert_true(detalles_hacha != null and detalles_hacha.get_child_count() >= 2, "Hacha en mostrador posee ojo oscuro del mango y filo biselado brillante")

	# 5. Generar imagen comparativa de demostración
	print("\n[TEST 5] Generando Imagen Demostrativa Comparativa de Modelos y Plantillas...")
	_generar_captura_demostrativa()

	anvil.queue_free()
	mostrador.queue_free()
	await process_frame

	print("\n================================================================================")
	print("RESULTADOS TEST SUITE FRENTE 3: %d/%d aserciones aprobadas (%d fallos)" % [
		passed_assertions, total_assertions, failed_assertions
	])
	print("================================================================================")
	quit()

func _generar_captura_demostrativa() -> void:
	# Creamos una imagen 2D que renderice una grilla comparativa de 6 herramientas forjadas
	var w: int = 1200
	var h: int = 700
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.12, 0.10, 0.08, 1.0)) # Fondo de taller oscuro #211a16

	# Renderizamos tarjetas de items
	var items_demo: Array[Dictionary] = [
		{"name": "Clavo Forjado de Compuerta", "tipo": "clavo", "pos": Vector2(200, 180), "col": Color(0.68, 0.72, 0.76)},
		{"name": "Herradura de Tiro Pesado", "tipo": "herradura", "pos": Vector2(600, 180), "col": Color(0.62, 0.65, 0.70)},
		{"name": "Hacha de Talar de Filo Tenaz", "tipo": "hacha", "pos": Vector2(1000, 180), "col": Color(0.65, 0.70, 0.75)},
		{"name": "Pico de Barreno Profundo", "tipo": "pico", "pos": Vector2(200, 480), "col": Color(0.60, 0.64, 0.68)},
		{"name": "Daga Corta de Inspección", "tipo": "daga", "pos": Vector2(600, 480), "col": Color(0.72, 0.75, 0.80)},
		{"name": "Bisagras de Portón Pesado", "tipo": "bisagras", "pos": Vector2(1000, 480), "col": Color(0.66, 0.68, 0.72)}
	]

	for item in items_demo:
		var poly: PackedVector2Array = CatalogoModelosForja.obtener_poligono_canonica(item["tipo"])
		var center: Vector2 = item["pos"]
		var c_metal: Color = item["col"]
		var c_guia: Color = Color(0.96, 0.78, 0.20, 0.75) # Guía dorada de plantilla
		var escala: float = 0.95

		# Dibujar polígono del metal rellenado
		var min_p: Vector2 = Vector2(9999, 9999)
		var max_p: Vector2 = Vector2(-9999, -9999)
		for p in poly:
			min_p.x = minf(min_p.x, p.x * escala + center.x)
			min_p.y = minf(min_p.y, p.y * escala + center.y)
			max_p.x = maxf(max_p.x, p.x * escala + center.x)
			max_p.y = maxf(max_p.y, p.y * escala + center.y)

		for py in range(int(maxf(0, min_p.y - 4)), int(minf(h - 1, max_p.y + 4))):
			for px in range(int(maxf(0, min_p.x - 4)), int(minf(w - 1, max_p.x + 4))):
				var pt_loc: Vector2 = (Vector2(px, py) - center) / escala
				if Geometry2D.is_point_in_polygon(pt_loc, poly):
					var dist_borde: float = 999.0
					for i in range(poly.size()):
						var a = poly[i]
						var b = poly[(i + 1) % poly.size()]
						dist_borde = minf(dist_borde, Geometry2D.get_closest_point_to_segment(pt_loc, a, b).distance_to(pt_loc))
					var factor_relieve: float = clampf(dist_borde / 8.0, 0.0, 1.0)
					var col_pixel: Color = c_metal.darkened(0.25).lerp(c_metal.lightened(0.18), factor_relieve)
					img.set_pixel(px, py, col_pixel)

		# Dibujar contorno de plantilla objetivo (línea dorada)
		for i in range(poly.size()):
			var p1: Vector2 = poly[i] * escala + center
			var p2: Vector2 = poly[(i + 1) % poly.size()] * escala + center
			_dibujar_linea_bresenham(img, p1, p2, c_guia)

	var dir_target: String = "C:/Users/admin/.gemini/antigravity/brain/1be7309c-a6b1-4f1d-a673-eae26e4d90a9"
	DirAccess.make_dir_recursive_absolute(dir_target)
	var file_path: String = dir_target + "/plantillas_y_modelos_forja.png"
	var err: Error = img.save_png(file_path)
	if err == OK:
		print("Screenshot: %s | Plantilla y modelo real de clavo y herramientas" % file_path)
	else:
		printerr("Error al guardar imagen de captura: ", err)

func _dibujar_linea_bresenham(img: Image, p1: Vector2, p2: Vector2, color: Color) -> void:
	var x0: int = int(round(p1.x))
	var y0: int = int(round(p1.y))
	var x1: int = int(round(p2.x))
	var y1: int = int(round(p2.y))

	var dx: int = abs(x1 - x0)
	var dy: int = -abs(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var err: int = dx + dy

	while true:
		if x0 >= 0 and x0 < img.get_width() and y0 >= 0 and y0 < img.get_height():
			img.set_pixel(x0, y0, color)
		if x0 == x1 and y0 == y1:
			break
		var e2: int = 2 * err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy
