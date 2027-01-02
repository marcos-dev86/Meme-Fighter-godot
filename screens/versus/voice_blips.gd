class_name VoiceBlips
extends RefCounted
## "Voz" de cada lutador: um bipe curto sintetizado, tocado enquanto o texto aparece. Não há vozes gravadas.

const RATE := 22050
static var _cache: Dictionary = {}


static func blip(id: StringName) -> AudioStreamWAV:
	if _cache.has(id):
		return _cache[id]
	var voice := VersusDialogues.cast(id)
	var wave: String = voice.get("wave", "triangle")
	var frequency: float = voice.get("pitch", 280.0)
	var seconds := 0.09 if wave == "drum" else 0.055
	var count := int(RATE * seconds)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var phase := 0.0
	for i in count:
		var t := float(i) / count
		var pitch := frequency
		if wave == "drum":
			pitch *= 2.0 - minf(1.0, t * 2.4)
		elif wave == "bubble":
			pitch *= 0.8 + t * 0.7
		phase = fposmod(phase + pitch / RATE, 1.0)
		var sample := 0.0
		match wave:
			"square":
				sample = 0.45 if phase < 0.5 else -0.45
			"saw":
				sample = (phase * 2.0 - 1.0) * 0.55
			"triangle":
				sample = (absf(phase * 4.0 - 2.0) - 1.0) * 0.8
			"noise":
				sample = sin(phase * TAU) * 0.4 + rng.randf_range(-0.3, 0.3)
			_:
				sample = sin(phase * TAU) * 0.75
		# Ataque rápido e queda suave, sem estalo nas pontas.
		var envelope := minf(1.0, t * 12.0) * pow(1.0 - t, 1.6)
		bytes.encode_s16(i * 2, int(clampf(sample * envelope, -1.0, 1.0) * 32000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	_cache[id] = stream
	return stream
