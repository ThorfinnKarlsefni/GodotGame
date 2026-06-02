extends Node

const SAMPLE_RATE := 22050
const SFX_VOLUME_DB := -9.0
const MUSIC_VOLUME_DB := -20.0

var _music_player: AudioStreamPlayer
var _shoot_stream: AudioStreamWAV
var _hit_stream: AudioStreamWAV
var _hurt_stream: AudioStreamWAV
var _level_stream: AudioStreamWAV
var _select_stream: AudioStreamWAV
var _death_stream: AudioStreamWAV

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_shoot_stream = _make_tone([880.0, 1320.0], 0.07, 0.35, 0.18)
	_hit_stream = _make_tone([220.0, 160.0, 95.0], 0.11, 0.5, 0.24)
	_hurt_stream = _make_tone([120.0, 80.0], 0.22, 0.55, 0.35)
	_level_stream = _make_tone([523.25, 659.25, 783.99, 1046.5], 0.36, 0.42, 0.22)
	_select_stream = _make_tone([660.0, 990.0], 0.08, 0.32, 0.18)
	_death_stream = _make_tone([180.0, 130.0, 82.0, 45.0], 0.55, 0.55, 0.4)

	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = MUSIC_VOLUME_DB
	_music_player.stream = _make_music_loop()
	add_child(_music_player)

func play_music() -> void:
	if not _music_player.playing:
		_music_player.play()

func stop_music() -> void:
	_music_player.stop()

func play_shoot() -> void:
	_play_sfx(_shoot_stream)

func play_hit() -> void:
	_play_sfx(_hit_stream)

func play_hurt() -> void:
	_play_sfx(_hurt_stream)

func play_level_up() -> void:
	_play_sfx(_level_stream)

func play_select() -> void:
	_play_sfx(_select_stream)

func play_death() -> void:
	_play_sfx(_death_stream)

func _play_sfx(stream: AudioStreamWAV) -> void:
	var player := AudioStreamPlayer.new()
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.volume_db = SFX_VOLUME_DB
	player.stream = stream
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()

func _make_tone(frequencies: Array[float], duration: float, amplitude: float, wobble: float) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	var sample_count := int(SAMPLE_RATE * duration)
	bytes.resize(sample_count)

	for sample_index in sample_count:
		var progress: float = float(sample_index) / float(max(sample_count - 1, 1))
		var frequency_index := mini(int(progress * frequencies.size()), frequencies.size() - 1)
		var frequency: float = frequencies[frequency_index]
		var envelope: float = sin(progress * PI) * (1.0 - progress * 0.45)
		var wave: float = sin(TAU * frequency * float(sample_index) / SAMPLE_RATE)
		var buzz: float = sin(TAU * frequency * 2.01 * float(sample_index) / SAMPLE_RATE) * wobble
		var value: float = clampf((wave + buzz) * amplitude * envelope, -1.0, 1.0)
		bytes[sample_index] = int((value * 127.0) + 128.0)

	return _make_wav(bytes, false)

func _make_music_loop() -> AudioStreamWAV:
	var notes: Array[float] = [
		196.0, 246.94, 293.66, 246.94,
		220.0, 261.63, 329.63, 261.63,
		196.0, 246.94, 293.66, 392.0,
		329.63, 293.66, 246.94, 220.0,
	]
	var seconds_per_note := 0.32
	var sample_count := int(SAMPLE_RATE * seconds_per_note * notes.size())
	var bytes := PackedByteArray()
	bytes.resize(sample_count)

	for sample_index in sample_count:
		var note_position: float = float(sample_index) / float(SAMPLE_RATE * seconds_per_note)
		var note_index := mini(int(note_position), notes.size() - 1)
		var note_progress: float = fmod(note_position, 1.0)
		var frequency: float = notes[note_index]
		var envelope: float = min(note_progress * 8.0, 1.0) * (1.0 - note_progress * 0.55)
		var lead: float = sin(TAU * frequency * float(sample_index) / SAMPLE_RATE) * 0.22
		var pulse: float = sin(TAU * frequency * 0.5 * float(sample_index) / SAMPLE_RATE) * 0.16
		var value: float = clampf((lead + pulse) * envelope, -1.0, 1.0)
		bytes[sample_index] = int((value * 127.0) + 128.0)

	return _make_wav(bytes, true)

func _make_wav(bytes: PackedByteArray, should_loop: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes

	if should_loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = bytes.size()

	return stream
