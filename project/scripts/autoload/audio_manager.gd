extends Node
## 音频管理器 - 全局音频播放控制

## BGM播放器
var _bgm_player: AudioStreamPlayer = null
## BGM音量(0~1)
var bgm_volume: float = 0.7
## SFX音量(0~1)
var sfx_volume: float = 0.9

## 封面氛围钟声播放器（只在封面生效，每5秒播一次，0.8倍速延长）
var _ambient_bell_player: AudioStreamPlayer = null
var _ambient_bell_timer: Timer = null
var _ambient_bell_stream: AudioStream = null

## SFX节点池（同时播放多个音效）
var _sfx_pool: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE: int = 8

## 音效资源缓存
var _sfx_cache: Dictionary = {}
## BGM资源缓存
var _bgm_cache: Dictionary = {}

## 音效路径映射
const SFX_PATHS: Dictionary = {
	"card_draw": "res://assets/audio/sfx/sfx_card_draw.wav",
	"attack_hit": "res://assets/audio/sfx/sfx_attack_hit.wav",
	"shield_block": "res://assets/audio/sfx/sfx_shield_block.wav",
	"victory": "res://assets/audio/sfx/sfx_game_won.mp3",
	"defeat": "res://assets/audio/sfx/sfx_defeat.wav",
	"mana_fail": "res://assets/audio/sfx/sfx_mana_fail.wav",
	"end_turn": "res://assets/audio/sfx/sfx_end_turn.wav",
	"turn_start": "res://assets/audio/sfx/sfx_turn_start.wav",
	"slash": "res://assets/audio/sfx/sfx_slash.mp3",
	"fireball": "res://assets/audio/sfx/sfx_fireball.mp3",
	"lightning": "res://assets/audio/sfx/sfx_lightning.mp3",
	"hit": "res://assets/audio/sfx/sfx_hit.mp3",
	"open_map": "res://assets/audio/sfx/sfx_open_map.mp3",
	"enemy_hurt": "res://assets/audio/sfx/sfx_enemy_hurt.mp3",
	"player_hurt": "res://assets/audio/sfx/sfx_player_hurt.mp3",
	"equip": "res://assets/audio/sfx/sfx_equip.mp3",
	"rest_recover": "res://assets/audio/sfx/sfx_rest_recover.mp3",
	"bell": "res://assets/audio/sfx/sfx_bell.mp3",
}

## BGM路径映射
const BGM_PATHS: Dictionary = {
	"battle": "res://assets/audio/bgm/bgm_battle_horror.mp3",
}

## 封面氛围钟声设置
const AMBIENT_BELL_PATH: String = "res://assets/audio/sfx/sfx_bell.mp3"
const AMBIENT_BELL_INTERVAL: float = 8.0  # 每8秒播放一次
const AMBIENT_BELL_PITCH: float = 0.6  # 0.6倍速，延长声音
const AMBIENT_BELL_VOLUME_DB: float = 8.0  # 放大钟声音量

## BGM额外音量加成（个别BGM音源偏小时在此加增益）
const BGM_VOLUME_BOOSTS := {
	"battle": 10.0,  # 战斗恐怖氛围BGM 音源偏小，额外+10dB
}

## SFX额外音量加成（打出手牌等需要突出的音效在此加增益）
const SFX_VOLUME_BOOSTS := {
	"slash": 6.0,  # 打出物理攻击牌
	"fireball": 6.0,  # 打出火球术
	"lightning": 6.0,  # 打出雷电牌
	"bell": 4.0,  # 金钟罩钟声
}

## 剧情配音播放器（独立，避免被BGM/SFX打断；切场景/换帧时停上一句）
var _voice_player: AudioStreamPlayer = null
var _voice_cache: Dictionary = {}
const VOICE_DIR := "res://assets/audio/voice/"

## 剧情配音额外音量加成（TTS生成的音源普遍偏小，统一在此加增益）
const VOICE_VOLUME_BOOST: float = 18.0  # +18dB



func _ready() -> void:
	# 创建BGM播放器
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.volume_db = linear_to_db(bgm_volume)
	add_child(_bgm_player)

	# 创建SFX节点池
	for i in range(SFX_POOL_SIZE):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		player.volume_db = linear_to_db(sfx_volume)
		add_child(player)
		_sfx_pool.append(player)

	# 创建氛围钟声播放器（独立player，便于设置pitch_scale而不影响其他音效）
	_ambient_bell_player = AudioStreamPlayer.new()
	_ambient_bell_player.name = "AmbientBellPlayer"
	_ambient_bell_player.volume_db = AMBIENT_BELL_VOLUME_DB
	_ambient_bell_player.pitch_scale = AMBIENT_BELL_PITCH
	add_child(_ambient_bell_player)
	_ambient_bell_stream = load(AMBIENT_BELL_PATH)

	# 创建剧情配音播放器（独立，便于单独停掉）
	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "VoicePlayer"
	_voice_player.volume_db = linear_to_db(sfx_volume)
	add_child(_voice_player)

	# 创建定时器（每5秒触发一次钟声）
	_ambient_bell_timer = Timer.new()
	_ambient_bell_timer.name = "AmbientBellTimer"
	_ambient_bell_timer.wait_time = AMBIENT_BELL_INTERVAL
	_ambient_bell_timer.autostart = false
	_ambient_bell_timer.one_shot = false
	_ambient_bell_timer.timeout.connect(_on_ambient_bell_tick)
	add_child(_ambient_bell_timer)

	print("[AudioManager] 音频管理器已初始化")


## 氛围钟声定时触发
func _on_ambient_bell_tick() -> void:
	if _ambient_bell_player and _ambient_bell_stream:
		_ambient_bell_player.stream = _ambient_bell_stream
		_ambient_bell_player.play()


## 启动封面/地图氛围钟声（每5秒一次，0.8倍速）
func start_ambient_bell() -> void:
	if _ambient_bell_timer == null:
		return
	if not _ambient_bell_timer.is_stopped():
		return
	if _bell_start_pending:
		return
	# 首次延迟2秒，期间若被 stop 取消则不再启动
	_bell_start_pending = true
	await get_tree().create_timer(2.0).timeout
	if not _bell_start_pending:
		return
	_bell_start_pending = false
	_on_ambient_bell_tick()
	_ambient_bell_timer.start()

## 首次钟声延迟标记（供 stop_ambient_bell 取消 await）
var _bell_start_pending: bool = false


## 停止氛围钟声
func stop_ambient_bell() -> void:
	_bell_start_pending = false
	if _ambient_bell_timer and not _ambient_bell_timer.is_stopped():
		_ambient_bell_timer.stop()
	if _ambient_bell_player and _ambient_bell_player.playing:
		_ambient_bell_player.stop()


## 播放BGM（支持循环）
func play_bgm(bgm_id: String) -> void:
	if not BGM_PATHS.has(bgm_id):
		push_warning("[AudioManager] 未知BGM: %s" % bgm_id)
		return

	# 如果正在播放同一首BGM，不重复播放
	if _bgm_player.playing and _bgm_player.stream != null:
		var current_path = _bgm_player.stream.resource_path if _bgm_player.stream.resource_path else ""
		if current_path == BGM_PATHS[bgm_id]:
			return

	# 加载并播放
	var stream = _get_bgm_stream(bgm_id)
	if stream == null:
		return

	# OGG设置循环
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	# MP3设置循环
	if stream is AudioStreamMP3:
		stream.loop = true

	_bgm_player.stream = stream
	# 应用该BGM的额外音量加成（如战斗BGM音源偏小）
	var boost: float = float(BGM_VOLUME_BOOSTS.get(bgm_id, 0.0))
	_bgm_player.volume_db = linear_to_db(bgm_volume) + boost
	_bgm_player.play()
	print("[AudioManager] 播放BGM: %s" % bgm_id)


## 停止BGM
func stop_bgm() -> void:
	if _bgm_player and _bgm_player.playing:
		_bgm_player.stop()


## 淡出BGM
func fade_out_bgm(duration: float = 1.0) -> void:
	if not _bgm_player or not _bgm_player.playing:
		return
	var tween = create_tween()
	tween.tween_property(_bgm_player, "volume_db", -40.0, duration)
	tween.tween_callback(func(): _bgm_player.stop(); _bgm_player.volume_db = linear_to_db(bgm_volume))


## 播放音效
func play_sfx(sfx_id: String) -> void:
	if not SFX_PATHS.has(sfx_id):
		push_warning("[AudioManager] 未知音效: %s" % sfx_id)
		return

	var stream = _get_sfx_stream(sfx_id)
	if stream == null:
		return

	# 找一个空闲的播放器
	var player = _get_idle_sfx_player()
	if player == null:
		return

	player.stream = stream
	# 应用该音效的额外音量加成（如打出手牌需要突出）
	var sfx_boost: float = float(SFX_VOLUME_BOOSTS.get(sfx_id, 0.0))
	player.volume_db = linear_to_db(sfx_volume) + sfx_boost
	player.play()


## 获取空闲SFX播放器
func _get_idle_sfx_player() -> AudioStreamPlayer:
	for player in _sfx_pool:
		if not player.playing:
			return player
	# 全部在播放时，复用第一个
	return _sfx_pool[0]


## 加载SFX资源（带缓存）
func _get_sfx_stream(sfx_id: String) -> AudioStream:
	if _sfx_cache.has(sfx_id):
		return _sfx_cache[sfx_id]

	var path = SFX_PATHS.get(sfx_id, "")
	if path.is_empty():
		return null

	var stream = load(path)
	if stream == null:
		push_warning("[AudioManager] 无法加载音效: %s" % path)
		return null

	_sfx_cache[sfx_id] = stream
	return stream


## 加载BGM资源（带缓存）
func _get_bgm_stream(bgm_id: String) -> AudioStream:
	if _bgm_cache.has(bgm_id):
		return _bgm_cache[bgm_id]

	var path = BGM_PATHS.get(bgm_id, "")
	if path.is_empty():
		return null

	var stream = load(path)
	if stream == null:
		push_warning("[AudioManager] 无法加载BGM: %s" % path)
		return null

	_bgm_cache[bgm_id] = stream
	return stream


## 清理缓存
func clear_caches() -> void:
	_sfx_cache.clear()
	_bgm_cache.clear()


## 设置BGM音量
func set_bgm_volume(vol: float) -> void:
	bgm_volume = clampf(vol, 0.0, 1.0)
	if _bgm_player:
		_bgm_player.volume_db = linear_to_db(bgm_volume)


## 设置SFX音量
func set_sfx_volume(vol: float) -> void:
	sfx_volume = clampf(vol, 0.0, 1.0)
	for player in _sfx_pool:
		player.volume_db = linear_to_db(sfx_volume)


## 播放剧情配音（voice_id 对应 assets/audio/voice/ 下的 mp3 文件名，不带扩展名）
func play_voice(voice_id: String) -> void:
	if voice_id.is_empty():
		return
	# 同一句重复调用不重启
	if _voice_player.playing and _voice_player.stream != null:
		var cur_path = _voice_player.stream.resource_path if _voice_player.stream.resource_path else ""
		if cur_path == VOICE_DIR + voice_id + ".mp3":
			return
	var stream = _get_voice_stream(voice_id)
	if stream == null:
		return
	_voice_player.stream = stream
	_voice_player.volume_db = linear_to_db(sfx_volume) + VOICE_VOLUME_BOOST
	_voice_player.play()


## 停止剧情配音（换帧/切场景时调用）
func stop_voice() -> void:
	if _voice_player and _voice_player.playing:
		_voice_player.stop()


## 加载配音资源（带缓存，缺失文件静默跳过）
func _get_voice_stream(voice_id: String) -> AudioStream:
	if _voice_cache.has(voice_id):
		return _voice_cache[voice_id]
	var path := VOICE_DIR + voice_id + ".mp3"
	var stream = load(path)
	if stream == null:
		# 配音文件尚未提供，静默跳过（不报错，便于分批生成）
		return null
	_voice_cache[voice_id] = stream
	return stream
