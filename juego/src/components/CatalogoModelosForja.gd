# CatalogoModelosForja.gd
# Catálogo Maestro Canónico de Plantillas de Deformación en Yunque y Modelos Visuales Procedurales
# Conforme a .agent/skills/herrero/SKILL.md, .agent/skills/direccion_de_arte/SKILL.md y .agent/skills/programador_godot/SKILL.md.
# Garantiza que CADA encargo ciudadano (clavo, perno, herradura, hacha, pico, daga, cuchillo, reja de arado,
# bisagras, zuncho, cerrojo, cascabel, cadenas, refuerzo, herraje, espada, trípode, llave) posea:
# 1. Una plantilla de extensión en el yunque geométrica y visualmente única (contorno objetivo).
# 2. Un modelo visual procedural auténtico e inequívoco en corte, templado, pulido y mostrador.
class_name CatalogoModelosForja
extends RefCounted

const NUM_SLICES: int = 24

static func identificar_tipo(nombre_item: String) -> String:
	var s: String = nombre_item.to_lower()
	if "clavo" in s:
		return "clavo"
	elif "herradura" in s:
		return "herradura"
	elif "hacha" in s:
		return "hacha"
	elif "pico" in s:
		return "pico"
	elif "daga" in s:
		return "daga"
	elif "cuchillo" in s:
		return "cuchillo"
	elif "reja" in s or "arado" in s or "azada" in s:
		return "reja_arado"
	elif "trípode" in s or "tripode" in s:
		return "tripode"
	elif "zuncho" in s or "fleje" in s:
		return "zuncho"
	elif "bisagra" in s or "gozne" in s:
		return "bisagras"
	elif "cascabel" in s or "campana" in s:
		return "cascabel"
	elif "cadena" in s or "eslabon" in s:
		return "cadenas"
	elif "cerrojo" in s or "traba" in s:
		return "cerrojo"
	elif "refuerzo" in s or "escuadra" in s:
		return "refuerzo"
	elif "herraje" in s:
		return "herraje"
	elif "espada" in s:
		return "espada"
	elif "llave" in s:
		return "llave"
	elif "bronce" in s and ("perno" in s or "pasador" in s):
		return "pasador_bronce"
	elif "perno" in s or "pasador" in s:
		return "perno"
	return "clavo"

static func obtener_datos_plantilla(nombre_item: String) -> Dictionary:
	var tipo: String = identificar_tipo(nombre_item)
	var half_width: float = 140.0
	var initial_half_width: float = 104.0
	var initial_thickness: float = 20.0
	var target_x: Array[float] = []
	var target_up: Array[float] = []
	var target_low: Array[float] = []
	var es_herradura: bool = (tipo == "herradura")

	for i in range(NUM_SLICES):
		var u: float = float(i) / float(NUM_SLICES - 1)
		var x: float = lerpf(-half_width, half_width, u)
		target_x.append(x)
		var sup: float = -10.0
		var inf: float = 10.0

		match tipo:
			"clavo":
				half_width = 140.0
				initial_half_width = 104.0
				initial_thickness = 20.0
				if u < 0.16:
					var h_cab: float = lerpf(22.0, 26.0, sin(u / 0.16 * PI * 0.7 + 0.2))
					sup = -h_cab
					inf = h_cab
				elif u < 0.25:
					var t_c: float = (u - 0.16) / 0.09
					var h_cuello: float = lerpf(25.0, 11.0, t_c)
					sup = -h_cuello
					inf = h_cuello
				elif u < 0.74:
					var t_v: float = (u - 0.25) / 0.49
					var h_v: float = lerpf(11.0, 8.5, t_v)
					sup = -h_v
					inf = h_v
				else:
					var t_p: float = (u - 0.74) / 0.26
					var h_p: float = lerpf(8.5, 1.8, t_p)
					sup = -h_p
					inf = h_p

			"perno":
				half_width = 138.0
				initial_half_width = 108.0
				initial_thickness = 26.0
				if u < 0.22:
					# Cabeza hexagonal forjada
					var h_cab: float = 25.5
					sup = -h_cab
					inf = h_cab
				elif u < 0.30:
					var t_c: float = (u - 0.22) / 0.08
					var h_c: float = lerpf(25.5, 16.0, t_c)
					sup = -h_c
					inf = h_c
				elif u < 0.80:
					# Cuerpo cilíndrico grueso y robusto de perno
					var t_b: float = (u - 0.30) / 0.50
					var h_b: float = lerpf(16.0, 14.5, t_b)
					sup = -h_b
					inf = h_b
				else:
					# Extremo con chaflán suave y remate biselado
					var t_e: float = (u - 0.80) / 0.20
					var h_e: float = lerpf(14.5, 11.0, t_e)
					sup = -h_e
					inf = h_e

			"pasador_bronce":
				half_width = 135.0
				initial_half_width = 102.0
				initial_thickness = 22.0
				if u < 0.18:
					# Cabeza de botón de bronce con ala de arandela
					var h_bot: float = lerpf(22.0, 24.5, sin(u / 0.18 * PI * 0.8))
					sup = -h_bot
					inf = h_bot
				elif u < 0.26:
					var t_cuello: float = (u - 0.18) / 0.08
					var h_c: float = lerpf(24.5, 13.0, t_cuello)
					sup = -h_c
					inf = h_c
				elif u < 0.84:
					sup = -13.0
					inf = 13.0
				else:
					var t_punta: float = (u - 0.84) / 0.16
					var h_p: float = lerpf(13.0, 7.5, t_punta)
					sup = -h_p
					inf = h_p

			"herradura":
				# Herradura arqueada en U
				half_width = 130.0
				initial_half_width = 96.0
				initial_thickness = 26.0
				# Rama superior (sup) y rama inferior (inf) con callos en los talones
				if u < 0.20:
					# Callo del talón izquierdo ensanchado
					sup = -36.0
					inf = 36.0
				elif u < 0.70:
					# Cuerpo arqueado de las dos ramas
					var arco_y: float = lerpf(38.0, 48.0, sin((u - 0.20) / 0.50 * PI))
					sup = -arco_y
					inf = arco_y
				else:
					# Punta delantera redondeada (toe / pestaña)
					var cierre: float = lerpf(46.0, 22.0, (u - 0.70) / 0.30)
					sup = -cierre
					inf = cierre

			"hacha":
				half_width = 142.0
				initial_half_width = 95.0
				initial_thickness = 24.0
				if u < 0.22:
					# Cabeza trasera martillo (poll) plana
					sup = -17.0
					inf = 17.0
				elif u < 0.36:
					# Cuello del ojo
					var t_n: float = (u - 0.22) / 0.14
					sup = lerpf(-17.0, -13.0, t_n)
					inf = lerpf(17.0, 13.0, t_n)
				elif u < 0.65:
					# Comienzo del ensanche de la hoja
					var t_w: float = (u - 0.36) / 0.29
					sup = lerpf(-13.0, -25.0, t_w)
					inf = lerpf(13.0, 32.0, t_w) # Barba del hacha cayendo
				else:
					# Gran filo curvado acampanado con barba pronunciada
					var t_f: float = (u - 0.65) / 0.35
					sup = lerpf(-25.0, -35.0, t_f)
					inf = lerpf(32.0, 46.0, t_f)

			"pico":
				half_width = 144.0
				initial_half_width = 100.0
				initial_thickness = 22.0
				if u < 0.35:
					# Brazo cónico izquierdo agudo de barreno
					var t_izq: float = u / 0.35
					var h_izq: float = lerpf(3.5, 14.0, t_izq)
					sup = -h_izq
					inf = h_izq
				elif u < 0.65:
					# Ojo central engrosado con collarín para el astil de madera
					var t_c: float = (u - 0.35) / 0.30
					var h_cen: float = lerpf(14.0, 24.0, sin(t_c * PI))
					sup = -h_cen
					inf = h_cen
				else:
					# Brazo cónico derecho terminado en púa de penetración opuesta
					var t_der: float = (u - 0.65) / 0.35
					var h_der: float = lerpf(14.0, 3.5, t_der)
					sup = -h_der
					inf = h_der

			"daga":
				half_width = 142.0
				initial_half_width = 98.0
				initial_thickness = 18.0
				if u < 0.15:
					# Espiga estrecha (tang)
					sup = -6.5
					inf = 6.5
				elif u < 0.25:
					# Gavilanes de la guarda cruciforme
					var t_g: float = (u - 0.15) / 0.10
					var h_g: float = lerpf(6.5, 34.0, sin(t_g * PI))
					sup = -h_g
					inf = h_g
				elif u < 0.34:
					# Recazo fuerte
					sup = -16.0
					inf = 16.0
				elif u < 0.85:
					# Hoja de doble filo simétrica
					var t_h: float = (u - 0.34) / 0.51
					var h_h: float = lerpf(16.0, 9.5, t_h)
					sup = -h_h
					inf = h_h
				else:
					# Punta aguda de penetración
					var t_p: float = (u - 0.85) / 0.15
					var h_p: float = lerpf(9.5, 1.8, t_p)
					sup = -h_p
					inf = h_p

			"cuchillo":
				half_width = 138.0
				initial_half_width = 96.0
				initial_thickness = 20.0
				if u < 0.18:
					# Espiga
					sup = -7.5
					inf = 7.5
				elif u < 0.24:
					# Virola / guarda corta
					sup = -15.0
					inf = 15.0
				elif u < 0.80:
					# Lomo recto arriba, panza curva de filo abajo (asimétrico)
					var t_filo: float = (u - 0.24) / 0.56
					sup = lerpf(-13.0, -12.0, t_filo)
					inf = lerpf(15.0, 26.0, sin(t_filo * PI * 0.85))
				else:
					# Punta drop-point
					var t_pt: float = (u - 0.80) / 0.20
					sup = lerpf(-12.0, -2.0, t_pt)
					inf = lerpf(22.0, 2.0, t_pt)

			"reja_arado":
				half_width = 140.0
				initial_half_width = 98.0
				initial_thickness = 24.0
				if u < 0.24:
					# Cubo de encaje al arado
					sup = -15.0
					inf = 15.0
				elif u < 0.42:
					var t_c: float = (u - 0.24) / 0.18
					sup = lerpf(-15.0, -18.0, t_c)
					inf = lerpf(15.0, 20.0, t_c)
				else:
					# Pala triangular ancha con corte diagonal
					var t_p: float = (u - 0.42) / 0.58
					sup = lerpf(-18.0, -26.0, t_p)
					inf = lerpf(20.0, 44.0, t_p) # Ala ancha de volteo

			"bisagras":
				half_width = 136.0
				initial_half_width = 98.0
				initial_thickness = 22.0
				if u < 0.18:
					# Cilindro para el perno del gozne
					sup = -22.5
					inf = 22.5
				elif u < 0.72:
					# Banda plana con festones
					var feston: float = 3.5 * sin((u - 0.18) / 0.54 * PI * 4.0)
					sup = -(15.5 + feston)
					inf = 15.5 + feston
				else:
					# Punta decorativa en lanza / flor de lis
					var t_l: float = (u - 0.72) / 0.28
					var h_lanza: float = lerpf(15.5, 26.0, sin(t_l * PI * 0.75))
					if t_l > 0.8:
						h_lanza = lerpf(h_lanza, 2.0, (t_l - 0.8) / 0.2)
					sup = -h_lanza
					inf = h_lanza

			"zuncho":
				half_width = 140.0
				initial_half_width = 110.0
				initial_thickness = 18.0
				# Fleje continuo uniforme con orejas redondeadas
				var grosor: float = 12.0
				if u < 0.10 or u > 0.90:
					grosor = 15.0
				sup = -grosor
				inf = grosor

			"cerrojo":
				half_width = 136.0
				initial_half_width = 104.0
				initial_thickness = 22.0
				# Pasador con dientes de traba superiores y uña de agarre
				var h_base: float = 14.0
				inf = h_base
				sup = -h_base
				if (u >= 0.30 and u <= 0.42) or (u >= 0.60 and u <= 0.72):
					sup = -23.0 # Dientes de traba
				if u < 0.12:
					sup = -18.0
					inf = 18.0
				if u > 0.88:
					inf = 28.0 # Tirador en L hacia abajo

			"cascabel":
				half_width = 125.0
				initial_half_width = 90.0
				initial_thickness = 24.0
				if u < 0.18:
					# Anilla
					sup = -9.0
					inf = 9.0
				elif u < 0.82:
					# Cuerpo esférico abombado
					var t_b: float = (u - 0.18) / 0.64
					var h_b: float = lerpf(9.0, 36.0, sin(t_b * PI))
					sup = -h_b
					inf = h_b
				else:
					sup = -12.0
					inf = 12.0

			"cadenas":
				half_width = 138.0
				initial_half_width = 100.0
				initial_thickness = 22.0
				# Tres eslabones entrelazados (abultamiento, cuello, abultamiento, cuello, abultamiento)
				var mod_eslabon: float = sin(u * PI * 5.0)
				var h_cad: float = lerpf(12.0, 22.0, absf(mod_eslabon))
				sup = -h_cad
				inf = h_cad

			"refuerzo":
				half_width = 134.0
				initial_half_width = 100.0
				initial_thickness = 24.0
				if u < 0.30:
					sup = -16.0
					inf = 16.0
				elif u < 0.65:
					# Escuadra central engrosada
					sup = -24.0
					inf = 28.0
				else:
					sup = -16.0
					inf = 16.0

			"herraje":
				half_width = 140.0
				initial_half_width = 100.0
				initial_thickness = 20.0
				var ondulacion: float = sin(u * PI * 3.5) * 4.0
				sup = -(13.0 + ondulacion)
				inf = 13.0 - ondulacion
				if u > 0.80:
					# Remate en voluta gótica
					sup = -26.0
					inf = 22.0

			"espada":
				half_width = 144.0
				initial_half_width = 96.0
				initial_thickness = 18.0
				if u < 0.14:
					# Espiga
					sup = -6.0
					inf = 6.0
				elif u < 0.22:
					# Cruz ancha
					sup = -36.0
					inf = 36.0
				elif u < 0.88:
					# Hoja recta estilizada
					var t_e: float = (u - 0.22) / 0.66
					var h_e: float = lerpf(15.0, 9.0, t_e)
					sup = -h_e
					inf = h_e
				else:
					var t_pe: float = (u - 0.88) / 0.12
					var h_pe: float = lerpf(9.0, 1.5, t_pe)
					sup = -h_pe
					inf = h_pe

			"llave":
				half_width = 130.0
				initial_half_width = 92.0
				initial_thickness = 20.0
				if u < 0.32:
					# Anilla / ojo de la llave
					var t_anilla: float = u / 0.32
					var h_anilla: float = lerpf(10.0, 28.0, sin(t_anilla * PI))
					sup = -h_anilla
					inf = h_anilla
				elif u < 0.72:
					# Tija o caña
					sup = -8.0
					inf = 8.0
				else:
					# Paletón con guardas dentadas
					sup = -24.0
					inf = 8.0

			_:
				# Clavo por defecto
				sup = -12.0
				inf = 12.0

		target_up.append(sup)
		target_low.append(inf)

	return {
		"tipo": tipo,
		"half_width": half_width,
		"initial_half_width": initial_half_width,
		"initial_thickness": initial_thickness,
		"target_x": target_x,
		"target_upper": target_up,
		"target_lower": target_low,
		"es_herradura": es_herradura
	}

## Retorna el polígono canónico objetivo para cada tipo de ítem
static func obtener_poligono_canonica(tipo_item: String) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	match tipo_item:
		"herradura":
			# Silueta real de herradura en U con callos de talón y arco abierto
			pts.append_array([
				Vector2(-95, -52), Vector2(-55, -58), Vector2(0, -56),
				Vector2(55, -46), Vector2(85, -24), Vector2(96, 0),
				Vector2(85, 24), Vector2(55, 46), Vector2(0, 56),
				Vector2(-55, 58), Vector2(-95, 52), Vector2(-102, 42),
				Vector2(-94, 28), Vector2(-50, 32), Vector2(0, 30),
				Vector2(42, 20), Vector2(52, 0), Vector2(42, -20),
				Vector2(0, -30), Vector2(-50, -32), Vector2(-94, -28),
				Vector2(-102, -42)
			])
		"hacha":
			pts.append_array([
				Vector2(-135, -16), Vector2(-105, -16), Vector2(-65, -13),
				Vector2(-15, -22), Vector2(65, -34), Vector2(136, -36),
				Vector2(148, -14), Vector2(152, 10), Vector2(146, 32),
				Vector2(136, 46), Vector2(65, 34), Vector2(-15, 22),
				Vector2(-65, 13), Vector2(-105, 16), Vector2(-135, 16)
			])
		"pico":
			pts.append_array([
				Vector2(-146, 0), Vector2(-110, -8), Vector2(-65, -14),
				Vector2(-20, -22), Vector2(0, -24), Vector2(20, -22),
				Vector2(65, -14), Vector2(110, -8), Vector2(146, 0),
				Vector2(110, 8), Vector2(65, 14), Vector2(20, 22),
				Vector2(0, 24), Vector2(-20, 22), Vector2(-65, 14),
				Vector2(-110, 8)
			])
		"daga":
			pts.append_array([
				Vector2(-138, -6), Vector2(-105, -6), Vector2(-105, -34),
				Vector2(-85, -34), Vector2(-85, -16), Vector2(-10, -14),
				Vector2(65, -10), Vector2(115, -6), Vector2(146, 0),
				Vector2(115, 6), Vector2(65, 10), Vector2(-10, 14),
				Vector2(-85, 16), Vector2(-85, 34), Vector2(-105, 34),
				Vector2(-105, 6), Vector2(-138, 6)
			])
		"cuchillo":
			pts.append_array([
				Vector2(-135, -7), Vector2(-95, -7), Vector2(-95, -15),
				Vector2(-82, -15), Vector2(-20, -13), Vector2(55, -12),
				Vector2(115, -9), Vector2(142, 0), Vector2(125, 14),
				Vector2(85, 24), Vector2(20, 26), Vector2(-45, 21),
				Vector2(-82, 15), Vector2(-95, 15), Vector2(-95, 7),
				Vector2(-135, 7)
			])
		"perno", "pasador_bronce":
			pts.append_array([
				Vector2(-136, -18), Vector2(-130, -25), Vector2(-95, -25),
				Vector2(-90, -15), Vector2(85, -14), Vector2(132, -10),
				Vector2(138, 0), Vector2(132, 10), Vector2(85, 14),
				Vector2(-90, 15), Vector2(-95, 25), Vector2(-130, 25),
				Vector2(-136, 18)
			])
		"reja_arado":
			pts.append_array([
				Vector2(-136, -14), Vector2(-85, -15), Vector2(-25, -18),
				Vector2(55, -25), Vector2(142, 0), Vector2(105, 32),
				Vector2(45, 44), Vector2(-15, 38), Vector2(-85, 20),
				Vector2(-136, 14)
			])
		"bisagras":
			pts.append_array([
				Vector2(-136, -22), Vector2(-108, -22), Vector2(-95, -16),
				Vector2(-50, -18), Vector2(0, -15), Vector2(55, -17),
				Vector2(95, -26), Vector2(142, 0), Vector2(95, 26),
				Vector2(55, 17), Vector2(0, 15), Vector2(-50, 18),
				Vector2(-95, 16), Vector2(-108, 22), Vector2(-136, 22)
			])
		"zuncho":
			pts.append_array([
				Vector2(-138, -14), Vector2(-110, -12), Vector2(110, -12),
				Vector2(138, -14), Vector2(142, 0), Vector2(138, 14),
				Vector2(110, 12), Vector2(-110, 12), Vector2(-138, 14),
				Vector2(-142, 0)
			])
		"cerrojo":
			pts.append_array([
				Vector2(-134, -18), Vector2(-115, -18), Vector2(-115, -13),
				Vector2(-55, -13), Vector2(-55, -24), Vector2(-25, -24),
				Vector2(-25, -13), Vector2(30, -13), Vector2(30, -24),
				Vector2(60, -24), Vector2(60, -13), Vector2(125, -13),
				Vector2(134, -13), Vector2(134, 28), Vector2(116, 28),
				Vector2(116, 13), Vector2(-115, 13), Vector2(-115, 18),
				Vector2(-134, 18)
			])
		"cascabel":
			pts.append_array([
				Vector2(-124, -8), Vector2(-95, -8), Vector2(-75, -24),
				Vector2(-25, -36), Vector2(25, -36), Vector2(75, -24),
				Vector2(110, -12), Vector2(118, 0), Vector2(110, 12),
				Vector2(75, 24), Vector2(25, 36), Vector2(-25, 36),
				Vector2(-75, 24), Vector2(-95, 8), Vector2(-124, 8)
			])
		"cadenas":
			pts.append_array([
				Vector2(-136, -20), Vector2(-95, -22), Vector2(-60, -11),
				Vector2(-25, -22), Vector2(25, -22), Vector2(60, -11),
				Vector2(95, -22), Vector2(136, -20), Vector2(144, 0),
				Vector2(136, 20), Vector2(95, 22), Vector2(60, 11),
				Vector2(25, 22), Vector2(-25, 22), Vector2(-60, 11),
				Vector2(-95, 22), Vector2(-136, 20), Vector2(-144, 0)
			])
		"refuerzo":
			pts.append_array([
				Vector2(-132, -16), Vector2(-45, -16), Vector2(0, -25),
				Vector2(55, -25), Vector2(132, -15), Vector2(132, 15),
				Vector2(55, 25), Vector2(0, 25), Vector2(-45, 16),
				Vector2(-132, 16)
			])
		"herraje":
			pts.append_array([
				Vector2(-138, -12), Vector2(-45, -16), Vector2(25, -12),
				Vector2(85, -26), Vector2(138, -24), Vector2(144, 0),
				Vector2(138, 22), Vector2(85, 22), Vector2(25, 12),
				Vector2(-45, 16), Vector2(-138, 12)
			])
		"espada":
			pts.append_array([
				Vector2(-142, -5), Vector2(-105, -5), Vector2(-105, -36),
				Vector2(-86, -36), Vector2(-86, -14), Vector2(45, -11),
				Vector2(115, -7), Vector2(148, 0), Vector2(115, 7),
				Vector2(45, 11), Vector2(-86, 14), Vector2(-86, 36),
				Vector2(-105, 36), Vector2(-105, 5), Vector2(-142, 5)
			])
		"llave":
			pts.append_array([
				Vector2(-128, -10), Vector2(-115, -26), Vector2(-75, -26),
				Vector2(-60, -8), Vector2(55, -8), Vector2(55, -24),
				Vector2(115, -24), Vector2(115, -8), Vector2(125, -8),
				Vector2(125, 8), Vector2(55, 8), Vector2(-60, 8),
				Vector2(-75, 26), Vector2(-115, 26), Vector2(-128, 10)
			])
		_:
			# Clavo canónico de forja
			pts.append_array([
				Vector2(-146, 0), Vector2(-140, -18), Vector2(-124, -25),
				Vector2(-95, -25), Vector2(-88, -11), Vector2(65, -8.5),
				Vector2(146, 0), Vector2(65, 8.5), Vector2(-88, 11),
				Vector2(-95, 25), Vector2(-124, 25), Vector2(-140, 18)
			])
	return pts

## Construye el polígono dinámico en el yunque a partir de las tajadas y offsets deformados por los martillazos
static func construir_poligono_yunque(tipo_item: String, slice_x: Array[float], upper_offsets: Array[float], lower_offsets: Array[float]) -> PackedVector2Array:
	var n: int = slice_x.size()
	if n < 2 or upper_offsets.size() != n or lower_offsets.size() != n:
		return obtener_poligono_canonica(tipo_item)

	var points: PackedVector2Array = PackedVector2Array()

	if tipo_item == "herradura":
		# Herradura: la deformación en X abre/estira el arco y los offsets superior/inferior calibran el grosor de las ramas
		var x_talon: float = slice_x[0]
		var x_punta: float = slice_x[n - 1]
		var semigrosor_rama: float = 14.0

		# 1. Rama superior exterior: desde el callo del talón izquierdo hasta la punta delantera
		for i in range(n):
			var u: float = float(i) / float(n - 1)
			var sx: float = slice_x[i]
			var y_ext: float = upper_offsets[i]
			# Suavizado de arco exterior
			points.append(Vector2(sx, y_ext))

		# Cierre del arco exterior delantero (toe)
		points.append(Vector2(x_punta + 8.0, 0.0))

		# 2. Rama inferior exterior: desde la punta delantera hasta el callo del talón inferior
		for i in range(n - 1, -1, -1):
			var sx: float = slice_x[i]
			var y_ext: float = lower_offsets[i]
			points.append(Vector2(sx, y_ext))

		# 3. Callo del talón inferior (engrosamiento del talón izquierdo abajo)
		var y_inf_0: float = lower_offsets[0]
		points.append(Vector2(x_talon - 8.0, y_inf_0 - 5.0))
		points.append(Vector2(x_talon - 4.0, y_inf_0 - semigrosor_rama * 1.5))

		# 4. Rama inferior interior: corre de regreso hacia el interior de la punta
		for i in range(n):
			var sx: float = lerpf(x_talon + 6.0, x_punta - 34.0, float(i) / float(n - 1))
			var y_int: float = lower_offsets[i] * 0.54
			points.append(Vector2(sx, y_int))

		# Vértice interior del arco delantero
		points.append(Vector2(x_punta - 32.0, 0.0))

		# 5. Rama superior interior: corre desde el interior de la punta de vuelta al talón superior
		for i in range(n - 1, -1, -1):
			var sx: float = lerpf(x_talon + 6.0, x_punta - 34.0, float(i) / float(n - 1))
			var y_int: float = upper_offsets[i] * 0.54
			points.append(Vector2(sx, y_int))

		# 6. Callo del talón superior
		var y_sup_0: float = upper_offsets[0]
		points.append(Vector2(x_talon - 4.0, y_sup_0 + semigrosor_rama * 1.5))
		points.append(Vector2(x_talon - 8.0, y_sup_0 + 5.0))

		return points

	# Para todos los demás objetos: construcción a partir de las tajadas con remates específicos de oficio
	var x_izq: float = slice_x[0]
	var y_c_izq: float = (upper_offsets[0] + lower_offsets[0]) * 0.5
	var h_izq: float = (lower_offsets[0] - upper_offsets[0]) * 0.5

	match tipo_item:
		"clavo":
			# Cabeza piramidal de 3 facetas recalcada a la izquierda
			points.append(Vector2(x_izq - minf(11.0, h_izq * 0.45), y_c_izq + h_izq * 0.45))
			points.append(Vector2(x_izq - minf(13.5, h_izq * 0.55), y_c_izq))
			points.append(Vector2(x_izq - minf(11.0, h_izq * 0.45), y_c_izq - h_izq * 0.45))
		"hacha":
			# Cabeza martillo (poll) plana y maciza
			points.append(Vector2(x_izq - 8.0, lower_offsets[0]))
			points.append(Vector2(x_izq - 8.0, upper_offsets[0]))
		"pico":
			# Punta cónica de barreno izquierda
			points.append(Vector2(x_izq - 14.0, y_c_izq))
		"daga", "espada":
			# Pomo y espiga
			points.append(Vector2(x_izq - 10.0, y_c_izq))
		"cuchillo":
			# Remate de espiga
			points.append(Vector2(x_izq - 6.0, upper_offsets[0]))
			points.append(Vector2(x_izq - 6.0, lower_offsets[0]))
		"perno", "pasador_bronce":
			# Cara hexagonal plana de la cabeza
			points.append(Vector2(x_izq - 7.0, y_c_izq + h_izq * 0.5))
			points.append(Vector2(x_izq - 9.0, y_c_izq))
			points.append(Vector2(x_izq - 7.0, y_c_izq - h_izq * 0.5))
		"bisagras":
			# Cilindro redondeado del gozne
			points.append(Vector2(x_izq - 8.0, y_c_izq + h_izq * 0.8))
			points.append(Vector2(x_izq - 12.0, y_c_izq))
			points.append(Vector2(x_izq - 8.0, y_c_izq - h_izq * 0.8))
		_:
			points.append(Vector2(x_izq - 6.0, y_c_izq))

	# Perfil superior desde izquierda a derecha
	for i in range(n):
		points.append(Vector2(slice_x[i], upper_offsets[i]))

	# Remate derecho (punta o filo)
	var x_der: float = slice_x[n - 1]
	var y_c_der: float = (upper_offsets[n - 1] + lower_offsets[n - 1]) * 0.5
	var h_der: float = (lower_offsets[n - 1] - upper_offsets[n - 1]) * 0.5

	match tipo_item:
		"clavo", "daga", "espada", "pico":
			# Punta aguda de penetración
			points.append(Vector2(x_der + clampf(16.0 - h_der * 0.5, 6.0, 16.0), y_c_der))
		"hacha":
			# Filo acampanado convexo en arco de corte
			points.append(Vector2(x_der + 12.0, y_c_der - h_der * 0.4))
			points.append(Vector2(x_der + 14.5, y_c_der))
			points.append(Vector2(x_der + 12.0, y_c_der + h_der * 0.4))
		"cuchillo":
			# Punta drop-point
			points.append(Vector2(x_der + 8.0, y_c_der))
		"perno", "pasador_bronce":
			# Remate biselado y achaflanado suave
			points.append(Vector2(x_der + 5.0, y_c_der))
		"bisagras":
			# Punta ornamental en lanza
			points.append(Vector2(x_der + 10.0, y_c_der))
		_:
			points.append(Vector2(x_der + 6.0, y_c_der))

	# Perfil inferior desde derecha a izquierda
	for i in range(n - 1, -1, -1):
		points.append(Vector2(slice_x[i], lower_offsets[i]))

	return points

## Retorna los puntos para dibujar la guía objetivo punteada en el yunque
static func obtener_puntos_guia_yunque(tipo_item: String, target_x: Array[float], target_upper: Array[float], target_lower: Array[float]) -> PackedVector2Array:
	var n: int = target_x.size()
	if n < 2:
		return PackedVector2Array()

	if tipo_item == "herradura":
		var pts_h: PackedVector2Array = obtener_poligono_canonica("herradura")
		var cerrado: PackedVector2Array = pts_h.duplicate()
		if cerrado.size() > 0:
			cerrado.append(cerrado[0])
		return cerrado

	var pts: PackedVector2Array = PackedVector2Array()
	var x0: float = target_x[0]
	var h0: float = absf(target_lower[0])

	pts.append(Vector2(x0 - 10.0, h0 * 0.45))
	pts.append(Vector2(x0 - 12.0, 0.0))
	pts.append(Vector2(x0 - 10.0, -h0 * 0.45))

	for i in range(n):
		pts.append(Vector2(target_x[i], target_upper[i]))

	var xn: float = target_x[n - 1]
	var hn: float = absf(target_lower[n - 1])
	if tipo_item == "hacha":
		pts.append(Vector2(xn + 12.0, -hn * 0.3))
		pts.append(Vector2(xn + 14.5, 0.0))
		pts.append(Vector2(xn + 12.0, hn * 0.3))
	else:
		pts.append(Vector2(xn + 14.0, 0.0))

	for i in range(n - 1, -1, -1):
		pts.append(Vector2(target_x[i], target_lower[i]))

	pts.append(Vector2(x0 - 10.0, h0 * 0.45))
	return pts

## Construye la geometría de entrega enriquecida con múltiples capas físicas y detalles de oficio medieval
static func construir_detalles_pieza_mesada(tipo_item: String, poly: PackedVector2Array, color_metal: Color) -> Array[Node2D]:
	var nodos_hijos: Array[Node2D] = []
	var col_brillo: Color = color_metal.lightened(0.36)
	var col_sombra: Color = color_metal.darkened(0.42)
	var col_profundo: Color = Color(0.12, 0.10, 0.08, 0.95)

	match tipo_item:
		"clavo":
			# Facetas de la cabeza piramidal recalcada
			var facetas: Line2D = Line2D.new()
			facetas.name = "DetalleCabezaClavo"
			facetas.width = 1.8
			facetas.default_color = col_brillo
			facetas.add_point(Vector2(-144, 0))
			facetas.add_point(Vector2(-112, 0))
			facetas.add_point(Vector2(-124, -22))
			facetas.add_point(Vector2(-112, 0))
			facetas.add_point(Vector2(-124, 22))
			nodos_hijos.append(facetas)

			# Arista longitudinal forjada de la espiga
			var arista: Line2D = Line2D.new()
			arista.name = "AristaEspigaClavo"
			arista.width = 1.6
			arista.default_color = col_brillo
			arista.add_point(Vector2(-90, 0))
			arista.add_point(Vector2(138, 0))
			nodos_hijos.append(arista)

		"herradura":
			# Acanaladura interior (fullering) con 6 claveras rectangulares oscuras
			var surco: Line2D = Line2D.new()
			surco.name = "SurcoAcanaladura"
			surco.width = 3.2
			surco.default_color = col_sombra
			surco.add_point(Vector2(-85, -45))
			surco.add_point(Vector2(-20, -50))
			surco.add_point(Vector2(45, -38))
			surco.add_point(Vector2(75, 0))
			surco.add_point(Vector2(45, 38))
			surco.add_point(Vector2(-20, 50))
			surco.add_point(Vector2(-85, 45))
			nodos_hijos.append(surco)

			# 6 claveras (agujeros para los clavos de herrar)
			var pos_claveras: Array[Vector2] = [
				Vector2(-70, -46), Vector2(-25, -49), Vector2(30, -41),
				Vector2(30, 41), Vector2(-25, 49), Vector2(-70, 46)
			]
			for idx in range(pos_claveras.size()):
				var p: Vector2 = pos_claveras[idx]
				var clavera: Polygon2D = Polygon2D.new()
				clavera.name = "Clavera_%d" % idx
				clavera.color = col_profundo
				clavera.polygon = PackedVector2Array([
					p + Vector2(-3, -2), p + Vector2(3, -2),
					p + Vector2(3, 2), p + Vector2(-3, 2)
				])
				nodos_hijos.append(clavera)

			# Pestaña delantera (toe clip)
			var pestana: Line2D = Line2D.new()
			pestana.name = "PestanaToeClip"
			pestana.width = 2.4
			pestana.default_color = col_brillo
			pestana.add_point(Vector2(88, -12))
			pestana.add_point(Vector2(95, 0))
			pestana.add_point(Vector2(88, 12))
			nodos_hijos.append(pestana)

		"hacha":
			# Ojo ovalado del mango
			var ojo: Polygon2D = Polygon2D.new()
			ojo.name = "OjoHacha"
			ojo.color = col_profundo
			ojo.polygon = PackedVector2Array([
				Vector2(-105, -7), Vector2(-80, -7),
				Vector2(-75, 0), Vector2(-80, 7),
				Vector2(-105, 7), Vector2(-110, 0)
			])
			nodos_hijos.append(ojo)

			# Bisel afilado del filo cortante
			var filo: Line2D = Line2D.new()
			filo.name = "FiloAfiladoHacha"
			filo.width = 2.5
			filo.default_color = Color(0.96, 0.98, 1.0, 0.95)
			filo.add_point(Vector2(132, -34))
			filo.add_point(Vector2(146, -14))
			filo.add_point(Vector2(150, 10))
			filo.add_point(Vector2(144, 30))
			filo.add_point(Vector2(134, 44))
			nodos_hijos.append(filo)

		"pico":
			# Ojo central reforzado
			var ojo_p: Polygon2D = Polygon2D.new()
			ojo_p.name = "OjoPico"
			ojo_p.color = col_profundo
			ojo_p.polygon = PackedVector2Array([
				Vector2(-12, -14), Vector2(12, -14),
				Vector2(14, 0), Vector2(12, 14),
				Vector2(-12, 14), Vector2(-14, 0)
			])
			nodos_hijos.append(ojo_p)

			# Nervadura reforzada en ambos brazos
			var nervio: Line2D = Line2D.new()
			nervio.name = "NervioPico"
			nervio.width = 1.8
			nervio.default_color = col_brillo
			nervio.add_point(Vector2(-138, 0))
			nervio.add_point(Vector2(-16, 0))
			nervio.add_point(Vector2(16, 0))
			nervio.add_point(Vector2(138, 0))
			nodos_hijos.append(nervio)

		"daga":
			# Acanaladura central (fuller)
			var acanaladura: Line2D = Line2D.new()
			acanaladura.name = "AcanaladuraDaga"
			acanaladura.width = 2.4
			acanaladura.default_color = col_sombra
			acanaladura.add_point(Vector2(-80, 0))
			acanaladura.add_point(Vector2(110, 0))
			nodos_hijos.append(acanaladura)

			# Nervio central brillante sobre la acanaladura
			var nervio_d: Line2D = Line2D.new()
			nervio_d.name = "NervioCentralDaga"
			nervio_d.width = 1.2
			nervio_d.default_color = col_brillo
			nervio_d.add_point(Vector2(-76, 0))
			nervio_d.add_point(Vector2(135, 0))
			nodos_hijos.append(nervio_d)

			# Remaches de la guarda
			var guarda_l: Line2D = Line2D.new()
			guarda_l.name = "LineaGuardaDaga"
			guarda_l.width = 2.0
			guarda_l.default_color = col_brillo
			guarda_l.add_point(Vector2(-95, -30))
			guarda_l.add_point(Vector2(-95, 30))
			nodos_hijos.append(guarda_l)

		"cuchillo":
			# Línea de bisel de afilado
			var l_filo: Line2D = Line2D.new()
			l_filo.name = "BiselFiloCuchillo"
			l_filo.width = 1.8
			l_filo.default_color = Color(0.96, 0.98, 1.0, 0.9)
			l_filo.add_point(Vector2(-75, 12))
			l_filo.add_point(Vector2(20, 20))
			l_filo.add_point(Vector2(85, 18))
			l_filo.add_point(Vector2(135, 0))
			nodos_hijos.append(l_filo)

			# Remaches de empuñadura en la espiga
			for px in [-120.0, -105.0]:
				var remache: Polygon2D = Polygon2D.new()
				remache.name = "RemacheTang_%.0f" % px
				remache.color = Color(0.85, 0.65, 0.25)
				remache.polygon = PackedVector2Array([
					Vector2(px - 2.5, -2.5), Vector2(px + 2.5, -2.5),
					Vector2(px + 2.5, 2.5), Vector2(px - 2.5, 2.5)
				])
				nodos_hijos.append(remache)

		"perno", "pasador_bronce":
			# Anillos de rosca / estrías en el cuerpo
			var roscas: Line2D = Line2D.new()
			roscas.name = "RoscaPerno"
			roscas.width = 1.4
			roscas.default_color = col_sombra
			for rx in [30.0, 50.0, 70.0, 90.0, 110.0]:
				roscas.add_point(Vector2(rx, -11))
				roscas.add_point(Vector2(rx, 11))
			nodos_hijos.append(roscas)

			# Orificio pasante de chaveta en la punta
			var agujero: Polygon2D = Polygon2D.new()
			agujero.name = "AgujeroChaveta"
			agujero.color = col_profundo
			agujero.polygon = PackedVector2Array([
				Vector2(118, -3.5), Vector2(124, -3.5),
				Vector2(124, 3.5), Vector2(118, 3.5)
			])
			nodos_hijos.append(agujero)

		"reja_arado":
			# Boca del encaje del timón
			var boca: Polygon2D = Polygon2D.new()
			boca.name = "BocaEncajeArado"
			boca.color = col_profundo
			boca.polygon = PackedVector2Array([
				Vector2(-130, -9), Vector2(-110, -9),
				Vector2(-110, 9), Vector2(-130, 9)
			])
			nodos_hijos.append(boca)

			# Filo de penetración en tierra
			var filo_r: Line2D = Line2D.new()
			filo_r.name = "FiloRejaArado"
			filo_r.width = 2.2
			filo_r.default_color = Color(0.96, 0.98, 1.0, 0.9)
			filo_r.add_point(Vector2(-10, 34))
			filo_r.add_point(Vector2(45, 40))
			filo_r.add_point(Vector2(100, 28))
			filo_r.add_point(Vector2(138, 0))
			nodos_hijos.append(filo_r)

		"bisagras":
			# Nudillo articulado cilíndrico
			var perno_gozne: Line2D = Line2D.new()
			perno_gozne.name = "PernoGozne"
			perno_gozne.width = 2.8
			perno_gozne.default_color = col_brillo
			perno_gozne.add_point(Vector2(-128, -20))
			perno_gozne.add_point(Vector2(-128, 20))
			nodos_hijos.append(perno_gozne)

			# 3 agujeros avellanados para clavos de fijación
			for ax in [-80.0, -20.0, 40.0]:
				var ag: Polygon2D = Polygon2D.new()
				ag.name = "AgujeroBisagra_%.0f" % ax
				ag.color = col_profundo
				ag.polygon = PackedVector2Array([
					Vector2(ax - 3.5, -3.5), Vector2(ax + 3.5, -3.5),
					Vector2(ax + 3.5, 3.5), Vector2(ax - 3.5, 3.5)
				])
				nodos_hijos.append(ag)

		"cerrojo":
			# Ranura de deslizamiento central
			var ranura: Line2D = Line2D.new()
			ranura.name = "RanuraGuiaCerrojo"
			ranura.width = 2.0
			ranura.default_color = col_sombra
			ranura.add_point(Vector2(-95, 0))
			ranura.add_point(Vector2(85, 0))
			nodos_hijos.append(ranura)

		"zuncho":
			# Dos cabezas de remache de fijación del fleje
			for rx in [-115.0, 115.0]:
				var rem: Polygon2D = Polygon2D.new()
				rem.name = "RemacheZuncho_%.0f" % rx
				rem.color = col_brillo
				rem.polygon = PackedVector2Array([
					Vector2(rx - 3.5, -3.5), Vector2(rx + 3.5, -3.5),
					Vector2(rx + 3.5, 3.5), Vector2(rx - 3.5, 3.5)
				])
				nodos_hijos.append(rem)

		"cascabel":
			# Hendidura acústica inferior con orificios circulares en los extremos
			var ranura_c: Line2D = Line2D.new()
			ranura_c.name = "RanuraCascabel"
			ranura_c.width = 2.5
			ranura_c.default_color = col_profundo
			ranura_c.add_point(Vector2(30, 0))
			ranura_c.add_point(Vector2(110, 0))
			nodos_hijos.append(ranura_c)

		"cadenas":
			# Sombra de eslabón central superpuesto
			var esl_shadow: Line2D = Line2D.new()
			esl_shadow.name = "SombraEslabon"
			esl_shadow.width = 2.0
			esl_shadow.default_color = col_sombra
			esl_shadow.add_point(Vector2(-40, -14))
			esl_shadow.add_point(Vector2(-40, 14))
			esl_shadow.add_point(Vector2(40, -14))
			esl_shadow.add_point(Vector2(40, 14))
			nodos_hijos.append(esl_shadow)

		_:
			pass

	return nodos_hijos
