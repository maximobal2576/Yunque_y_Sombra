# test_pueblo_cama_noche.gd
# Test headless para validar:
# 1. Corrección del bug de teletransporte en el pueblo (SenderoLaderaHerreria / CalleCentralNorte en (640, 525))
# 2. Interacción con la Cama: Diálogo diegético con elección entre Esperar a la Noche o Dormir hasta Mañana
# 3. Activación y avance reactivo del Tutorial de Noche / Mina en GuiaTutorial
# 4. Descanso directo cuando ya es de noche (hour >= 17)
extends SceneTree

var total_assertions: int = 0
var passed_assertions: int = 0
var failed_assertions: int = 0

func _init() -> void:
	call_deferred("_run_tests")

func assert_true(condition: bool, message: String) -> void:
	total_assertions += 1
	if condition:
		passed_assertions += 1
		print("  [PASS] %s" % message)
	else:
		failed_assertions += 1
		printerr("  [FAIL] %s" % message)

func assert_eq(val1, val2, message: String) -> void:
	assert_true(val1 == val2, "%s (Esperado: %s, Obtenido: %s)" % [message, str(val2), str(val1)])

func _run_tests() -> void:
	print("================================================================================")
	print("🌙 EJECUTANDO TEST SUITE: PUEBLO, CAMA NOCHE/DÍA Y TUTORIAL DE MINA")
	print("================================================================================")

	var town_scene: PackedScene = load("res://src/scenes/levels/GreyboxTown.tscn")
	assert_true(town_scene != null, "Escena GreyboxTown.tscn cargada exitosamente")

	var town: Node2D = town_scene.instantiate() as Node2D
	root.add_child(town)
	await process_frame
	await process_frame

	var gm: Node = root.get_node_or_null("GameManager")
	assert_true(gm != null, "GameManager presente")
	var tm: Node = root.get_node_or_null("TimeManager")
	assert_true(tm != null, "TimeManager presente")

	# ==============================================================================
	# [TEST 1] AISLAMIENTO FÍSICO INICIAL EN EXTERIOR
	# ==============================================================================
	print("\n[TEST 1] Verificación de aislamiento físico inicial en EXTERIOR...")
	assert_eq(town.current_zone, town.Zone.EXTERIOR, "Zona inicial es EXTERIOR")
	assert_true(town.pueblo_exterior.visible, "Pueblo exterior es visible")
	assert_true(not town.interior_casa.visible, "Interior casa está oculto")

	# Verificar que TriggerPuertaSur tiene monitoring = false en EXTERIOR
	assert_true(not town.trigger_salida_casa.monitoring, "TriggerPuertaSur tiene monitoring deshabilitado en EXTERIOR")
	assert_true(not town.trigger_puerta_taller.monitoring, "TriggerPuertaTaller tiene monitoring deshabilitado en EXTERIOR")

	# ==============================================================================
	# [TEST 2] CORRECCIÓN BUG DE TELETRANSPORTE AL CAMINAR POR CALLE CENTRAL / DIAGONAL
	# ==============================================================================
	print("\n[TEST 2] Verificación de ausencia de teletransporte en (640, 525) y sendero diagonal...")
	# Simular salida del taller y casa:
	town.jugador.global_position = town.SPAWN_WORKSHOP_THRESHOLD
	town.set_active_zone(town.Zone.PASILLO, true)
	await process_frame

	# Salir de la casa a la calle
	town._on_house_exit_entered(town.jugador)
	await process_frame
	assert_eq(town.current_zone, town.Zone.EXTERIOR, "Jugador sale a la calle (Zona EXTERIOR)")
	assert_eq(town.jugador.global_position, town.SPAWN_FRONT_OF_HOUSE, "Jugador spawnea frente a la herrería (1040, 360)")

	# El jugador camina por la diagonal hacia el final del camino principal cruzando (640, 525)
	# Coordenada exacta donde antes se disparaba TriggerPuertaSur
	var pos_peligrosa: Vector2 = Vector2(640, 525)
	town.jugador.global_position = pos_peligrosa
	await process_frame
	await process_frame

	assert_eq(town.jugador.global_position, pos_peligrosa, "Jugador NO fue teletransportado al pisar (640, 525)")
	assert_eq(town.current_zone, town.Zone.EXTERIOR, "Zona se mantiene 100% en EXTERIOR")
	assert_true(not town.trigger_salida_casa.monitoring, "TriggerPuertaSur sigue completamente inerte en exterior")

	# ==============================================================================
	# [TEST 3] ENTRADA A LA CASA Y VERIFICACIÓN DE DIÁLOGO DE LA CAMA DE DÍA
	# ==============================================================================
	print("\n[TEST 3] Interacción con la Cama durante el día (hour < 17)...")
	# Reubicar en dormitorio frente a la cama
	town._enter_house_from_exterior()
	town.set_active_zone(town.Zone.DORMITORIO, true)
	town.jugador.global_position = town.SPAWN_BEDROOM
	tm.hour = 10
	tm.minute = 30
	await process_frame

	assert_eq(town.current_zone, town.Zone.DORMITORIO, "Jugador está en DORMITORIO")
	assert_true(town.trigger_salida_casa.monitoring, "TriggerPuertaSur se reactiva dentro de la casa")

	# Interactuar con la cama de día
	town.area_cama.interact()
	await process_frame

	assert_true(town.capa_dialogo_cama != null, "CapaDialogoCama fue instanciada")
	assert_true(town.capa_dialogo_cama.visible, "Panel de diálogo de cama está VISIBLE de día")
	assert_eq(tm.day, 1, "TimeManager NO avanzó el día directamente")
	assert_eq(tm.hour, 10, "Hora se mantiene intacta mientras el panel está abierto")

	# Probar botón Cancelar
	town.boton_opcion_cancelar.pressed.emit()
	await process_frame
	assert_true(not town.capa_dialogo_cama.visible, "Botón Cancelar cierra el diálogo de cama")

	# ==============================================================================
	# [TEST 4] ELECCIÓN: ESPERAR HASTA LA NOCHE Y ACTIVAR TUTORIAL DE MINA
	# ==============================================================================
	print("\n[TEST 4] Elección 'Esperar hasta la noche (Ir a la mina)' y activación de GuiaTutorial...")
	town.area_cama.interact()
	await process_frame
	assert_true(town.capa_dialogo_cama.visible, "Diálogo abierto nuevamente")

	# Presionar botón "Esperar hasta la noche"
	town.boton_opcion_noche.pressed.emit()
	await process_frame
	await process_frame

	assert_true(not town.capa_dialogo_cama.visible, "Diálogo se cierra tras elegir esperar a la noche")
	assert_eq(tm.hour, 17, "TimeManager avanzó a las 17:00")
	assert_eq(tm.get_phase_name(), "NOCTURNA (Exploración & Mina)", "Fase horaria cambió a NOCTURNA")
	assert_true(town.pueblo_exterior.modulate != Color.WHITE, "Atmósfera nocturna aplicada al pueblo")

	# Verificar GuiaTutorial en Paso 11
	var guia: Node = town.guia_tutorial
	assert_true(guia != null, "GuiaTutorial presente en la escena")
	assert_true(guia.visible, "GuiaTutorial es visible")
	assert_true(guia.tutorial_activo, "Tutorial está activo")
	assert_eq(guia.paso_actual, 11, "GuiaTutorial avanzó inmediatamente al Paso 11 (Expedición Nocturna a la Mina)")

	# ==============================================================================
	# [TEST 5] ENTRADA A LA MINA Y AVANCE REACTIVO DEL TUTORIAL (EXTRACCIÓN DE MENAS)
	# ==============================================================================
	print("\n[TEST 5] Entrada a la Mina y avance reactivo al extraer mineral...")
	town.area_mina.interact()
	await process_frame
	assert_eq(town.current_zone, town.Zone.CAVERNAS_MINA, "Jugador descendió a CAVERNAS_MINA")

	# Simular extracción de mineral en MinaSubterranea
	if is_instance_valid(town.mina_subterranea):
		town.mina_subterranea.mineral_extraido.emit("hierro_dulce", 2)
		await process_frame
		assert_eq(guia.paso_actual, 12, "Tutorial avanzó reactivamente al Paso 12 (Barriles de Acopio Minero)")

	# Simular salida de la mina
	town._on_mine_exit_requested()
	await process_frame
	assert_eq(town.current_zone, town.Zone.MINA, "Jugador regresa al Acceso a la Mina")

	# ==============================================================================
	# [TEST 6] INTERACCIÓN CON LA CAMA DE NOCHE: DESCANSO DIRECTO
	# ==============================================================================
	print("\n[TEST 6] Interacción con la Cama siendo de noche (hour >= 17) -> Descanso directo...")
	town.set_active_zone(town.Zone.DORMITORIO, true)
	town.jugador.global_position = town.SPAWN_BEDROOM
	tm.hour = 21 # 21:00 PM (Noche)
	await process_frame

	var resumen_recibido: Dictionary = {}
	var conexion_resumen: Callable = func(info: Dictionary) -> void:
		resumen_recibido = info
	tm.daily_summary_requested.connect(conexion_resumen)

	town.area_cama.interact()
	# TimeManager.sleep_voluntarily() usa un timer de 0.08s en headless antes de start_new_day
	await create_timer(0.2).timeout
	await process_frame
	await process_frame

	print("  [DEBUG] resumen_recibido keys: ", resumen_recibido.keys(), " pantalla visible: ", town.pantalla_resumen_dia.visible)
	assert_true(resumen_recibido.size() > 0 or town.pantalla_resumen_dia.visible, "Se solicitó daily_summary_requested (PantallaResumenDia) directamente sin diálogo")
	assert_eq(tm.day, 2, "Avanzó al Día 2 exitosamente")
	assert_eq(tm.hour, 6, "Reloj reiniciado a las 06:00 AM")

	# ==============================================================================
	# [TEST 7] ELECCIÓN 'DORMIR HASTA MAÑANA' DESDE EL DIÁLOGO DIURNO
	# ==============================================================================
	print("\n[TEST 7] Elección 'Dormir hasta mañana' en el diálogo diurno...")
	tm.hour = 12 # Mediodía
	await process_frame
	town.area_cama.interact()
	await process_frame
	assert_true(town.capa_dialogo_cama.visible, "Diálogo abierto a las 12:00")

	resumen_recibido = {}
	town.boton_opcion_dormir.pressed.emit()
	# Await timer de sleep_voluntarily
	await create_timer(0.2).timeout
	await process_frame
	await process_frame

	assert_true(not town.capa_dialogo_cama.visible, "Diálogo cerrado tras elegir dormir")
	assert_true(resumen_recibido.size() > 0 or town.pantalla_resumen_dia.visible, "Se solicitó resumen diario para pasar al Día 3")
	assert_eq(tm.day, 3, "Avanzó al Día 3")

	print("\n" + "=".repeat(80))
	print("RESULTADOS TEST SUITE PUEBLO/CAMA/NOCHE: %d/%d aserciones aprobadas (%d fallos)" % [passed_assertions, total_assertions, failed_assertions])
	print("=".repeat(80))

	if failed_assertions == 0:
		print(">>> CERTIFICACIÓN FRENTE 4 100% EXITOSA <<<\n")
		quit(0)
	else:
		printerr(">>> TEST SUITE CON ERRORES: %d FALLOS <<<\n" % failed_assertions)
		quit(1)
