extends Node3D

@export_range(0.0, 1.0, 0.05) var camera_shake_strength := 0.9

const MISSION_LENGTH := 240.0
const HANDOFF_TIME := 30.0
const CONTROL_BLEND_START := 26.0
const TUBE_HOLD_END := 5.0
const EJECTION_START := 8.0
const EJECTION_DISTANCE := 385.0
const DESCENT_SPEED := 12.0
const PLANET_RADIUS := 8500.0
const ESCORT_MIN_CLEARANCE := 22.0
const THRUST_MAX := 100.0
const BATTLE_END := 235.0
const ATMOSPHERE_ENTRY_START := 150.0
const ATMOSPHERE_RAMP_DURATION := 35.0
const LANDING_REVEAL_TIME := 205.0
const COMPANION_SUIT_COUNT := 8
const CLOSE_FIGHTER_COUNT := 32
const BACKGROUND_FIGHTER_COUNT := 128
const DROP_POD_COUNT := 96
const SHIP_PROJECTILE_COUNT := 32
const COVER_FIRE_COUNT := 24
const PLANET_FIRE_COUNT := 24
const LANDING_PAD_THICKNESS := 0.8
const TOUCHDOWN_TIME := 235.0
const MOTH_SIGNAL_LOSS_TIME := 95.0
const MOTH_SIGNAL_REJOIN_TIME := 184.0
const PLAYER_WEAPON_COOLDOWN := 0.28
const PLAYER_WEAPON_AIM_RADIUS := 74.0
const RADIO_TTS_VOLUME := 66
const RADIO_CHATTER_LATENESS := 1.5
const SQUAD_CALLSIGNS: Array[String] = ["VALE", "ROOK", "MOTH", "KITE", "SABLE", "WREN", "ASH", "PAX"]
const SQUAD_SIGNAL_MEMBER_INDEX := 2
const HAZARD_ONE_WINDOW := Vector2(36.0, 42.0)
const HAZARD_TWO_WINDOW := Vector2(166.0, 172.0)
const HAZARD_DAMAGE := 14.0
const COLLISION_DEBOUNCE := 1.25
const OPERATOR_COLLIDER_LENGTH := 2.7
const HAZARD_EVENTS: Array[Dictionary] = [
	{"node": "Hazard", "style": "carrier", "start": 36.0, "end": 42.0, "x": 0.0, "y": 0.0, "safe_x": 3.5, "safe_y": 2.8},
	{"node": "HazardEvent02", "style": "interceptor", "start": 62.0, "end": 68.0, "x": 1.0, "y": 0.7, "safe_x": -3.5, "safe_y": -2.8},
	{"node": "HazardEvent03", "style": "rock_shear", "start": 88.0, "end": 94.0, "x": -1.0, "y": -0.6, "safe_x": 3.5, "safe_y": -2.8},
	{"node": "HazardEvent04", "style": "engine", "start": 114.0, "end": 120.0, "x": 1.0, "y": 0.0, "safe_x": -3.5, "safe_y": 2.8},
	{"node": "HazardEvent05", "style": "cargo", "start": 140.0, "end": 146.0, "x": -1.0, "y": 0.6, "safe_x": 3.5, "safe_y": 2.8},
	{"node": "HazardTwo", "style": "hull", "start": 166.0, "end": 172.0, "x": 0.5, "y": -0.6, "safe_x": -3.5, "safe_y": -2.8},
	{"node": "HazardEvent07", "style": "reactor", "start": 190.0, "end": 196.0, "x": -0.5, "y": 0.6, "safe_x": 3.5, "safe_y": 2.8},
	{"node": "HazardEvent08", "style": "shuttle", "start": 208.0, "end": 214.0, "x": 0.0, "y": -0.6, "safe_x": -3.5, "safe_y": -2.8}
]
const COMBAT_TARGET_EVENTS: Array[Dictionary] = [
	{"name": "RAIDER SCOUT", "start": 46.0, "end": 52.0, "from_x": -12.0, "to_x": 12.0, "from_y": 2.6, "to_y": -2.6, "hit_line": "GUNNER: Scout down. Rook has a clear lane.", "miss_line": "ROOK: Scout broke across the wing. Keep your eyes forward."},
	{"name": "CUTTER", "start": 72.0, "end": 78.0, "from_x": 12.0, "to_x": -12.0, "from_y": -2.4, "to_y": 2.4, "hit_line": "VALE: Cutter destroyed. Stay on the drop vector.", "miss_line": "SABLE: Cutter slipped through. Watch the interceptor wreck."},
	{"name": "SPOTTER DRONE", "start": 98.0, "end": 104.0, "from_x": -13.0, "to_x": 13.0, "from_y": 2.2, "to_y": -2.2, "hit_line": "GUNNER: Spotter down. Moth's beacon is still moving.", "miss_line": "MOTH: Their spotter got a range mark. I'm still with you."},
	{"name": "GUNSHIP PICKET", "start": 124.0, "end": 130.0, "from_x": 13.0, "to_x": -13.0, "from_y": -2.8, "to_y": 2.0, "hit_line": "ROOK: Picket destroyed. The drive breach is exposed.", "miss_line": "VALE: Picket escaped. Cut across its wake and keep moving."},
	{"name": "LOCK-ON DRONE", "start": 150.0, "end": 156.0, "from_x": -12.0, "to_x": 12.0, "from_y": 2.4, "to_y": -2.4, "hit_line": "GUNNER: Lock-on drone is down. Their aim is breaking.", "miss_line": "CONTROL: Lock tone persists. Short correction pulses only."},
	{"name": "RELAY SKIMMER", "start": 176.0, "end": 182.0, "from_x": 12.0, "to_x": -12.0, "from_y": -2.0, "to_y": 2.0, "hit_line": "MOTH: Skimmer down. I have the relay's blind interval.", "miss_line": "MOTH: Skimmer is gone, but I have the beacon key. Keep descending."}
]
const CORRIDOR_START := 218.0
const IMPACT_START := 229.0

const MISSION_BEATS: Array[Dictionary] = [
	{"start": 0.0, "end": 5.0, "name": "SEALED TUBE", "caption": "COMMS // VALE: Kestrel Wing, target Veyra. Blind the surface relay; the second wave follows our beacon."},
	{"start": 5.0, "end": 8.0, "name": "EJECTION COUNTDOWN", "caption": "COMMS // VALE: Locks green. Lead on my mark. Three. Two."},
	{"start": 8.0, "end": 15.0, "name": "EJECTION", "caption": "COMMS // VALE: Mark—eject! The carrier took a rail hit. No one waits for the hangar."},
	{"start": 15.0, "end": 26.0, "name": "DESCENT FORMATION", "caption": "COMMS // ROOK: All eight clear. Stay on my lamp; we land together."},
	{"start": 26.0, "end": 30.0, "name": "CONTROL HANDOFF", "caption": "COMMS // VALE: Your controls are live. The relay is ranging us; never hold a straight line."},
	{"start": 30.0, "end": 36.0, "name": "WING ASSEMBLY", "caption": "COMMS // ROOK: Veyra fills the visor. Relay fire is walking toward the second wave; keep moving."},
	{"start": 36.0, "end": 45.0, "name": "CARRIER BREAKUP", "caption": "COMMS // VALE: Aster's spine split across our path. Climb through the cyan seam."},
	{"start": 45.0, "end": 53.0, "name": "FIRST RAIDER RUN", "caption": "COMMS // GUNNER: Raider crossing your sightline. F to fire; don't let it mark the wing."},
	{"start": 53.0, "end": 62.0, "name": "INTERCEPTOR WRECK", "caption": "COMMS // SABLE: Burning interceptor above you. Drop low before the second pass."},
	{"start": 62.0, "end": 71.0, "name": "TORN INTERCEPTOR", "caption": "COMMS // VALE: Cut through the broken wing. The relay is tracking our corrections."},
	{"start": 71.0, "end": 80.0, "name": "SECOND RAIDER RUN", "caption": "COMMS // ASH: Cutter crossing from starboard. Track it and fire before it rolls away."},
	{"start": 80.0, "end": 88.0, "name": "ORBITAL FLAK", "caption": "COMMS // VALE: The surface battery is ranging every burst. Never give it a straight line."},
	{"start": 88.0, "end": 95.0, "name": "SHARD SHEAR", "caption": "COMMS // PAX: Fragment shear high right. Break right and low."},
	{"start": 95.0, "end": 103.0, "name": "CALLSIGN LOST", "event": "squad_link_lost", "caption": "COMMS // ROOK: MOTH's return is gone. I still see her beacon. Nobody turns back."},
	{"start": 103.0, "end": 114.0, "name": "ENGINE BREACH APPROACH", "caption": "COMMS // SABLE: Aster's drive is venting into the drop. Stay off the hot side."},
	{"start": 114.0, "end": 121.0, "name": "ENGINE BREACH", "caption": "COMMS // VALE: Core fragments ahead. Take the left-up seam now."},
	{"start": 121.0, "end": 132.0, "name": "GUNNER COVER", "caption": "COMMS // GUNNER: I'm firing across your wake. Raider picket is crossing low—take the shot."},
	{"start": 132.0, "end": 140.0, "name": "CARGO WARNING", "caption": "COMMS // ROOK: Cargo rack let go. Canisters are rolling into the column."},
	{"start": 140.0, "end": 147.0, "name": "CARGO SPILL", "caption": "COMMS // PAX: Climb right over the spill; the rack is breaking apart."},
	{"start": 147.0, "end": 158.0, "name": "LOCK-ON DRONE", "caption": "COMMS // CONTROL: Lock tone on lead. F to fire; pulse your jets, don't fight every sway."},
	{"start": 158.0, "end": 166.0, "name": "HULL CASCADE WARNING", "caption": "COMMS // ASH: Battleship armor shearing left. Low-left is the only gap."},
	{"start": 166.0, "end": 173.0, "name": "HULL PLATE CASCADE", "caption": "COMMS // ROOK: Break low-left or that plate takes the whole wing."},
	{"start": 173.0, "end": 184.0, "name": "ALTITUDE CORRECTION", "caption": "COMMS // VALE: Surface drag is climbing. W is up, S is down; keep the relay off your line."},
	{"start": 184.0, "end": 190.0, "name": "CALLSIGN RESTORED", "event": "beacon_restored", "caption": "COMMS // MOTH: I'm back. I found the relay's blind interval. Sending the key."},
	{"start": 190.0, "end": 198.0, "name": "REACTOR CAGE", "caption": "COMMS // ROOK: Live reactor cage turning toward us. Climb right before it sweeps the beacon."},
	{"start": 198.0, "end": 208.0, "name": "BEACON APPROACH", "caption": "COMMS // MOTH: Relay key sent. Beacon is clear; bring the second wave through."},
	{"start": 208.0, "end": 214.0, "name": "DROPSHIP WRECK", "caption": "COMMS // VALE: Last lander broke over approach. Drop under the cockpit and hold course."},
	{"start": 214.0, "end": 218.0, "name": "LANDING APPROACH", "caption": "COMMS // CONTROL: Blue is clean; amber is hard and shorter. Choose your line."},
	{"start": 218.0, "end": 229.0, "name": "LANDING CORRIDOR", "caption": "COMMS // VALE: Blue keeps the wing upright. Amber puts us at the relay. Your call, lead."},
	{"start": 229.0, "end": 235.0, "name": "FINAL DESCENT", "caption": "COMMS // ROOK: No more corrections after the last marker. Commit."},
	{"start": 235.0, "end": 237.0, "name": "IMPACT", "event": "impact", "caption": "COMMS // CONTROL: Impact registered."},
	{"start": 237.0, "end": 240.0, "name": "AFTERMATH", "caption": "COMMS // VALE: Kestrel Wing, sound off."}
]

const RADIO_CHATTER: Array[Dictionary] = [
	{"time": 17.5, "speaker": "MOTH", "line": "Veyra's relay is ranging the landers, not the fighters."},
	{"time": 22.0, "speaker": "ROOK", "line": "Then we blind it. Eight down, eight together."},
	{"time": 33.0, "speaker": "ROOK", "line": "Veyra is filling the visor. They're ranging the next wave now."},
	{"time": 43.0, "speaker": "VALE", "line": "Aster's broken spine is rolling. Take the seam; don't chase the wreck."},
	{"time": 58.0, "speaker": "SABLE", "line": "Raider's wake is clear. Interceptor hull ahead."},
	{"time": 72.0, "speaker": "ASH", "line": "Cutter crossing from starboard. Lead, take the shot."},
	{"time": 86.0, "speaker": "ROOK", "line": "That flak walked right up our wake. Change altitude."},
	{"time": 96.0, "speaker": "ROOK", "line": "Moth's beacon is moving, but her return is gone."},
	{"time": 110.0, "speaker": "VALE", "line": "Hold formation. We retrieve her at the beacon."},
	{"time": 119.0, "speaker": "SABLE", "line": "Drive breach! Core fragments crossing high."},
	{"time": 125.0, "speaker": "GUNNER", "line": "Picket is turning into your path. F to fire."},
	{"time": 138.0, "speaker": "PAX", "line": "Canister in the center! Climb over the spill."},
	{"time": 153.0, "speaker": "CONTROL", "line": "Atmospheric drag rising. Short thruster pulses."},
	{"time": 164.0, "speaker": "ASH", "line": "Armor plate is wider than our gap. Low-left now."},
	{"time": 178.0, "speaker": "GUNNER", "line": "Relay skimmer crossing. Break its lock before it passes."},
	{"time": 191.0, "speaker": "ROOK", "line": "Reactor cage is turning. Clear the right seam."},
	{"time": 205.0, "speaker": "MOTH", "line": "The blind pulse holds. The second wave has a window."},
	{"time": 216.0, "speaker": "VALE", "line": "Blue is clean. Amber is shorter. Your call, lead."},
	{"time": 231.0, "speaker": "ROOK", "line": "Ground is coming up fast. Commit to the lane."}
]

@onready var camera: Camera3D = %Camera3D
@onready var status_label: Label = %Status
@onready var prompt_label: Label = %Prompt
@onready var phase_label: Label = %Phase
@onready var caption_label: Label = %Caption
@onready var mission_progress: ProgressBar = %MissionProgress
@onready var thruster_audio: AudioStreamPlayer = $Audio/Thruster
@onready var impact_audio: AudioStreamPlayer = $Audio/Impact
@onready var breath_audio: AudioStreamPlayer = $Audio/Breath
@onready var heartbeat_audio: AudioStreamPlayer = $Audio/Heartbeat
@onready var music_audio: AudioStreamPlayer = $Audio/Music
@onready var release_audio: AudioStreamPlayer = $Audio/Release
@onready var audio_root: Node = $Audio

var operator: CharacterBody3D
var planet: Node3D
var _head_camera_anchor: Marker3D
var _landing_site: Node3D
var _landing_surface_z := 0.0
var _landing_impulse := 0.0
var _landing_touchdown := false
var _navigation_hud: Control
var _starfield_instance: MultiMeshInstance3D
var _camera_follow_position := Vector3.ZERO
var _camera_follow_basis := Basis.IDENTITY
var _camera_follow_initialized := false
var _escort_ships: Array[Node3D] = []
var _escort_profiles: Array[Dictionary] = []
var _formation_suit_root: Node3D
var _formation_suit_actors: Array[Node3D] = []
var _formation_suit_profiles: Array[Dictionary] = []
var _squad_signal_material: StandardMaterial3D
var _squad_signal_lost := false
var _background_fighter_instance: MultiMeshInstance3D
var _background_fighter_profiles: Array[Dictionary] = []
var _rain_multimesh_instance: MultiMeshInstance3D
var _rain_profiles: Array[Dictionary] = []
var _combat_multimesh_instance: MultiMeshInstance3D
var _combat_profiles: Array[Dictionary] = []
var _player_target: Node3D
var _player_shot_tracer: MeshInstance3D
var _player_shot_tracer_time := 0.0
var _player_weapon_cooldown_remaining := 0.0
var _active_combat_target_index := -1
var _combat_target_results: Array[String] = []
var _hazard_debris_profiles: Array[Dictionary] = []
var elapsed := 0.0
var paused := false
var first_run := true
var thrust := THRUST_MAX
var integrity := 100.0
var lateral_position := 0.0
var lateral_velocity := 0.0
var vertical_position := 0.0
var vertical_velocity := 0.0
var landing_outcome := ""
var phase_name := ""
var seed := 0
var reduced_camera_motion := false
var hazard_x := 0.0
var hazard_two_x := 0.0
var corridor_choice := -1
var hazard_outcomes: Array[String] = []

var _kit_scenes: Dictionary = {}
var _thruster_cooldown := 0.0
var _collision_cooldown := 0.0
var _operator_visual: Node3D
var _visual_rotation_offset := Vector3.ZERO
var _visual_rotation_velocity := Vector3.ZERO
var _visual_scale_offset := Vector3.ONE
var _visual_scale_velocity := Vector3.ZERO
var _thruster_impulse := 0.0
var _outcome_recorded := false
var _has_audio_output := false
var _music_started := false
var _radio_duck_until := 0.0
var _radio_voice_ids: Dictionary = {}
var _radio_artifact_player: AudioStreamPlayer
var _radio_artifact_rng := RandomNumberGenerator.new()
var _radio_transmission_end_usec := 0
var _radio_next_artifact_usec := 0
var _next_radio_chatter_index := 0
var _planet_fire_blind_at := -1.0
var _atmosphere_audio_player: AudioStreamPlayer
var _atmosphere_filter: AudioEffectLowPassFilter
var _atmosphere_rng := RandomNumberGenerator.new()
var _atmosphere_noise_state := 0.0
var _atmosphere_phase := 0.0
var _cinematic_overlay: ColorRect
var _cinematic_material: ShaderMaterial
var _camera_noise := FastNoiseLite.new()
var _armor_material: StandardMaterial3D
var _dark_material: StandardMaterial3D
var _edge_material: StandardMaterial3D
var _cyan_material: StandardMaterial3D
var _thruster_core_material: StandardMaterial3D
var _amber_material: StandardMaterial3D
var _warning_material: StandardMaterial3D
var _kit_material: StandardMaterial3D
var _rock_material: StandardMaterial3D
var _combat_material: ShaderMaterial
var _background_fighter_material: StandardMaterial3D
var _radio_voice_id := ""


func _ready() -> void:
	var seed_rng := RandomNumberGenerator.new()
	seed_rng.randomize()
	seed = seed_rng.randi_range(1, 2147483646)
	_camera_noise.seed = seed
	_camera_noise.frequency = 0.018
	camera.far = 25000.0
	camera.physics_interpolation_mode = Node3D.PHYSICS_INTERPOLATION_MODE_OFF
	hazard_x = float(HAZARD_EVENTS[0]["x"])
	hazard_two_x = float(HAZARD_EVENTS[5]["x"])

	_create_materials()
	_create_environment()
	_create_cinematic_effects()
	_create_space()
	_create_station()
	_create_planet()
	_create_landing_site()
	_create_operator()
	_create_squad_formation()
	_create_formation()
	_create_background_fighters()
	_create_combat_effects()
	_create_player_combat_target()
	_create_hazards()
	_create_corridors()
	_create_navigation_hud()
	_create_drop_pods()
	_has_audio_output = DisplayServer.get_name() != "headless"
	_create_radio_audio()
	_create_atmosphere_audio()
	_radio_artifact_rng.seed = seed + 271
	_atmosphere_rng.seed = seed + 709
	var breath_stream := breath_audio.stream as AudioStreamMP3
	if breath_stream != null:
		breath_stream.loop = true
	var heartbeat_stream := heartbeat_audio.stream as AudioStreamMP3
	if heartbeat_stream != null:
		heartbeat_stream.loop = true
	var score_stream := music_audio.stream as AudioStreamMP3
	if score_stream != null:
		score_stream.loop = true
	if _has_audio_output:
		var english_voices := DisplayServer.tts_get_voices_for_language("en")
		if not english_voices.is_empty():
			_radio_voice_id = english_voices[0]
			for index in range(SQUAD_CALLSIGNS.size()):
				_radio_voice_ids[SQUAD_CALLSIGNS[index]] = english_voices[index % english_voices.size()]
	_reset_run(false)


func _process(delta: float) -> void:
	if paused:
		_update_hud()
		return

	if operator != null and _starfield_instance != null:
		_starfield_instance.global_position = operator.get_global_transform_interpolated().origin
	elapsed = minf(elapsed + delta, MISSION_LENGTH)
	_player_weapon_cooldown_remaining = maxf(_player_weapon_cooldown_remaining - delta, 0.0)
	_player_shot_tracer_time = maxf(_player_shot_tracer_time - delta, 0.0)
	if _player_shot_tracer_time <= 0.0 and _player_shot_tracer != null:
		_player_shot_tracer.visible = false
	_update_hazard_results()
	_update_combat_target()
	var beat := _beat_for_time(elapsed)
	if String(beat["name"]) != phase_name:
		_enter_phase(beat)
	_update_radio_chatter()
	_update_radio_artifacts()
	_update_atmosphere_audio(delta)
	_update_landing_site()
	_update_suit_audio()
	_update_cinematic_effects()
	_update_camera(delta)
	_update_navigation_hud()
	_update_hud()


func _physics_process(delta: float) -> void:
	if paused or operator == null:
		return
	if _outcome_recorded:
		_landing_impulse = move_toward(_landing_impulse, 0.0, delta * 2.4)
		_update_operator_impulse(delta)
		return
	if elapsed >= MISSION_LENGTH:
		return

	_thruster_cooldown = maxf(_thruster_cooldown - delta, 0.0)
	_collision_cooldown = maxf(_collision_cooldown - delta, 0.0)
	_thruster_impulse = maxf(_thruster_impulse - delta * 2.8, 0.0)
	var steer := Input.get_axis("move_left", "move_right")
	var vertical_steer := Input.get_axis("move_down", "move_up")
	var steering_input := Vector2(steer, vertical_steer)
	if steering_input.length_squared() > 1.0:
		steering_input = steering_input.normalized()
	steer = steering_input.x
	vertical_steer = steering_input.y
	var control_blend := _control_blend()
	if elapsed >= CONTROL_BLEND_START and elapsed < CORRIDOR_START:
		steer *= control_blend
		vertical_steer *= control_blend
		if Input.is_action_pressed("stabilize"):
			lateral_velocity = move_toward(lateral_velocity, 0.0, 3.4 * control_blend * delta)
			vertical_velocity = move_toward(vertical_velocity, 0.0, 3.4 * control_blend * delta)
			thrust = maxf(thrust - 2.0 * control_blend * delta, 0.0)
		elif Input.is_action_pressed("correction") and thrust > 0.0:
			lateral_velocity += steer * 11.0 * delta
			vertical_velocity += vertical_steer * 11.0 * delta
			var correction_effort := Vector2(steer, vertical_steer).length()
			if correction_effort > 0.05:
				thrust = maxf(thrust - 10.0 * correction_effort * control_blend * delta, 0.0)
				_thruster_impulse = 1.0
				if _has_audio_output and _thruster_cooldown <= 0.0:
					thruster_audio.play()
					_thruster_cooldown = 0.85
		else:
			lateral_velocity += steer * 5.5 * delta
			vertical_velocity += vertical_steer * 5.5 * delta
			var flight_friction := _flight_friction(elapsed)
			lateral_velocity = move_toward(lateral_velocity, 0.0, flight_friction * delta)
			vertical_velocity = move_toward(vertical_velocity, 0.0, flight_friction * delta)
		lateral_velocity = clampf(lateral_velocity, -4.5, 4.5)
		vertical_velocity = clampf(vertical_velocity, -3.5, 3.5)
	elif phase_name == "LANDING CORRIDOR":
		if steer < -0.15:
			corridor_choice = -1
		elif steer > 0.15:
			corridor_choice = 1
		var target_x := -4.0 if corridor_choice < 0 else 4.0
		var target_velocity := clampf((target_x - lateral_position) * 0.8, -4.5, 4.5)
		lateral_velocity = move_toward(lateral_velocity, target_velocity, 2.0 * delta)
		vertical_velocity = clampf(vertical_velocity + vertical_steer * 5.5 * delta, -3.5, 3.5)
		vertical_velocity = move_toward(vertical_velocity, 0.0, 0.7 * delta)
	else:
		lateral_velocity = move_toward(lateral_velocity, 0.0, 1.8 * delta)
		vertical_velocity = move_toward(vertical_velocity, 0.0, 1.8 * delta)

	var instability := _freefall_instability(elapsed)
	var lateral_wind := _camera_noise.get_noise_1d(elapsed * 0.42 + 137.0) * 0.85 * instability
	var vertical_wind := _camera_noise.get_noise_1d(elapsed * 0.37 + 177.0) * 0.65 * instability
	if elapsed >= HANDOFF_TIME and elapsed < CORRIDOR_START:
		lateral_velocity += lateral_wind * delta
		vertical_velocity += vertical_wind * delta
		var manual_flight_input := absf(steer) > 0.05 or absf(vertical_steer) > 0.05 or Input.is_action_pressed("correction")
		if not manual_flight_input:
			lateral_velocity = move_toward(lateral_velocity, -lateral_wind * 0.12, 1.6 * instability * delta)
			vertical_velocity = move_toward(vertical_velocity, -vertical_wind * 0.12, 1.6 * instability * delta)
		lateral_velocity = clampf(lateral_velocity, -4.5, 4.5)
		vertical_velocity = clampf(vertical_velocity, -3.5, 3.5)
	if (lateral_position <= -6.0 and lateral_velocity < 0.0) or (lateral_position >= 6.0 and lateral_velocity > 0.0):
		lateral_velocity = 0.0
	if (vertical_position <= -4.0 and vertical_velocity < 0.0) or (vertical_position >= 4.0 and vertical_velocity > 0.0):
		vertical_velocity = 0.0
	operator.velocity = Vector3(
		lateral_velocity,
		vertical_velocity,
		-_forward_speed_kms(elapsed)
	)
	operator.rotation.x = -PI * 0.5 + _camera_noise.get_noise_1d(elapsed * 1.35 + 17.0) * 0.04 * instability
	operator.rotation.y = clampf(vertical_velocity * 0.025, -0.1, 0.1) + _camera_noise.get_noise_1d(elapsed * 1.05 + 71.0) * 0.055 * instability
	operator.rotation.z = clampf(-lateral_velocity * 0.025, -0.12, 0.12) + _camera_noise.get_noise_1d(elapsed * 1.8 + 43.0) * 0.045 * instability
	operator.move_and_slide()
	lateral_position = clampf(operator.position.x, -6.0, 6.0)
	vertical_position = clampf(operator.position.y, -4.0, 4.0)
	if not is_equal_approx(lateral_position, operator.position.x):
		operator.position.x = lateral_position
		operator.velocity.x = 0.0
		lateral_velocity = 0.0
	if not is_equal_approx(vertical_position, operator.position.y):
		operator.position.y = vertical_position
		operator.velocity.y = 0.0
		vertical_velocity = 0.0
	_update_operator_impulse(delta)
	_update_hazard_visuals()
	_update_drop_pods()
	_update_squad_formation()
	_update_formation()
	_update_background_fighters()
	_update_combat_effects()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		paused = not paused
	elif event.is_action_pressed("fire_weapon"):
		if not (event is InputEventKey and event.echo):
			_fire_player_weapon()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			_reset_run(true)
		elif event.keycode == KEY_TAB and not first_run:
			elapsed = HANDOFF_TIME
			phase_name = ""
			_skip_radio_chatter_before(elapsed)
		elif event.keycode == KEY_M:
			reduced_camera_motion = not reduced_camera_motion


func _reset_run(use_handoff: bool) -> void:
	elapsed = HANDOFF_TIME if use_handoff else 0.0
	if _operator_visual != null:
		_operator_visual.visible = _head_camera_blend(elapsed) < 0.96
	first_run = not use_handoff
	paused = false
	thrust = THRUST_MAX
	_collision_cooldown = 0.0
	integrity = 100.0
	lateral_position = 0.0
	lateral_velocity = 0.0
	vertical_position = 0.0
	vertical_velocity = 0.0
	landing_outcome = ""
	phase_name = ""
	corridor_choice = -1
	hazard_outcomes.clear()
	_landing_impulse = 0.0
	_landing_touchdown = false
	for _event in HAZARD_EVENTS:
		hazard_outcomes.append("PENDING")
	_outcome_recorded = false
	_thruster_cooldown = 0.0
	_thruster_impulse = 0.0
	_player_weapon_cooldown_remaining = 0.0
	_player_shot_tracer_time = 0.0
	_active_combat_target_index = -1
	_combat_target_results.clear()
	for _event in COMBAT_TARGET_EVENTS:
		_combat_target_results.append("PENDING")
	if _player_target != null:
		_player_target.visible = false
	if _player_shot_tracer != null:
		_player_shot_tracer.visible = false
	_next_radio_chatter_index = 0
	_skip_radio_chatter_before(elapsed)
	_squad_signal_lost = false
	_planet_fire_blind_at = -1.0
	_radio_transmission_end_usec = 0
	_radio_next_artifact_usec = 0
	_atmosphere_noise_state = 0.0
	_atmosphere_phase = 0.0
	if _landing_site != null:
		_landing_site.visible = false
	if _navigation_hud != null:
		_navigation_hud.call("hide_navigation")
	if _squad_signal_material != null:
		_squad_signal_material.emission_energy_multiplier = 1.5
	if _thruster_core_material != null:
		_thruster_core_material.emission_energy_multiplier = 1.5
	release_audio.stop()
	thruster_audio.stop()
	impact_audio.stop()
	music_audio.stop()
	if _atmosphere_audio_player != null:
		_atmosphere_audio_player.stop()
	_music_started = false
	music_audio.volume_db = -24.0
	_radio_duck_until = 0.0
	if _radio_artifact_player != null:
		_radio_artifact_player.stop()
	if not _radio_voice_id.is_empty():
		DisplayServer.tts_stop()
	if _has_audio_output:
		if not breath_audio.playing:
			breath_audio.play()
		if not heartbeat_audio.playing:
			heartbeat_audio.play()
	if operator != null:
		operator.position = Vector3(0.0, 0.0, _operator_z_for_time(elapsed))
		operator.velocity = Vector3.ZERO
		operator.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
	if _operator_visual != null:
		_visual_rotation_offset = Vector3.ZERO
		_visual_rotation_velocity = Vector3.ZERO
		_visual_scale_offset = Vector3.ONE
		_visual_scale_velocity = Vector3.ZERO
		_operator_visual.rotation = Vector3.ZERO
		_operator_visual.scale = Vector3.ONE
	if camera != null:
		var camera_offset := Vector3(2.6, 1.6, 7.8) if use_handoff else Vector3(0.0, 0.8, 5.4)
		var look_offset := Vector3(0.0, -4.0, -14.0) if use_handoff else Vector3(0.0, 0.0, -6.0)
		camera.global_position = operator.global_position + camera_offset
		_camera_follow_position = camera.global_position
		_camera_follow_basis = camera.global_basis
		_camera_follow_initialized = true
		camera.look_at(operator.global_position + look_offset, Vector3.UP)
		camera.fov = 56.0 if use_handoff else 38.0
		camera.reset_physics_interpolation()
		if operator != null:
			operator.reset_physics_interpolation()
	_start_music()


func _create_materials() -> void:
	_armor_material = _make_material(Color(0.19, 0.24, 0.27), 0.72, 0.46)
	_dark_material = _make_material(Color(0.055, 0.075, 0.09), 0.62, 0.58)
	_edge_material = _make_material(Color(0.38, 0.43, 0.44), 0.72, 0.38)
	_cyan_material = _make_material(Color(0.015, 0.58, 0.67), 0.15, 0.25, Color(0.02, 0.65, 0.78), 1.5)
	_amber_material = _make_material(Color(0.82, 0.42, 0.07), 0.18, 0.42, Color(0.9, 0.34, 0.035), 1.0)
	_warning_material = _make_material(Color(0.75, 0.08, 0.045), 0.12, 0.4, Color(0.9, 0.025, 0.008), 1.2)
	_kit_material = _make_material(Color(0.14, 0.19, 0.22), 0.58, 0.62)
	_rock_material = _make_material(Color(0.17, 0.17, 0.18), 0.24, 0.92)
	_add_surface_detail(_armor_material, 0.045, 0.16)
	_add_surface_detail(_kit_material, 0.07, 0.12)
	_add_surface_detail(_rock_material, 0.11, 0.38)
	_combat_material = _make_combat_material()
	_background_fighter_material = _make_material(Color.WHITE, 0.18, 0.52, Color.WHITE, 0.28)
	_background_fighter_material.vertex_color_use_as_albedo = true


func _add_surface_detail(material: StandardMaterial3D, frequency: float, normal_scale: float) -> void:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = frequency
	noise.fractal_octaves = 4
	noise.fractal_gain = 0.58

	var color_ramp := Gradient.new()
	color_ramp.set_color(0, Color(0.58, 0.58, 0.58))
	color_ramp.set_color(1, Color(1.0, 1.0, 1.0))
	var albedo_texture := NoiseTexture2D.new()
	albedo_texture.width = 128
	albedo_texture.height = 128
	albedo_texture.seamless = true
	albedo_texture.noise = noise
	albedo_texture.color_ramp = color_ramp
	material.albedo_texture = albedo_texture
	material.uv1_scale = Vector3(3.0, 3.0, 3.0)

	var normal_texture := NoiseTexture2D.new()
	normal_texture.width = 128
	normal_texture.height = 128
	normal_texture.seamless = true
	normal_texture.as_normal_map = true
	normal_texture.noise = noise.duplicate()
	material.normal_enabled = true
	material.normal_texture = normal_texture
	material.normal_scale = normal_scale


func _make_material(color: Color, metallic: float, roughness: float, emission := Color.BLACK, emission_energy := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material


func _make_combat_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add;

void vertex() {
	COLOR = INSTANCE_CUSTOM;
}

void fragment() {
	float pulse = 0.72 + 0.28 * sin(UV.y * 42.0 - TIME * 11.0);
	float ion_bands = 0.5 + 0.5 * sin(UV.y * 96.0 - TIME * 18.0);
	ALBEDO = COLOR.rgb * (0.55 + pulse * 0.45);
	EMISSION = COLOR.rgb * (2.8 + pulse * 2.2 + ion_bands * 2.4);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _create_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.006, 0.009, 0.018)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.12, 0.16, 0.22)
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	environment.glow_enabled = true
	environment.glow_intensity = 0.45
	var world_environment := $WorldEnvironment as WorldEnvironment
	world_environment.environment = environment


func _create_cinematic_effects() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CinematicEffects"
	layer.layer = -1
	add_child(layer)

	_cinematic_overlay = ColorRect.new()
	_cinematic_overlay.name = "PostFX"
	_cinematic_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cinematic_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cinematic_overlay.visible = true
	layer.add_child(_cinematic_overlay)

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float motion_blur_strength = 0.0;
uniform float aberration_pixels = 0.0;
uniform float film_grain_strength = 0.018;
uniform float vignette_strength = 0.22;
uniform float letterbox_fraction = 0.026;
uniform float grade_strength = 0.12;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 radial_blur = (uv - vec2(0.5)) * motion_blur_strength;
	vec2 color_shift = vec2(aberration_pixels * SCREEN_PIXEL_SIZE.x, 0.0);
	vec2 center_uv = clamp(uv, vec2(0.001), vec2(0.999));
	vec3 center = vec3(
		texture(screen_texture, center_uv + color_shift).r,
		texture(screen_texture, center_uv).g,
		texture(screen_texture, center_uv - color_shift).b
	);
	vec3 before = texture(screen_texture, clamp(center_uv - radial_blur, vec2(0.001), vec2(0.999))).rgb;
	vec3 after = texture(screen_texture, clamp(center_uv + radial_blur, vec2(0.001), vec2(0.999))).rgb;
	vec3 image = center * 0.6 + (before + after) * 0.2;
	float vignette = smoothstep(0.25, 0.78, length((uv - vec2(0.5)) * vec2(1.0, 0.78)));
	image *= 1.0 - vignette * vignette_strength;
	float grain = fract(sin(dot(floor(FRAGCOORD.xy) + floor(TIME * 24.0), vec2(12.9898, 78.233))) * 43758.5453) * 2.0 - 1.0;
	image += grain * film_grain_strength;
	image = mix(image, image * vec3(0.94, 1.0, 1.05), grade_strength);
	float edge = min(uv.y, 1.0 - uv.y);
	float bars = 1.0 - smoothstep(letterbox_fraction, letterbox_fraction + SCREEN_PIXEL_SIZE.y, edge);
	image = mix(image, vec3(0.0), bars);
	COLOR = vec4(image, 1.0);
}
"""
	_cinematic_material = ShaderMaterial.new()
	_cinematic_material.shader = shader
	_cinematic_overlay.material = _cinematic_material


func _create_space() -> void:
	var star_mesh := SphereMesh.new()
	star_mesh.radius = 0.055
	star_mesh.height = 0.11
	star_mesh.radial_segments = 4
	star_mesh.rings = 2
	var star_material := _make_material(Color(0.72, 0.82, 0.92), 0.0, 1.0, Color(0.7, 0.82, 1.0), 1.1)
	star_mesh.material = star_material

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = star_mesh
	multimesh.instance_count = 260
	multimesh.custom_aabb = AABB(Vector3(-100.0, -70.0, -950.0), Vector3(200.0, 140.0, 990.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 42017
	for index in range(multimesh.instance_count):
		var position := Vector3(
			rng.randf_range(-90.0, 90.0),
			rng.randf_range(-60.0, 60.0),
			rng.randf_range(-920.0, 35.0)
		)
		var scale_value := rng.randf_range(0.5, 1.6)
		var basis := Basis().scaled(Vector3.ONE * scale_value)
		multimesh.set_instance_transform(index, Transform3D(basis, position))

	var stars := MultiMeshInstance3D.new()
	stars.name = "Starfield"
	stars.multimesh = multimesh
	add_child(stars)
	_starfield_instance = stars


func _create_station() -> void:
	_add_box(Vector3(0.0, -2.7, -6.0), Vector3(10.0, 0.38, 24.0), _dark_material, "ChamberKeel")
	_add_box(Vector3(0.0, 2.6, -6.0), Vector3(10.0, 0.35, 24.0), _dark_material, "ChamberSpine")
	_add_box(Vector3(-4.85, 0.0, -6.0), Vector3(0.34, 5.0, 24.0), _dark_material, "PortRib")
	_add_box(Vector3(4.85, 0.0, -6.0), Vector3(0.34, 5.0, 24.0), _dark_material, "StarboardRib")

	for row in range(7):
		for column in range(-2, 3):
			_add_kit_piece("floor", Vector3(float(column) * 2.0, -2.46, -float(row) * 2.0), Vector3.ONE, Vector3.ZERO, _kit_material)
	for row in range(7):
		var z_position := -float(row) * 2.0
		_add_kit_piece("wall-window", Vector3(-4.65, 0.0, z_position), Vector3.ONE, Vector3(0.0, PI * 0.5, 0.0), _kit_material)
		_add_kit_piece("wall-window", Vector3(4.65, 0.0, z_position), Vector3.ONE, Vector3(0.0, PI * 0.5, 0.0), _kit_material)
		if row % 2 == 0:
			_add_kit_piece("pipe", Vector3(-4.05, 2.0, z_position), Vector3.ONE, Vector3(0.0, 0.0, PI * 0.5), _edge_material)
			_add_kit_piece("pipe", Vector3(4.05, 2.0, z_position), Vector3.ONE, Vector3(0.0, 0.0, PI * 0.5), _edge_material)

	for side in [-1.0, 1.0]:
		for z_position in [-2.0, -10.0, -18.0]:
			_add_kit_piece("structure-panel", Vector3(side * 4.2, 0.0, z_position), Vector3.ONE, Vector3(0.0, PI * 0.5, 0.0), _edge_material)
		_add_box(Vector3(side * 3.7, -2.05, -6.0), Vector3(0.12, 0.08, 22.0), _cyan_material, "DeckGuide")


func _create_planet() -> void:
	planet = Node3D.new()
	planet.name = "Planet"
	var surface_target_z := _operator_z_for_time(TOUCHDOWN_TIME) - OPERATOR_COLLIDER_LENGTH * 0.5 - LANDING_PAD_THICKNESS
	planet.position = Vector3(0.0, -45.0, surface_target_z - PLANET_RADIUS)
	add_child(planet)

	var globe := MeshInstance3D.new()
	globe.name = "Surface"
	var sphere := SphereMesh.new()
	sphere.radius = PLANET_RADIUS
	sphere.height = PLANET_RADIUS * 2.0
	sphere.radial_segments = 128
	sphere.rings = 64
	globe.mesh = sphere
	var surface_shader := Shader.new()
	surface_shader.code = """
shader_type spatial;
void fragment() {
	float longitude = UV.x * 6.2831853;
	float latitude = (UV.y - 0.5) * 3.1415926;
	float continents = sin(longitude * 2.0 + sin(latitude * 2.5) * 1.4)
		* cos(latitude * 2.8 + sin(longitude * 3.0) * 0.6);
	float land = smoothstep(0.04, 0.38, continents);
	float current = sin(latitude * 21.0 + sin(longitude * 2.0) * 1.2
		+ sin(longitude * 5.0 + latitude * 2.0) * 0.35);
	float cloud = smoothstep(0.45, 0.95, current);
	vec3 ocean = mix(vec3(0.008, 0.04, 0.1), vec3(0.018, 0.1, 0.18),
		0.5 + 0.5 * sin(longitude * 3.0 + latitude * 4.0));
	vec3 land_color = vec3(0.035, 0.16, 0.23);
	ALBEDO = mix(ocean, land_color, land * 0.55) + cloud * vec3(0.025, 0.055, 0.075);
	ROUGHNESS = 0.72;
	METALLIC = 0.08;
}
"""
	var surface_material := ShaderMaterial.new()
	surface_material.shader = surface_shader
	globe.material_override = surface_material
	planet.add_child(globe)

	var atmosphere := MeshInstance3D.new()
	atmosphere.name = "Atmosphere"
	var atmosphere_mesh := SphereMesh.new()
	atmosphere_mesh.radius = PLANET_RADIUS + 42.0
	atmosphere_mesh.height = atmosphere_mesh.radius * 2.0
	atmosphere_mesh.radial_segments = 96
	atmosphere_mesh.rings = 48
	atmosphere.mesh = atmosphere_mesh
	var atmosphere_shader := Shader.new()
	atmosphere_shader.code = """
shader_type spatial;
render_mode unshaded, cull_front, blend_add, depth_draw_never;
void fragment() {
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.2);
	ALBEDO = vec3(0.025, 0.24, 0.72);
	ALPHA = rim * 0.62;
}
"""
	var atmosphere_material := ShaderMaterial.new()
	atmosphere_material.shader = atmosphere_shader
	atmosphere.material_override = atmosphere_material
	planet.add_child(atmosphere)


func _create_landing_site() -> void:
	_landing_surface_z = planet.position.z + PLANET_RADIUS + LANDING_PAD_THICKNESS
	_landing_site = Node3D.new()
	_landing_site.name = "LandingSite"
	_landing_site.position = Vector3(0.0, 0.0, planet.position.z + PLANET_RADIUS + LANDING_PAD_THICKNESS * 0.5)
	_landing_site.visible = false
	add_child(_landing_site)

	var terrain_material := _make_material(Color(0.12, 0.16, 0.17), 0.18, 0.96)
	_add_surface_detail(terrain_material, 0.045, 0.2)
	var terrain := MeshInstance3D.new()
	terrain.name = "ApproachTerrain"
	var terrain_mesh := PlaneMesh.new()
	terrain_mesh.size = Vector2(90.0, 90.0)
	terrain_mesh.material = terrain_material
	terrain.mesh = terrain_mesh
	terrain.position.z = -LANDING_PAD_THICKNESS * 0.5 + 0.12
	terrain.rotation.x = PI * 0.5
	_landing_site.add_child(terrain)

	var deck := MeshInstance3D.new()
	deck.name = "AssaultLandingDeck"
	var deck_mesh := CylinderMesh.new()
	deck_mesh.top_radius = 18.0
	deck_mesh.bottom_radius = 18.0
	deck_mesh.height = LANDING_PAD_THICKNESS
	deck_mesh.radial_segments = 48
	deck_mesh.material = _dark_material
	deck.mesh = deck_mesh
	deck.rotation.x = PI * 0.5
	_landing_site.add_child(deck)

	for lane in [
		{"name": "BlueApproach", "x": -4.0, "material": _cyan_material},
		{"name": "AmberApproach", "x": 4.0, "material": _amber_material}
	]:
		var rail := _add_box_to(
			_landing_site,
			Vector3(float(lane["x"]), 0.0, LANDING_PAD_THICKNESS * 0.5 + 0.055),
			Vector3(0.72, 26.0, 0.08),
			lane["material"],
			String(lane["name"])
		)
		rail.material_override = lane["material"]
		for dash_index in range(4):
			_add_box_to(
				_landing_site,
				Vector3(float(lane["x"]), -14.0 + float(dash_index) * 9.0, LANDING_PAD_THICKNESS * 0.5 + 0.11),
				Vector3(1.3, 0.24, 0.1),
				_edge_material,
				"%s_Marker_%d" % [String(lane["name"]), dash_index + 1]
			)

	for side in [-1.0, 1.0]:
		var beacon := _add_box_to(
			_landing_site,
			Vector3(side * 14.5, 0.0, 1.65),
			Vector3(0.48, 0.48, 2.4),
			_edge_material,
			"ApproachBeacon"
		)
		beacon.material_override = _edge_material
		_add_sphere_to(
			_landing_site,
			Vector3(side * 14.5, 0.0, 2.9),
			0.32,
			_cyan_material if side < 0.0 else _amber_material,
			"BeaconLamp"
		)


func _create_operator() -> void:
	operator = CharacterBody3D.new()
	operator.name = "Operator"
	operator.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	operator.collision_layer = 1
	operator.collision_mask = 0
	add_child(operator)

	var suit_collision := CollisionShape3D.new()
	suit_collision.name = "SuitCollision"
	var suit_capsule := CapsuleShape3D.new()
	suit_capsule.radius = 0.46
	suit_capsule.height = OPERATOR_COLLIDER_LENGTH
	suit_collision.shape = suit_capsule
	operator.add_child(suit_collision)
	_add_box_to(operator, Vector3(0.0, 0.1, 0.0), Vector3(0.88, 1.15, 0.56), _armor_material, "TorsoPlate")
	_add_box_to(operator, Vector3(0.0, -0.72, 0.02), Vector3(0.72, 0.42, 0.5), _dark_material, "HipAssembly")
	_add_box_to(operator, Vector3(0.0, 0.3, 0.43), Vector3(0.76, 0.92, 0.46), _dark_material, "LifeSupportPack")
	_add_box_to(operator, Vector3(0.0, 0.43, 0.69), Vector3(0.65, 0.24, 0.18), _edge_material, "PackBrace")
	_add_box_to(operator, Vector3(0.0, 1.03, 0.04), Vector3(0.74, 0.7, 0.64), _armor_material, "AngularHelmet")
	_add_box_to(operator, Vector3(0.0, 1.02, -0.3), Vector3(0.5, 0.19, 0.035), _amber_material, "Visor")
	_add_box_to(operator, Vector3(0.0, 0.08, -0.3), Vector3(0.52, 0.54, 0.09), _edge_material, "ChestGuard")
	_add_box_to(operator, Vector3(0.0, 0.12, -0.355), Vector3(0.12, 0.4, 0.035), _cyan_material, "ChestTelemetry")

	_thruster_core_material = _cyan_material.duplicate() as StandardMaterial3D
	for side in [-1.0, 1.0]:
		_add_box_to(operator, Vector3(side * 0.63, 0.42, 0.02), Vector3(0.64, 0.46, 0.7), _edge_material, "ShoulderPauldron")
		_add_cylinder_to(operator, Vector3(side * 0.66, 0.29, 0.03), Vector3(0.0, 0.0, PI * 0.5), 0.16, 0.34, _dark_material, "ShoulderBearing")
		_add_box_to(operator, Vector3(side * 0.79, -0.03, 0.0), Vector3(0.37, 0.66, 0.46), _armor_material, "UpperArm")
		_add_sphere_to(operator, Vector3(side * 0.84, -0.34, 0.0), 0.16, _edge_material, "ElbowJoint")
		_add_box_to(operator, Vector3(side * 0.84, -0.48, -0.02), Vector3(0.42, 0.57, 0.52), _dark_material, "Forearm")
		_add_box_to(operator, Vector3(side * 0.32, -1.24, 0.02), Vector3(0.39, 0.75, 0.48), _armor_material, "ThighPlate")
		_add_cylinder_to(operator, Vector3(side * 0.32, -1.63, 0.04), Vector3(0.0, 0.0, PI * 0.5), 0.18, 0.4, _dark_material, "KneeActuator")
		_add_box_to(operator, Vector3(side * 0.34, -1.86, 0.03), Vector3(0.43, 0.61, 0.55), _edge_material, "ShinPlate")
		_add_box_to(operator, Vector3(side * 0.34, -2.24, -0.1), Vector3(0.56, 0.3, 0.72), _dark_material, "MagBoot")
		_add_cylinder_to(operator, Vector3(side * 0.18, 0.44, 0.73), Vector3.ZERO, 0.1, 0.68, _edge_material, "LifeSupportCanister")
		_add_cylinder_to(operator, Vector3(side * 0.3, 0.0, 0.72), Vector3(PI * 0.5, 0.0, 0.0), 0.19, 0.48, _edge_material, "ThrusterBell")
		_add_cylinder_to(operator, Vector3(side * 0.3, 0.0, 0.96), Vector3(PI * 0.5, 0.0, 0.0), 0.1, 0.035, _thruster_core_material, "ThrusterCore")
		_add_box_to(operator, Vector3(side * 0.54, 0.4, 0.39), Vector3(0.12, 0.19, 0.12), _amber_material, "ShoulderSignal")

	_add_box_to(operator, Vector3(0.0, -0.65, 0.36), Vector3(0.12, 1.9, 0.13), _edge_material, "SpinalActuator")

	_operator_visual = Node3D.new()
	_operator_visual.name = "SuitVisual"
	operator.add_child(_operator_visual)
	for child in operator.get_children():
		if child is MeshInstance3D:
			child.reparent(_operator_visual)
	_head_camera_anchor = Marker3D.new()
	_head_camera_anchor.name = "HeadCameraAnchor"
	_head_camera_anchor.position = Vector3(0.0, 1.48, 0.04)
	_head_camera_anchor.rotation.x = PI * 0.5
	_operator_visual.add_child(_head_camera_anchor)


func _add_sphere_to(parent: Node3D, position: Vector3, radius: float, material: StandardMaterial3D, node_name: String) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 12
	sphere.rings = 8
	mesh_instance.mesh = sphere
	mesh_instance.position = position
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	return mesh_instance


func _update_operator_impulse(delta: float) -> void:
	if _operator_visual == null:
		return
	var target_rotation := Vector3(
		-clampf(vertical_velocity * 0.04, -0.14, 0.14) - _thruster_impulse * 0.075,
		clampf(lateral_velocity * vertical_velocity * 0.004, -0.04, 0.04),
		-clampf(lateral_velocity * 0.04, -0.18, 0.18)
	)
	_visual_rotation_velocity += (target_rotation - _visual_rotation_offset) * 38.0 * delta
	_visual_rotation_velocity *= exp(-8.5 * delta)
	_visual_rotation_offset += _visual_rotation_velocity * delta
	_operator_visual.rotation = _visual_rotation_offset

	var lateral_load := clampf(absf(lateral_velocity) / 4.5, 0.0, 1.0)
	var vertical_load := clampf(absf(vertical_velocity) / 3.5, 0.0, 1.0)
	var target_scale := Vector3(
		1.0 + vertical_load * 0.045,
		1.0 - maxf(lateral_load, vertical_load) * 0.035,
		1.0 + lateral_load * 0.04 + _thruster_impulse * 0.04
	)
	_visual_scale_velocity += (target_scale - _visual_scale_offset) * 46.0 * delta
	_visual_scale_velocity *= exp(-10.0 * delta)
	_visual_scale_offset += _visual_scale_velocity * delta
	_operator_visual.scale = _visual_scale_offset
	if _thruster_core_material != null:
		_thruster_core_material.emission_energy_multiplier = lerpf(1.5, 5.0, _thruster_impulse)


func _create_squad_formation() -> void:
	_formation_suit_root = Node3D.new()
	_formation_suit_root.name = "SquadFormation"
	_formation_suit_root.visible = false
	add_child(_formation_suit_root)

	var helmet_mesh := SphereMesh.new()
	helmet_mesh.radius = 0.28
	helmet_mesh.height = 0.52
	helmet_mesh.radial_segments = 12
	helmet_mesh.rings = 6
	helmet_mesh.material = _armor_material

	var part_specs: Array[Dictionary] = [
		{"name": "Torso", "mesh": _make_box_mesh(Vector3(0.78, 1.2, 0.56), _armor_material), "offsets": [Vector3(0.0, 0.08, 0.0)]},
		{"name": "Hip", "mesh": _make_box_mesh(Vector3(0.66, 0.45, 0.52), _dark_material), "offsets": [Vector3(0.0, -0.72, 0.02)]},
		{"name": "Legs", "mesh": _make_box_mesh(Vector3(0.32, 0.9, 0.44), _edge_material), "offsets": [Vector3(-0.2, -1.38, 0.02), Vector3(0.2, -1.38, 0.02)]},
		{"name": "Helmet", "mesh": helmet_mesh, "offsets": [Vector3(0.0, 1.0, 0.0)]},
		{"name": "Shoulders", "mesh": _make_box_mesh(Vector3(1.38, 0.44, 0.64), _edge_material), "offsets": [Vector3(0.0, 0.43, 0.0)]},
		{"name": "Arms", "mesh": _make_box_mesh(Vector3(0.3, 0.9, 0.4), _armor_material), "offsets": [Vector3(-0.76, -0.12, 0.0), Vector3(0.76, -0.12, 0.0)]},
		{"name": "LifeSupport", "mesh": _make_box_mesh(Vector3(0.62, 0.92, 0.64), _dark_material), "offsets": [Vector3(0.0, 0.22, 0.42)]},
		{"name": "Visor", "mesh": _make_box_mesh(Vector3(0.38, 0.13, 0.06), _amber_material), "offsets": [Vector3(0.0, 1.02, -0.26)]},
		{"name": "ChestTelemetry", "mesh": _make_box_mesh(Vector3(0.13, 0.3, 0.06), _cyan_material), "offsets": [Vector3(0.0, 0.12, -0.31)]},
		{"name": "ThrusterPack", "mesh": _make_box_mesh(Vector3(0.46, 0.2, 0.16), _cyan_material), "offsets": [Vector3(0.0, 0.1, 0.77)]}
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 997
	for index in range(COMPANION_SUIT_COUNT):
		var row := index / 2
		var side := -1.0 if index % 2 == 0 else 1.0
		var suit_actor := Node3D.new()
		suit_actor.name = "SquadSuit%02d_%s" % [index + 1, SQUAD_CALLSIGNS[index]]
		_formation_suit_root.add_child(suit_actor)
		for part in part_specs:
			var part_mesh: Mesh = part["mesh"]
			var offsets: Array = part["offsets"]
			for offset_index in range(offsets.size()):
				var mesh_instance := MeshInstance3D.new()
				mesh_instance.name = "%s_%d" % [String(part["name"]), offset_index + 1]
				mesh_instance.mesh = part_mesh
				mesh_instance.position = offsets[offset_index]
				if index == SQUAD_SIGNAL_MEMBER_INDEX and String(part["name"]) == "ChestTelemetry":
					_squad_signal_material = _cyan_material.duplicate() as StandardMaterial3D
					mesh_instance.material_override = _squad_signal_material
				suit_actor.add_child(mesh_instance)
		_formation_suit_actors.append(suit_actor)
		_formation_suit_profiles.append({
			"base": Vector3(side * (4.0 + float(row % 2) * 0.55), (float(row) - 1.5) * 1.15, -10.0 - float(row) * 3.0),
			"phase": rng.randf_range(0.0, TAU),
			"scale": rng.randf_range(1.0, 1.15)
		})


func _make_box_mesh(size: Vector3, material: StandardMaterial3D) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	return mesh


func _create_formation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 149
	for index in range(CLOSE_FIGHTER_COUNT):
		var x := rng.randf_range(-24.0, 24.0)
		var y := rng.randf_range(-15.0, 15.0)
		var z := rng.randf_range(-180.0, 100.0)
		var scale_value := rng.randf_range(0.72, 1.45)
		var hostile := index % 2 == 0
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var clearance := rng.randf_range(ESCORT_MIN_CLEARANCE, 34.0)
		var ship := _create_ship(
			"Raider%02d" % index if hostile else "SquadFighter%02d" % index,
			Vector3(x, y, z),
			scale_value,
			_edge_material if index % 4 == 0 else _armor_material,
			hostile
		)
		ship.visible = false
		_escort_ships.append(ship)
		_escort_profiles.append({
			"side": side,
			"clearance": clearance,
			"start_x": rng.randf_range(clearance + 30.0, 100.0),
			"end_x": rng.randf_range(clearance + 30.0, 100.0),
			"start_y": rng.randf_range(-42.0, 42.0),
			"lane_y": rng.randf_range(-18.0, 18.0),
			"end_y": rng.randf_range(-42.0, 42.0),
			"phase": rng.randf_range(0.0, TAU),
			"pass_phase": rng.randf(),
			"pass_speed": rng.randf_range(0.035, 0.09),
			"hostile": hostile
		})


func _create_background_fighters() -> void:
	var silhouette := BoxMesh.new()
	silhouette.size = Vector3(0.8, 0.2, 3.8)
	silhouette.material = _background_fighter_material

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = silhouette
	multimesh.instance_count = BACKGROUND_FIGHTER_COUNT
	multimesh.custom_aabb = AABB(Vector3(-500.0, -360.0, -2500.0), Vector3(1000.0, 720.0, 3300.0))

	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 613
	for index in range(multimesh.instance_count):
		var hostile := index % 2 == 0
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		_background_fighter_profiles.append({
			"side": side,
			"start_x": rng.randf_range(140.0, 320.0),
			"lane_x": rng.randf_range(85.0, 180.0),
			"end_x": rng.randf_range(140.0, 320.0),
			"start_y": rng.randf_range(-160.0, 160.0),
			"lane_y": rng.randf_range(-110.0, 110.0),
			"end_y": rng.randf_range(-160.0, 160.0),
			"phase": rng.randf(),
			"speed": rng.randf_range(0.004, 0.012),
			"scale": rng.randf_range(0.65, 1.25),
			"hostile": hostile
		})
		multimesh.set_instance_color(
			index,
			Color(0.72, 0.2, 0.13, 1.0) if hostile else Color(0.24, 0.68, 0.82, 1.0)
		)
		multimesh.set_instance_transform(index, Transform3D.IDENTITY)

	_background_fighter_instance = MultiMeshInstance3D.new()
	_background_fighter_instance.name = "DistantWarbands"
	_background_fighter_instance.multimesh = multimesh
	_background_fighter_instance.visible = false
	add_child(_background_fighter_instance)


func _create_ship(ship_name: String, position: Vector3, scale_value: float, hull_material: StandardMaterial3D, hostile: bool) -> Node3D:
	var ship := Node3D.new()
	ship.name = ship_name
	ship.position = position
	ship.scale = Vector3.ONE * scale_value
	add_child(ship)
	_add_box_to(ship, Vector3(0.0, 0.0, 0.0), Vector3(1.55, 0.62, 4.4), hull_material, "Keel")
	_add_box_to(ship, Vector3(0.0, 0.14, -1.85), Vector3(0.84, 0.48, 1.2), _edge_material, "CommandSpine")
	for side in [-1.0, 1.0]:
		_add_box_to(ship, Vector3(side * 1.18, -0.08, 0.35), Vector3(1.05, 0.18, 2.65), _dark_material, "Wing")
		_add_box_to(ship, Vector3(side * 0.38, -0.14, 2.22), Vector3(0.3, 0.24, 0.34), _warning_material if hostile else _cyan_material, "DriveLight")
	return ship


func _create_player_combat_target() -> void:
	_player_target = _create_ship("CrossingRaider", Vector3(0.0, 0.0, -80.0), 1.15, _warning_material, true)
	_player_target.visible = false

	var tracer_mesh := CylinderMesh.new()
	tracer_mesh.top_radius = 0.035
	tracer_mesh.bottom_radius = 0.035
	tracer_mesh.height = 1.8
	tracer_mesh.radial_segments = 8
	tracer_mesh.material = _cyan_material
	_player_shot_tracer = MeshInstance3D.new()
	_player_shot_tracer.name = "PlayerFireTracer"
	_player_shot_tracer.mesh = tracer_mesh
	_player_shot_tracer.visible = false
	add_child(_player_shot_tracer)


func _create_combat_effects() -> void:
	var bolt_mesh := CylinderMesh.new()
	bolt_mesh.top_radius = 0.12
	bolt_mesh.bottom_radius = 0.018
	bolt_mesh.height = 3.0
	bolt_mesh.radial_segments = 8
	bolt_mesh.rings = 2
	bolt_mesh.material = _combat_material

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = bolt_mesh
	multimesh.instance_count = SHIP_PROJECTILE_COUNT + COVER_FIRE_COUNT + PLANET_FIRE_COUNT
	multimesh.custom_aabb = AABB(Vector3(-1500.0, -1500.0, -6500.0), Vector3(3000.0, 3000.0, 7000.0))

	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 1729
	for index in range(SHIP_PROJECTILE_COUNT):
		var source_index := rng.randi_range(0, _escort_ships.size() - 1)
		var source_hostile := bool(_escort_profiles[source_index]["hostile"])
		var target_index := source_index
		for offset in range(1, _escort_ships.size()):
			var candidate := (source_index + offset) % _escort_ships.size()
			if bool(_escort_profiles[candidate]["hostile"]) != source_hostile:
				target_index = candidate
				break
		multimesh.set_instance_custom_data(index, Color(1.0, 0.12, 0.07, 1.0) if source_hostile else Color(0.12, 0.76, 1.0, 1.0))
		multimesh.set_instance_transform(index, Transform3D.IDENTITY)
		_combat_profiles.append({
			"kind": "ship",
			"source": source_index,
			"target": target_index,
			"phase": rng.randf(),
			"speed": rng.randf_range(1.1, 2.1)
		})

	for index in range(COVER_FIRE_COUNT):
		var instance_index := SHIP_PROJECTILE_COUNT + index
		multimesh.set_instance_custom_data(instance_index, Color(1.0, 0.48, 0.08, 1.0))
		multimesh.set_instance_transform(instance_index, Transform3D.IDENTITY)
		_combat_profiles.append({
			"kind": "cover",
			"x": rng.randf_range(-24.0, 24.0),
			"y": rng.randf_range(-16.0, 16.0),
			"phase": rng.randf(),
			"speed": rng.randf_range(0.12, 0.28)
		})

	for index in range(PLANET_FIRE_COUNT):
		var instance_index := SHIP_PROJECTILE_COUNT + COVER_FIRE_COUNT + index
		multimesh.set_instance_custom_data(instance_index, Color(1.0, 0.08, 0.025, 1.0))
		multimesh.set_instance_transform(instance_index, Transform3D.IDENTITY)
		_combat_profiles.append({
			"kind": "planet",
			"x": rng.randf_range(-1200.0, 1200.0),
			"y": rng.randf_range(-1200.0, 1200.0),
			"target_x": rng.randf_range(-5.0, 5.0),
			"target_y": rng.randf_range(-3.0, 3.0),
			"phase": rng.randf(),
			"speed": rng.randf_range(0.075, 0.16)
		})

	_combat_multimesh_instance = MultiMeshInstance3D.new()
	_combat_multimesh_instance.name = "BattleFire"
	_combat_multimesh_instance.multimesh = multimesh
	_combat_multimesh_instance.visible = false
	add_child(_combat_multimesh_instance)


func _update_formation() -> void:
	if operator == null:
		return
	var battle_active := elapsed >= EJECTION_START and elapsed < BATTLE_END
	for index in range(_escort_ships.size()):
		var ship := _escort_ships[index]
		ship.visible = battle_active
		if not battle_active:
			continue
		var profile := _escort_profiles[index]
		var hostile := bool(profile["hostile"])
		var pass_progress := fposmod((elapsed - EJECTION_START) * float(profile["pass_speed"]) + float(profile["pass_phase"]), 1.0)
		if hostile:
			pass_progress = 1.0 - pass_progress
		var relative_position := _escort_trajectory(profile, pass_progress)
		ship.position = operator.position + relative_position
		var tangent := _escort_trajectory(profile, minf(pass_progress + 0.01, 1.0)) - _escort_trajectory(profile, maxf(pass_progress - 0.01, 0.0))
		if hostile:
			tangent = -tangent
		if tangent.length_squared() > 0.0001:
			ship.look_at(ship.position + tangent.normalized(), Vector3.UP)


func _escort_trajectory(profile: Dictionary, progress: float) -> Vector3:
	var side := float(profile["side"])
	var clearance := float(profile["clearance"])
	var start := Vector3(side * float(profile["start_x"]), float(profile["start_y"]), -1300.0)
	var control_one := Vector3(side * maxf(clearance * 2.0, 72.0), lerpf(float(profile["start_y"]), float(profile["lane_y"]), 0.5), -600.0)
	var control_two := Vector3(side * clearance, float(profile["lane_y"]), 200.0)
	var end := Vector3(side * float(profile["end_x"]), float(profile["end_y"]), 700.0)
	return start.bezier_interpolate(control_one, control_two, end, clampf(progress, 0.0, 1.0))


func _update_squad_formation() -> void:
	if _formation_suit_root == null or operator == null:
		return
	var formation_active := elapsed >= EJECTION_START and elapsed < BATTLE_END
	_formation_suit_root.visible = formation_active
	if not formation_active:
		return

	var instability := _freefall_instability(elapsed)
	for suit_index in range(_formation_suit_profiles.size()):
		var profile := _formation_suit_profiles[suit_index]
		var phase := elapsed * 0.82 + float(profile["phase"])
		var base: Vector3 = profile["base"]
		var position := operator.global_position + base + Vector3(
			sin(phase) * 0.55 * instability,
			cos(phase * 0.73) * 0.42 * instability,
			sin(phase * 0.51) * 1.3 * instability
		)
		if suit_index == SQUAD_SIGNAL_MEMBER_INDEX:
			var signal_separation := _ease01((elapsed - MOTH_SIGNAL_LOSS_TIME) / 3.0) * (1.0 - _ease01((elapsed - MOTH_SIGNAL_REJOIN_TIME + 5.0) / 5.0))
			position += Vector3(-4.5, 3.8, -4.0) * signal_separation
		var rotation := Vector3(
			-PI * 0.5 + _camera_noise.get_noise_1d(phase + 31.0) * 0.035 * instability,
			sin(phase * 0.42) * 0.11 * instability,
			cos(phase * 0.58) * 0.09 * instability
		)
		var suit_actor := _formation_suit_actors[suit_index]
		suit_actor.global_position = position
		suit_actor.rotation = rotation
		suit_actor.scale = Vector3.ONE * float(profile["scale"])


func _update_background_fighters() -> void:
	if _background_fighter_instance == null or operator == null:
		return
	var battle_active := elapsed >= EJECTION_START and elapsed < BATTLE_END
	_background_fighter_instance.visible = battle_active
	if not battle_active:
		return

	var multimesh := _background_fighter_instance.multimesh
	_background_fighter_instance.global_position = operator.global_position
	for index in range(_background_fighter_profiles.size()):
		var profile := _background_fighter_profiles[index]
		var progress := fposmod((elapsed - EJECTION_START) * float(profile["speed"]) + float(profile["phase"]), 1.0)
		var hostile := bool(profile["hostile"])
		if hostile:
			progress = 1.0 - progress
		var relative_position := _background_fighter_trajectory(profile, progress)
		var position := relative_position
		var tangent := _background_fighter_trajectory(profile, minf(progress + 0.01, 1.0)) - _background_fighter_trajectory(profile, maxf(progress - 0.01, 0.0))
		if hostile:
			tangent = -tangent
		var scale_value := float(profile["scale"])
		var basis := Basis.looking_at(tangent.normalized(), Vector3.UP).scaled(Vector3.ONE * scale_value)
		multimesh.set_instance_transform(index, Transform3D(basis, position))


func _background_fighter_trajectory(profile: Dictionary, progress: float) -> Vector3:
	var side := float(profile["side"])
	var start := Vector3(side * float(profile["start_x"]), float(profile["start_y"]), -2200.0)
	var control_one := Vector3(side * float(profile["lane_x"]), lerpf(float(profile["start_y"]), float(profile["lane_y"]), 0.5), -1000.0)
	var control_two := Vector3(side * float(profile["lane_x"]), lerpf(float(profile["lane_y"]), float(profile["end_y"]), 0.5), -250.0)
	var end := Vector3(side * float(profile["end_x"]), float(profile["end_y"]), 700.0)
	return start.bezier_interpolate(control_one, control_two, end, clampf(progress, 0.0, 1.0))


func _update_combat_effects() -> void:
	if _combat_multimesh_instance == null:
		return
	var battle_active := elapsed >= EJECTION_START and elapsed < BATTLE_END
	_combat_multimesh_instance.visible = battle_active
	if not battle_active:
		return

	var multimesh := _combat_multimesh_instance.multimesh
	_combat_multimesh_instance.global_position = operator.global_position
	for index in range(_combat_profiles.size()):
		var profile := _combat_profiles[index]
		var projectile_transform := _combat_projectile_transform(profile, elapsed)
		if String(profile["kind"]) == "planet":
			var fire_scale := maxf(_planet_fire_intensity(elapsed), 0.001)
			projectile_transform.basis = projectile_transform.basis.scaled(Vector3.ONE * fire_scale)
		projectile_transform.origin -= operator.global_position
		multimesh.set_instance_transform(index, projectile_transform)


func _update_combat_target() -> void:
	_active_combat_target_index = -1
	if _player_target == null or operator == null:
		return

	for target_index in range(COMBAT_TARGET_EVENTS.size()):
		var event := COMBAT_TARGET_EVENTS[target_index]
		var start := float(event["start"])
		var end := float(event["end"])
		if elapsed < start:
			break
		if elapsed >= end:
			if _combat_target_results[target_index] == "PENDING":
				_combat_target_results[target_index] = "MISSED"
				integrity = maxf(integrity - 6.0, 0.0)
				_announce_radio("COMMS // " + String(event["miss_line"]))
			continue

		_active_combat_target_index = target_index
		var crossing := clampf((elapsed - start) / (end - start), 0.0, 1.0)
		var relative_position := Vector3(
			lerpf(float(event["from_x"]), float(event["to_x"]), crossing),
			lerpf(float(event["from_y"]), float(event["to_y"]), crossing),
			-80.0
		)
		_player_target.global_position = operator.global_position + relative_position
		_player_target.look_at(operator.global_position, Vector3.UP)
		_player_target.visible = _combat_target_results[target_index] == "PENDING"
		return

	_player_target.visible = false


func _fire_player_weapon() -> bool:
	if _active_combat_target_index < 0 or _player_weapon_cooldown_remaining > 0.0:
		return false
	var target_event := COMBAT_TARGET_EVENTS[_active_combat_target_index]
	if _combat_target_results[_active_combat_target_index] != "PENDING":
		return false

	_player_weapon_cooldown_remaining = PLAYER_WEAPON_COOLDOWN
	var shot_direction := (_player_target.global_position - camera.global_position).normalized()
	_player_shot_tracer.global_position = camera.global_position + shot_direction * 4.0
	_player_shot_tracer.global_basis = Basis.looking_at(shot_direction, Vector3.UP) * Basis(Vector3.RIGHT, PI * 0.5)
	_player_shot_tracer.visible = true
	_player_shot_tracer_time = 0.1

	var viewport_center := get_viewport().get_visible_rect().size * 0.5
	var target_screen_position := camera.unproject_position(_player_target.global_position)
	var hit := not camera.is_position_behind(_player_target.global_position) \
		and target_screen_position.distance_to(viewport_center) <= PLAYER_WEAPON_AIM_RADIUS
	if hit:
		_combat_target_results[_active_combat_target_index] = "HIT"
		_player_target.visible = false
		_announce_radio("COMMS // " + String(target_event["hit_line"]))
	else:
		_announce_radio("COMMS // GUNNER: Shot wide. Lead the target.")
	_update_navigation_hud()
	return hit


func _combat_projectile_transform(profile: Dictionary, projectile_time: float) -> Transform3D:
	var source: Vector3
	var target: Vector3
	match String(profile["kind"]):
		"ship":
			source = _escort_ships[int(profile["source"])].global_position
			target = _escort_ships[int(profile["target"])].global_position
		"cover":
			source = operator.global_position + Vector3(float(profile["x"]), float(profile["y"]), -170.0)
			target = operator.global_position + Vector3(-float(profile["x"]) * 0.35, float(profile["y"]) * 0.2, -520.0)
		"planet":
			var planet_x := float(profile["x"])
			var planet_y := float(profile["y"])
			var surface_z := sqrt(maxf(PLANET_RADIUS * PLANET_RADIUS - planet_x * planet_x - planet_y * planet_y, 0.0))
			source = planet.global_position + Vector3(planet_x, planet_y, surface_z)
			target = operator.global_position + Vector3(float(profile["target_x"]), float(profile["target_y"]), 12.0)
		_:
			return Transform3D.IDENTITY
	var direction := target - source
	if direction.length_squared() < 0.01:
		return Transform3D.IDENTITY
	var progress := fposmod(projectile_time * float(profile["speed"]) + float(profile["phase"]), 1.0)
	var position := source.lerp(target, progress)
	var basis := Basis.looking_at(direction.normalized(), Vector3.UP) * Basis(Vector3.RIGHT, PI * 0.5)
	return Transform3D(basis, position)


func _create_hazards() -> void:
	for index in range(HAZARD_EVENTS.size()):
		_create_hazard_field(HAZARD_EVENTS[index], index)


func _create_hazard_field(event: Dictionary, hazard_index: int) -> void:
	var field := Node3D.new()
	field.name = String(event["node"])
	var center_x := float(event["x"])
	var center_y := float(event["y"])
	var start := float(event["start"])
	var end := float(event["end"])
	field.position = Vector3(center_x, center_y, _operator_z_for_time((start + end) * 0.5))
	add_child(field)
	_create_encounter_art(field, String(event["style"]))

	var contact_area := Area3D.new()
	contact_area.name = "ContactArea"
	contact_area.collision_layer = 0
	contact_area.collision_mask = 1
	contact_area.monitoring = true
	var contact_shape := CollisionShape3D.new()
	contact_shape.name = "DangerVolume"
	var danger_volume := BoxShape3D.new()
	danger_volume.size = Vector3(2.6, 3.2, maxf((end - start) * DESCENT_SPEED - OPERATOR_COLLIDER_LENGTH, 0.1))
	contact_shape.shape = danger_volume
	contact_area.add_child(contact_shape)
	field.add_child(contact_area)
	contact_area.body_entered.connect(_on_hazard_body_entered.bind(hazard_index))
	_create_hazard_fragments(field, hazard_index, event)


func _create_encounter_art(field: Node3D, style: String) -> void:
	match style:
		"carrier":
			_add_box_to(field, Vector3(0.0, 0.0, 0.0), Vector3(1.8, 1.35, 8.5), _dark_material, "CarrierKeel")
			_add_box_to(field, Vector3(0.0, 0.1, -3.2), Vector3(1.55, 1.15, 2.4), _edge_material, "CarrierBridge")
			var port_wing := _add_box_to(field, Vector3(-1.9, -0.55, 0.4), Vector3(1.6, 0.24, 3.1), _armor_material, "TornPortWing")
			port_wing.rotation = Vector3(0.25, 0.0, 0.32)
			var starboard_wing := _add_box_to(field, Vector3(1.75, 0.35, 1.7), Vector3(1.3, 0.2, 2.3), _dark_material, "BrokenStarboardWing")
			starboard_wing.rotation = Vector3(-0.3, 0.18, -0.42)
			_add_cylinder_to(field, Vector3(0.0, 0.0, 4.3), Vector3(PI * 0.5, 0.0, 0.0), 0.58, 1.8, _amber_material, "ExposedDrive")
		"interceptor":
			_add_box_to(field, Vector3(0.0, 0.0, 0.2), Vector3(1.0, 0.86, 6.8), _edge_material, "InterceptorFuselage")
			var intact_wing := _add_box_to(field, Vector3(-1.2, 0.05, 0.8), Vector3(1.6, 0.18, 2.6), _armor_material, "IntactWing")
			intact_wing.rotation.z = 0.12
			var snapped_wing := _add_box_to(field, Vector3(1.55, -0.85, 2.1), Vector3(1.25, 0.18, 1.65), _dark_material, "SnappedWing")
			snapped_wing.rotation = Vector3(0.3, 0.0, -0.62)
			_add_cylinder_to(field, Vector3(0.0, 0.0, 3.5), Vector3(PI * 0.5, 0.0, 0.0), 0.32, 1.0, _warning_material, "BurningNozzle")
		"rock_shear":
			_add_kit_piece("rocks", Vector3(-1.0, 0.5, 0.0), Vector3(1.8, 1.6, 2.0), Vector3(0.2, 0.55, 0.15), _rock_material, field)
			_add_kit_piece("rocks", Vector3(1.0, -0.5, -2.4), Vector3(1.5, 1.7, 1.8), Vector3(-0.25, 1.1, 0.35), _rock_material, field)
			_add_kit_piece("rocks", Vector3(0.2, 0.3, 3.0), Vector3(1.1, 1.2, 1.5), Vector3(0.4, 0.2, -0.5), _rock_material, field)
		"engine":
			_add_cylinder_to(field, Vector3(0.0, 0.0, 0.0), Vector3(PI * 0.5, 0.0, 0.0), 0.92, 3.4, _dark_material, "DriveHousing")
			_add_cylinder_to(field, Vector3(0.0, 0.0, 1.3), Vector3(PI * 0.5, 0.0, 0.0), 0.62, 1.2, _warning_material, "RupturedCore")
			var torn_panel := _add_box_to(field, Vector3(-1.45, 0.35, -0.2), Vector3(0.35, 2.2, 2.8), _edge_material, "TornEnginePanel")
			torn_panel.rotation.z = 0.45
			_add_cylinder_to(field, Vector3(1.1, -0.65, 1.6), Vector3(0.2, 0.0, PI * 0.5), 0.12, 2.0, _armor_material, "SeveredConduit")
		"cargo":
			_add_cylinder_to(field, Vector3(-1.0, 0.3, -1.5), Vector3(0.22, 0.35, 0.3), 0.58, 3.4, _edge_material, "CargoDrumA")
			_add_cylinder_to(field, Vector3(1.0, -0.6, 1.0), Vector3(-0.4, 0.2, -0.25), 0.48, 2.8, _dark_material, "CargoDrumB")
			_add_cylinder_to(field, Vector3(0.1, 1.0, 3.2), Vector3(0.45, -0.1, 0.55), 0.38, 2.2, _warning_material, "LeakingCanister")
			_add_box_to(field, Vector3(0.0, -1.1, -2.5), Vector3(2.0, 0.16, 1.4), _armor_material, "CargoDeck")
		"hull":
			var upper_plate := _add_box_to(field, Vector3(-0.85, 0.75, -1.4), Vector3(2.2, 0.22, 3.6), _edge_material, "UpperHullPlate")
			upper_plate.rotation = Vector3(0.25, 0.1, 0.48)
			var lower_plate := _add_box_to(field, Vector3(0.95, -0.75, 1.1), Vector3(2.5, 0.2, 3.0), _dark_material, "LowerHullPlate")
			lower_plate.rotation = Vector3(-0.38, -0.2, -0.55)
			_add_cylinder_to(field, Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, PI * 0.5), 0.12, 4.6, _armor_material, "ExposedFrame")
			_add_kit_piece("rocks", Vector3(0.25, 0.1, 3.2), Vector3(0.85, 0.7, 1.1), Vector3(0.2, 0.7, 0.3), _rock_material, field)
		"reactor":
			_add_sphere_to(field, Vector3(0.0, 0.0, 0.0), 1.05, _warning_material, "LiveReactor")
			for side in [-1.0, 1.0]:
				var cage_arm := _add_box_to(field, Vector3(side * 1.05, 0.0, 0.0), Vector3(0.18, 3.0, 0.3), _edge_material, "CageArm")
				cage_arm.rotation.z = side * 0.35
			_add_box_to(field, Vector3(0.0, 1.35, 0.0), Vector3(2.5, 0.16, 0.3), _dark_material, "CageCrossbar")
			_add_box_to(field, Vector3(0.0, -1.35, 0.0), Vector3(2.5, 0.16, 0.3), _dark_material, "CageBase")
		"shuttle":
			_add_box_to(field, Vector3(0.0, 0.0, 0.0), Vector3(1.7, 1.2, 6.2), _dark_material, "ShuttleKeel")
			_add_box_to(field, Vector3(0.0, 0.45, -2.1), Vector3(1.45, 0.75, 1.8), _edge_material, "CockpitSection")
			var port_plane := _add_box_to(field, Vector3(-1.65, -0.4, 0.6), Vector3(1.6, 0.18, 2.2), _armor_material, "TornPortPlane")
			port_plane.rotation.z = -0.35
			_add_box_to(field, Vector3(1.4, 0.8, 2.3), Vector3(1.25, 0.16, 1.4), _warning_material, "ShearedTail")
			_add_cylinder_to(field, Vector3(0.0, 0.0, 3.4), Vector3(PI * 0.5, 0.0, 0.0), 0.42, 0.9, _amber_material, "HotEngine")


func _create_hazard_fragments(field: Node3D, hazard_index: int, event: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 461 + hazard_index * 97
	for index in range(4):
		var base_position := Vector3(
			rng.randf_range(-6.0, 6.0),
			rng.randf_range(-4.0, 4.0),
			rng.randf_range(-18.0, 18.0)
		)
		var shard := _add_kit_piece(
			"rocks",
			base_position,
			Vector3(rng.randf_range(0.28, 0.62), rng.randf_range(0.26, 0.58), rng.randf_range(0.3, 0.72)),
			Vector3(rng.randf_range(-PI, PI), rng.randf_range(-PI, PI), rng.randf_range(-PI, PI)),
			_rock_material,
			field
		)
		shard.name = "FastWreckage%02d" % index
		shard.visible = false
		_hazard_debris_profiles.append({
			"node": shard,
			"base": base_position,
			"base_rotation": shard.rotation,
			"phase": rng.randf(),
			"speed": rng.randf_range(0.12, 0.24),
			"spin": Vector3(rng.randf_range(-1.5, 1.5), rng.randf_range(-2.2, 2.2), rng.randf_range(-1.5, 1.5)),
			"start": float(event["start"]),
			"end": float(event["end"])
		})


func _update_hazard_visuals() -> void:
	for profile in _hazard_debris_profiles:
		var shard: Node3D = profile["node"]
		var start := float(profile["start"])
		var end := float(profile["end"])
		shard.visible = elapsed >= start - 5.0 and elapsed < end + 3.0
		if not shard.visible:
			continue
		var progress := fposmod((elapsed - start) * float(profile["speed"]) + float(profile["phase"]), 1.0)
		var base: Vector3 = profile["base"]
		shard.position = base + Vector3(
			sin(progress * TAU) * 4.5,
			cos(progress * TAU * 1.3) * 2.5,
			lerpf(72.0, -72.0, progress)
		)
		shard.rotation = profile["base_rotation"] + profile["spin"] * (elapsed - start)


func _on_hazard_body_entered(body: Node3D, hazard_index: int) -> void:
	if body != operator or hazard_index < 0 or hazard_index >= hazard_outcomes.size():
		return
	var event := HAZARD_EVENTS[hazard_index]
	if elapsed < float(event["start"]) or elapsed > float(event["end"]):
		return
	if _collision_cooldown > 0.0 or hazard_outcomes[hazard_index] != "PENDING":
		return
	integrity = maxf(integrity - HAZARD_DAMAGE, 0.0)
	hazard_outcomes[hazard_index] = "IMPACT"
	_collision_cooldown = COLLISION_DEBOUNCE
	if _has_audio_output:
		impact_audio.play()


func _update_hazard_results() -> void:
	for index in range(HAZARD_EVENTS.size()):
		var event := HAZARD_EVENTS[index]
		if elapsed >= float(event["end"]) + 1.0 and hazard_outcomes[index] == "PENDING":
			hazard_outcomes[index] = "EVADED"


func _hazard_index_for_time(time_value: float) -> int:
	for index in range(HAZARD_EVENTS.size()):
		var event := HAZARD_EVENTS[index]
		if time_value >= float(event["start"]) and time_value < float(event["end"]):
			return index
	return -1


func _combat_target_index_for_time(time_value: float) -> int:
	for index in range(COMBAT_TARGET_EVENTS.size()):
		var event := COMBAT_TARGET_EVENTS[index]
		if time_value >= float(event["start"]) and time_value < float(event["end"]):
			return index
	return -1


func _freefall_instability(time_value: float) -> float:
	if time_value < EJECTION_START or time_value >= BATTLE_END:
		return 0.0
	if time_value < HANDOFF_TIME:
		return lerpf(0.18, 0.9, _ease01((time_value - EJECTION_START) / (HANDOFF_TIME - EJECTION_START)))
	var settle_in := _ease01((time_value - HANDOFF_TIME) / 12.0)
	var atmosphere := _ease01((time_value - ATMOSPHERE_ENTRY_START) / ATMOSPHERE_RAMP_DURATION)
	return lerpf(lerpf(0.58, 0.82, settle_in), 0.42, atmosphere)


func _flight_friction(time_value: float) -> float:
	var atmospheric_drag := _ease01((time_value - ATMOSPHERE_ENTRY_START) / ATMOSPHERE_RAMP_DURATION)
	return lerpf(0.7, 2.8, atmospheric_drag)


func _create_corridors() -> void:
	var corridor_z := _operator_z_for_time((CORRIDOR_START + TOUCHDOWN_TIME) * 0.5)
	_create_gate("CleanCorridor", Vector3(-4.0, -0.2, corridor_z), 3.6, _cyan_material)
	_create_gate("HardCorridor", Vector3(4.0, -0.2, corridor_z), 3.6, _amber_material)


func _create_navigation_hud() -> void:
	var navigator_script := load("res://descent_navigator.gd") as Script
	assert(navigator_script != null, "Descent navigation HUD script is required.")
	_navigation_hud = navigator_script.new() as Control
	assert(_navigation_hud != null, "Descent navigation HUD must extend Control.")
	_navigation_hud.name = "DescentNavigator"
	$HUD.add_child(_navigation_hud)


func _update_navigation_hud() -> void:
	if _navigation_hud == null or operator == null:
		return
	if elapsed >= CORRIDOR_START:
		var landing_target := get_node_or_null("LandingSite/AssaultLandingDeck") as Node3D
		var lane_name := "BlueApproach" if corridor_choice <= 0 else "AmberApproach"
		var lane_target := get_node_or_null("LandingSite/" + lane_name) as Node3D
		assert(landing_target != null and lane_target != null, "Landing navigation targets are required.")
		_navigation_hud.call(
			"show_landing",
			camera,
			landing_target.global_position,
			lane_target.global_position,
			Vector2(lateral_position, vertical_position),
			corridor_choice,
			landing_outcome,
			_landing_distance_km(),
			maxf(TOUCHDOWN_TIME - elapsed, 0.0)
		)
		return

	var target_index := _combat_target_index_for_time(elapsed)
	if target_index >= 0:
		var target_event := COMBAT_TARGET_EVENTS[target_index]
		_navigation_hud.call(
			"show_combat",
			camera,
			_player_target.global_position,
			String(target_event["name"]),
			maxf(operator.position.z - _player_target.global_position.z, 0.0),
			maxf(float(target_event["end"]) - elapsed, 0.0),
			_player_weapon_cooldown_remaining <= 0.0,
			_combat_target_results[target_index] == "HIT"
		)
		return

	for event in HAZARD_EVENTS:
		var start := float(event["start"])
		var end := float(event["end"])
		if elapsed < start - 8.0 or elapsed >= end + 3.0:
			continue
		var threat_node := get_node_or_null(NodePath(String(event["node"]))) as Node3D
		assert(threat_node != null, "Every authored threat needs a world-tracked HUD target.")
		var range_km := maxf(operator.position.z - threat_node.global_position.z, 0.0)
		var horizontal_offset := float(event["x"]) - lateral_position
		var vertical_offset := float(event["y"]) - vertical_position
		var safe_horizontal_offset := float(event["safe_x"]) - lateral_position
		var safe_vertical_offset := float(event["safe_y"]) - vertical_position
		var safe_world_position := Vector3(float(event["safe_x"]), float(event["safe_y"]), threat_node.global_position.z)
		var safe_horizontal := "RIGHT" if safe_horizontal_offset > 0.0 else "LEFT"
		var safe_vertical := "UP" if safe_vertical_offset > 0.0 else "DOWN"
		var threat_name := String(event["style"]).replace("_", " ").to_upper()
		_navigation_hud.call(
			"show_threat",
			camera,
			threat_node.global_position,
			safe_world_position,
			threat_name,
			range_km,
			maxf(start - elapsed, 0.0),
			Vector2(horizontal_offset, vertical_offset),
			Vector2(safe_horizontal_offset, safe_vertical_offset),
			"%s / %s" % [safe_vertical, safe_horizontal],
			elapsed >= start and elapsed < end
		)
		return
	if elapsed >= HANDOFF_TIME:
		_navigation_hud.call("show_flight", camera)
	else:
		_navigation_hud.call("hide_navigation")


func _update_landing_site() -> void:
	if _landing_site != null:
		_landing_site.visible = elapsed >= LANDING_REVEAL_TIME


func _landing_distance_km() -> float:
	var touchdown_center_z := _landing_surface_z + OPERATOR_COLLIDER_LENGTH * 0.5
	return maxf(operator.position.z - touchdown_center_z, 0.0) if operator != null else 0.0


func _create_gate(gate_name: String, position: Vector3, width: float, material: StandardMaterial3D) -> void:
	var gate := Node3D.new()
	gate.name = gate_name
	gate.position = position
	add_child(gate)
	for side in [-1.0, 1.0]:
		_add_box_to(gate, Vector3(side * width * 0.5, 0.0, 0.0), Vector3(0.24, 3.7, 0.38), _dark_material, "ArmoredPost")
		_add_box_to(gate, Vector3(side * width * 0.5, 0.0, -0.23), Vector3(0.11, 3.2, 0.09), material, "LaneLight")
	_add_box_to(gate, Vector3(0.0, 1.82, 0.0), Vector3(width + 0.24, 0.22, 0.38), _dark_material, "OverheadBeam")
	_add_box_to(gate, Vector3(0.0, 1.82, -0.23), Vector3(width * 0.75, 0.08, 0.08), material, "SignalLine")


func _create_drop_pods() -> void:
	var pod_mesh := CapsuleMesh.new()
	pod_mesh.radius = 0.22
	pod_mesh.height = 2.4
	pod_mesh.radial_segments = 12
	pod_mesh.rings = 6
	pod_mesh.material = _edge_material

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = pod_mesh
	multimesh.instance_count = DROP_POD_COUNT
	multimesh.custom_aabb = AABB(Vector3(-120.0, -60.0, -1200.0), Vector3(240.0, 120.0, 1600.0))

	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 890
	for index in range(multimesh.instance_count):
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		_rain_profiles.append({
			"side": side,
			"x": rng.randf_range(28.0, 88.0),
			"y": rng.randf_range(-38.0, 38.0),
			"phase": rng.randf(),
			"speed": rng.randf_range(0.06, 0.14),
			"scale": rng.randf_range(0.8, 1.3)
		})
		multimesh.set_instance_transform(index, Transform3D.IDENTITY)

	_rain_multimesh_instance = MultiMeshInstance3D.new()
	_rain_multimesh_instance.name = "OrbitalDropPods"
	_rain_multimesh_instance.multimesh = multimesh
	_rain_multimesh_instance.visible = false
	add_child(_rain_multimesh_instance)


func _update_drop_pods() -> void:
	if _rain_multimesh_instance == null:
		return
	_rain_multimesh_instance.visible = elapsed >= EJECTION_START and elapsed < HANDOFF_TIME
	if not _rain_multimesh_instance.visible:
		return

	_rain_multimesh_instance.global_position = operator.global_position
	var multimesh := _rain_multimesh_instance.multimesh
	for index in range(_rain_profiles.size()):
		var profile := _rain_profiles[index]
		var phase := float(profile["phase"])
		var progress := fposmod((elapsed - EJECTION_START) * float(profile["speed"]) + phase, 1.0)
		var position := Vector3(
			float(profile["side"]) * (float(profile["x"]) + sin(progress * PI) * 12.0),
			float(profile["y"]) + sin(progress * TAU) * 2.0,
			lerpf(-1100.0, 320.0, progress)
		)
		var rotation := Vector3(
			-PI * 0.5 + sin(progress * TAU + phase) * 0.035,
			0.0,
			sin(progress * TAU + phase) * 0.05
		)
		var scale_value := float(profile["scale"])
		var basis := Basis.from_euler(rotation).scaled(Vector3.ONE * scale_value)
		multimesh.set_instance_transform(index, Transform3D(basis, position))


func _update_camera(delta: float) -> void:
	if operator == null:
		return
	var operator_transform := operator.get_global_transform_interpolated()
	var head_transform := _head_camera_anchor.get_global_transform_interpolated() if _head_camera_anchor != null else operator_transform
	var focus_position := operator_transform.origin
	var head_position := head_transform.origin
	var head_basis := head_transform.basis.orthonormalized()
	var desired_position: Vector3
	var look_target: Vector3
	var target_basis: Basis
	var shake_offset := Vector3.ZERO
	var shake_roll := 0.0
	var target_fov := 56.0
	var head_view_blend := _head_camera_blend(elapsed)
	if _landing_touchdown:
		head_view_blend *= 1.0 - _ease01((elapsed - TOUCHDOWN_TIME) / 1.2)
	if _operator_visual != null:
		_operator_visual.visible = head_view_blend < 0.96
	var flight_offset := Vector3(2.6 + lateral_position * 0.18, 1.6 + vertical_position * 0.18, 7.8)
	if elapsed < TUBE_HOLD_END:
		desired_position = focus_position + Vector3(0.0, 0.8, 5.4)
		look_target = focus_position + Vector3(0.0, 0.0, -6.0)
		target_basis = Basis.looking_at(look_target - desired_position, Vector3.UP)
		target_fov = 38.0
	elif elapsed < HANDOFF_TIME:
		var ejection_blend := _ease01((elapsed - TUBE_HOLD_END) / (EJECTION_START - TUBE_HOLD_END))
		var handoff_blend := _control_blend()
		var tube_offset := Vector3(0.0, 0.8, 5.4)
		var ejection_offset := Vector3(0.0, 1.3, 8.0)
		var opening_offset := tube_offset.lerp(ejection_offset, ejection_blend)
		desired_position = focus_position + opening_offset.lerp(flight_offset, handoff_blend)
		look_target = focus_position + Vector3(0.0, -0.5, -11.0).lerp(Vector3(0.0, -4.0, -14.0), handoff_blend)
		var cinematic_basis := Basis.looking_at(look_target - desired_position, Vector3.UP)
		desired_position = desired_position.lerp(head_position, head_view_blend)
		target_basis = cinematic_basis.slerp(head_basis, head_view_blend)
		var ejection_intensity := clampf((elapsed - EJECTION_START) / 7.0, 0.0, 1.0)
		var chaos := ejection_intensity * (1.0 - handoff_blend)
		var motion_scale := camera_shake_strength * (0.25 if reduced_camera_motion else 1.0)
		shake_offset = Vector3(
			_camera_noise.get_noise_1d(elapsed * 4.8) * 1.35 + _camera_noise.get_noise_1d(elapsed * 60.0 + 29.0) * 0.3,
			_camera_noise.get_noise_1d(elapsed * 6.4 + 17.0) * 0.68 + _camera_noise.get_noise_1d(elapsed * 52.0 + 43.0) * 0.18,
			_camera_noise.get_noise_1d(elapsed * 3.2 + 61.0) * 0.2
		) * chaos * motion_scale
		shake_roll = (_camera_noise.get_noise_1d(elapsed * 4.2 + 53.0) * 0.18 + _camera_noise.get_noise_1d(elapsed * 14.0 + 71.0) * 0.035) * chaos * motion_scale
		look_target += Vector3(
			_camera_noise.get_noise_1d(elapsed * 1.7 + 83.0) * 0.72,
			_camera_noise.get_noise_1d(elapsed * 2.3 + 107.0) * 0.52,
			0.0
		) * chaos * motion_scale
		target_fov = lerpf(lerpf(38.0, 64.0, ejection_intensity), 68.0, head_view_blend)
	else:
		var third_person_position := focus_position + flight_offset
		var third_person_target := focus_position + Vector3(0.0, -4.0 + vertical_position * 0.2, -14.0)
		desired_position = third_person_position.lerp(head_position, head_view_blend)
		look_target = third_person_target.lerp(head_position + head_basis * Vector3(0.0, 0.0, -24.0), head_view_blend)
		var third_person_basis := Basis.looking_at(look_target - desired_position, Vector3.UP)
		target_basis = third_person_basis.slerp(head_basis, head_view_blend)
		var instability := _freefall_instability(elapsed)
		var motion_scale := camera_shake_strength * (0.25 if reduced_camera_motion else 1.0)
		shake_offset = Vector3(
			_camera_noise.get_noise_1d(elapsed * 1.15 + 191.0) * 0.82 + _camera_noise.get_noise_1d(elapsed * 50.0 + 211.0) * 0.32,
			_camera_noise.get_noise_1d(elapsed * 1.55 + 223.0) * 0.52 + _camera_noise.get_noise_1d(elapsed * 64.0 + 233.0) * 0.22,
			_camera_noise.get_noise_1d(elapsed * 0.9 + 251.0) * 0.3 + _camera_noise.get_noise_1d(elapsed * 38.0 + 271.0) * 0.14
		) * instability * motion_scale
		shake_roll = (_camera_noise.get_noise_1d(elapsed * 1.3 + 277.0) * 0.13 + _camera_noise.get_noise_1d(elapsed * 8.5 + 293.0) * 0.04) * instability * motion_scale
		look_target += Vector3(
			_camera_noise.get_noise_1d(elapsed * 0.86 + 307.0) * 0.5,
			_camera_noise.get_noise_1d(elapsed * 1.12 + 337.0) * 0.28,
			0.0
		) * instability * motion_scale
		target_fov = lerpf(56.0, 68.0, head_view_blend)
	shake_offset.z += _thruster_impulse * 0.48 * camera_shake_strength * (0.25 if reduced_camera_motion else 1.0)
	var landing_motion_scale := camera_shake_strength * (0.25 if reduced_camera_motion else 1.0)
	shake_offset.y += sin(elapsed * 19.0) * _landing_impulse * 0.22 * landing_motion_scale
	shake_offset.z += _landing_impulse * 0.32 * landing_motion_scale
	shake_roll += sin(elapsed * 17.0) * _landing_impulse * 0.035 * landing_motion_scale
	shake_offset += _camera_ambient_offset(elapsed)
	shake_roll += _camera_ambient_roll(elapsed)
	shake_offset *= lerpf(1.0, 0.22, head_view_blend)
	target_basis *= Basis(Vector3.FORWARD, shake_roll)
	if reduced_camera_motion:
		target_fov = minf(target_fov, 55.0)
	var ease := 1.0 - exp(-lerpf(3.8, 20.0, head_view_blend) * delta)
	if not _camera_follow_initialized:
		_camera_follow_position = camera.global_position
		_camera_follow_basis = camera.global_basis
		_camera_follow_initialized = true
	var smoothed_position := _camera_follow_position.lerp(desired_position, ease)
	var smoothed_basis := _camera_follow_basis.slerp(target_basis, ease).orthonormalized()
	if smoothed_position.z >= -17.5 and smoothed_position.z <= 5.5:
		smoothed_position.x = clampf(smoothed_position.x, -3.6, 3.6)
		smoothed_position.y = clampf(smoothed_position.y, -1.7, 1.7)
	var final_position := smoothed_position + shake_offset
	if final_position.z >= -17.5 and final_position.z <= 5.5:
		final_position.x = clampf(final_position.x, -3.6, 3.6)
		final_position.y = clampf(final_position.y, -1.7, 1.7)
	_camera_follow_position = smoothed_position
	_camera_follow_basis = smoothed_basis
	camera.global_transform = Transform3D(smoothed_basis, final_position)
	camera.fov = move_toward(camera.fov, target_fov, 24.0 * delta)


func _head_camera_blend(time_value: float) -> float:
	return _ease01((time_value - (HANDOFF_TIME - 4.0)) / 4.0)


func _camera_shake_intensity(time_value: float) -> float:
	if time_value < TUBE_HOLD_END:
		return 0.02
	if time_value < EJECTION_START:
		return 0.12
	if time_value < HANDOFF_TIME:
		return 0.95
	if time_value >= IMPACT_START:
		return 0.78
	if time_value >= ATMOSPHERE_ENTRY_START:
		return 0.68
	if _hazard_index_for_time(time_value) >= 0:
		return 0.86
	return 0.52


func _camera_ambient_offset(time_value: float) -> Vector3:
	var motion_scale := camera_shake_strength * (0.25 if reduced_camera_motion else 1.0)
	var amplitude := _camera_shake_intensity(time_value) * motion_scale
	var vibration := Vector3(
		sin(time_value * 4.5 + 0.3) * 0.22 + sin(time_value * 17.0 + 1.1) * 0.18 + sin(time_value * 31.0 + 2.4) * 0.12,
		sin(time_value * 5.4 + 1.8) * 0.16 + sin(time_value * 19.0 + 2.4) * 0.12 + sin(time_value * 34.0 + 0.6) * 0.08,
		sin(time_value * 3.8 + 2.5) * 0.12 + sin(time_value * 15.0 + 0.7) * 0.09 + sin(time_value * 27.0 + 1.9) * 0.06
	)
	var turbulence := Vector3(
		_camera_noise.get_noise_1d(time_value * 1.15 + 401.0) * 0.9 + _camera_noise.get_noise_1d(time_value * 50.0 + 419.0) * 0.28,
		_camera_noise.get_noise_1d(time_value * 1.48 + 433.0) * 0.5 + _camera_noise.get_noise_1d(time_value * 62.0 + 449.0) * 0.2,
		_camera_noise.get_noise_1d(time_value * 0.82 + 467.0) * 0.3 + _camera_noise.get_noise_1d(time_value * 38.0 + 479.0) * 0.12
	)
	return (vibration + turbulence) * amplitude


func _camera_ambient_roll(time_value: float) -> float:
	var motion_scale := camera_shake_strength * (0.25 if reduced_camera_motion else 1.0)
	return (_camera_noise.get_noise_1d(time_value * 0.94 + 503.0) * 0.14 + _camera_noise.get_noise_1d(time_value * 54.0 + 521.0) * 0.045) * _camera_shake_intensity(time_value) * motion_scale


func _update_cinematic_effects() -> void:
	if _cinematic_material == null:
		return
	var ejection_ramp := _ease01((elapsed - EJECTION_START) / 2.0)
	var handoff_fade := 1.0 - _ease01((elapsed - CONTROL_BLEND_START) / (HANDOFF_TIME - CONTROL_BLEND_START + 4.0))
	var event_intensity := ejection_ramp * handoff_fade
	var hazard_intensity := 0.0
	for event in HAZARD_EVENTS:
		var start := float(event["start"])
		var end := float(event["end"])
		if elapsed >= start and elapsed < end:
			var progress := (elapsed - start) / (end - start)
			hazard_intensity = maxf(hazard_intensity, sin(progress * PI))
	event_intensity = maxf(event_intensity, hazard_intensity * 0.65)
	var speed_fraction := clampf(_forward_speed_kms() / DESCENT_SPEED, 0.0, 1.0)
	var intensity := maxf(event_intensity, speed_fraction * 0.4)
	var motion_scale := (0.22 if reduced_camera_motion else 1.0) * camera_shake_strength
	var blur_strength := (0.0015 + speed_fraction * 0.004 + intensity * 0.012) * motion_scale
	var aberration_pixels := (0.4 + speed_fraction * 0.7 + intensity * 2.0) * motion_scale
	_cinematic_material.set_shader_parameter("motion_blur_strength", blur_strength)
	_cinematic_material.set_shader_parameter("aberration_pixels", aberration_pixels)
	_cinematic_material.set_shader_parameter("film_grain_strength", 0.014 + intensity * 0.01)
	_cinematic_material.set_shader_parameter("vignette_strength", 0.2 + intensity * 0.08)
	_cinematic_material.set_shader_parameter("letterbox_fraction", 0.026)
	_cinematic_material.set_shader_parameter("grade_strength", 0.12)
	_cinematic_overlay.visible = true


func _update_hud() -> void:
	var seconds := int(elapsed)
	var minutes := seconds / 60
	seconds %= 60
	var motion_status := "REDUCED (M)" if reduced_camera_motion else "FULL (M REDUCES)"
	status_label.text = "INTEGRITY  %03d | VEL %04.1f KM/S\nCORRECTION  %03d | MOTION %s\nMISSION  %02d:%02d  |  SEED %08d" % [
		roundi(integrity),
		_forward_speed_kms(),
		roundi(thrust),
		motion_status,
		minutes,
		seconds,
		seed
	]
	mission_progress.max_value = MISSION_LENGTH
	mission_progress.value = elapsed

	if paused:
		prompt_label.text = "PAUSED\nENTER OR ESC TO RESUME"
	elif not landing_outcome.is_empty():
		prompt_label.text = "OUTCOME: " + landing_outcome + "\nR TO REPLAY FROM THE CONTROL HANDOFF"
	elif elapsed < TUBE_HOLD_END:
		prompt_label.text = "SEALED. HOLD POSITION. M REDUCES CAMERA MOTION."
	elif elapsed < EJECTION_START:
		prompt_label.text = "EJECTION IN 3... 2... 1... BRACE."
	elif elapsed < CONTROL_BLEND_START:
		prompt_label.text = "ORBITAL DESCENT. HEADFIRST. HOLD THROUGH THE ACCELERATION."
	elif elapsed < HANDOFF_TIME:
		prompt_label.text = "CONTROL SYNCHRONIZING. A / D + W / S WILL RAMP IN."
	elif _hazard_index_for_time(elapsed) >= 0:
		var event := HAZARD_EVENTS[_hazard_index_for_time(elapsed)]
		var safe_horizontal := "RIGHT" if float(event["safe_x"]) > lateral_position else "LEFT"
		var safe_vertical := "UP" if float(event["safe_y"]) > vertical_position else "DOWN"
		prompt_label.text = "CONTACT ZONE. HUD CLEAR ROUTE: %s / %s\nA / D + W / S STEER; SHIFT CORRECTS; SPACE STABILIZES." % [safe_vertical, safe_horizontal]
	elif elapsed >= CORRIDOR_START and elapsed < IMPACT_START:
		prompt_label.text = "CHOOSE LANE: A = BLUE / CLEAN, D = AMBER / HARD\nW / S TRIMS ALTITUDE; NO INPUT HOLDS BLUE."
	elif elapsed >= IMPACT_START:
		prompt_label.text = "FINAL APPROACH. YOUR CORRIDOR CHOICE SETS THE LANDING."
	elif _combat_target_index_for_time(elapsed) >= 0:
		prompt_label.text = "HOSTILE CROSSING. CENTER THE RETICLE AND PRESS F TO FIRE."
	elif elapsed >= ATMOSPHERE_ENTRY_START:
		prompt_label.text = "ATMOSPHERIC ENTRY. A / D + W / S STEER; SPACE STABILIZES."
	else:
		prompt_label.text = "AI FLIGHT ASSIST COUNTERS DRIFT. A / D + W / S STEER; SHIFT CORRECTS; SPACE STABILIZES."

	var last_resolved_hazard := -1
	for index in range(HAZARD_EVENTS.size()):
		if hazard_outcomes[index] != "PENDING":
			last_resolved_hazard = index
	if last_resolved_hazard >= 0:
		status_label.text += "\nLAST FIELD %02d  %s" % [last_resolved_hazard + 1, hazard_outcomes[last_resolved_hazard]]


func _enter_phase(beat: Dictionary) -> void:
	phase_name = String(beat["name"])
	phase_label.text = phase_name
	var event_name := String(beat.get("event", ""))
	match event_name:
		"squad_link_lost":
			_set_squad_signal_lost(true)
		"beacon_restored":
			_set_squad_signal_lost(false)
			_planet_fire_blind_at = elapsed
		"impact":
			_land_at_pad()
			_record_landing_outcome()
	var caption := String(beat["caption"])
	if _has_audio_output and phase_name == "EJECTION":
		release_audio.play()
	elif _has_audio_output and phase_name == "IMPACT":
		impact_audio.play()
	elif phase_name == "LANDING CORRIDOR":
		corridor_choice = -1
	if phase_name == "IMPACT":
		caption = _landing_impact_caption()
	elif phase_name == "AFTERMATH":
		_land_at_pad()
		_record_landing_outcome()
		caption = _landing_aftermath_caption()
	caption_label.text = caption
	_announce_radio(caption)


func _land_at_pad() -> void:
	if _landing_touchdown or operator == null:
		return
	operator.position.z = _operator_z_for_time(TOUCHDOWN_TIME)
	operator.velocity = Vector3.ZERO
	lateral_position = operator.position.x
	vertical_position = operator.position.y
	_landing_touchdown = true
	_landing_impulse = 1.0
	if _landing_site != null:
		_landing_site.visible = true


func _announce_radio(caption: String) -> void:
	var separator := caption.find("//")
	var spoken_line := caption.substr(separator + 2).strip_edges() if separator >= 0 else caption
	if spoken_line.is_empty():
		return
	var speaker := "CONTROL"
	var speaker_separator := spoken_line.find(":")
	if speaker_separator >= 0:
		speaker = spoken_line.substr(0, speaker_separator).strip_edges().to_upper()
		spoken_line = spoken_line.substr(speaker_separator + 1).strip_edges()
	_radio_duck_until = maxf(_radio_duck_until, elapsed + 5.0)
	if not _radio_voice_id.is_empty():
		var voice_id := String(_radio_voice_ids.get(speaker, _radio_voice_id))
		var voice_tuning := _radio_voice_tuning(speaker)
		var now_usec := Time.get_ticks_usec()
		var word_count := spoken_line.split(" ", false).size()
		_radio_transmission_end_usec = now_usec + int(maxf(1.0, float(word_count) / 2.5) * 1_000_000.0)
		_radio_next_artifact_usec = now_usec + 240_000
		_play_radio_artifact()
		var speech_timer := get_tree().create_timer(0.055)
		speech_timer.timeout.connect(_speak_radio_line.bind(spoken_line, voice_id, voice_tuning))


func _speak_radio_line(spoken_line: String, voice_id: String, voice_tuning: Vector2) -> void:
	if not is_inside_tree() or not _has_audio_output:
		return
	DisplayServer.tts_speak(spoken_line, voice_id, RADIO_TTS_VOLUME, voice_tuning.x, voice_tuning.y, 0, false)


func _radio_voice_tuning(speaker: String) -> Vector2:
	match speaker:
		"VALE":
			return Vector2(0.90, 0.94)
		"ROOK":
			return Vector2(0.98, 1.02)
		"MOTH":
			return Vector2(1.10, 1.05)
		"CONTROL":
			return Vector2(0.88, 0.91)
		"ASH", "PAX", "SABLE":
			return Vector2(1.04, 1.07)
		"GUNNER":
			return Vector2(0.94, 0.96)
		_:
			return Vector2(0.98, 0.98)


func _create_radio_audio() -> void:
	var radio_bus_index := AudioServer.get_bus_index("RadioFX")
	if radio_bus_index < 0:
		radio_bus_index = AudioServer.bus_count
		AudioServer.add_bus(radio_bus_index)
		AudioServer.set_bus_name(radio_bus_index, "RadioFX")
		AudioServer.set_bus_send(radio_bus_index, "Master")
		# Host-system TTS cannot route through this bus; only generated radio artifacts are processed here.
		var radio_filter := AudioEffectLowPassFilter.new()
		radio_filter.cutoff_hz = 3200.0
		AudioServer.add_bus_effect(radio_bus_index, radio_filter)
		var radio_saturation := AudioEffectDistortion.new()
		radio_saturation.mode = AudioEffectDistortion.MODE_LOFI
		radio_saturation.drive = 0.2
		radio_saturation.pre_gain = 2.0
		radio_saturation.post_gain = -5.0
		AudioServer.add_bus_effect(radio_bus_index, radio_saturation)

	var radio_stream := AudioStreamGenerator.new()
	radio_stream.mix_rate = AudioServer.get_mix_rate()
	radio_stream.buffer_length = 0.18
	_radio_artifact_player = AudioStreamPlayer.new()
	_radio_artifact_player.name = "RadioArtifacts"
	_radio_artifact_player.bus = "RadioFX"
	_radio_artifact_player.volume_db = -8.0
	_radio_artifact_player.stream = radio_stream
	add_child(_radio_artifact_player)


func _create_atmosphere_audio() -> void:
	var atmosphere_bus_index := AudioServer.get_bus_index("AtmosphereFX")
	if atmosphere_bus_index < 0:
		atmosphere_bus_index = AudioServer.bus_count
		AudioServer.add_bus(atmosphere_bus_index)
		AudioServer.set_bus_name(atmosphere_bus_index, "AtmosphereFX")
		AudioServer.set_bus_send(atmosphere_bus_index, "Master")
	for effect_index in range(AudioServer.get_bus_effect_count(atmosphere_bus_index)):
		var existing_effect := AudioServer.get_bus_effect(atmosphere_bus_index, effect_index)
		if existing_effect is AudioEffectLowPassFilter:
			_atmosphere_filter = existing_effect
			break
	if _atmosphere_filter == null:
		_atmosphere_filter = AudioEffectLowPassFilter.new()
		_atmosphere_filter.cutoff_hz = 1100.0
		AudioServer.add_bus_effect(atmosphere_bus_index, _atmosphere_filter)

	var atmosphere_stream := AudioStreamGenerator.new()
	atmosphere_stream.mix_rate = AudioServer.get_mix_rate()
	atmosphere_stream.buffer_length = 0.18
	_atmosphere_audio_player = AudioStreamPlayer.new()
	_atmosphere_audio_player.name = "Atmosphere"
	_atmosphere_audio_player.bus = "AtmosphereFX"
	_atmosphere_audio_player.volume_db = -6.0
	_atmosphere_audio_player.stream = atmosphere_stream
	audio_root.add_child(_atmosphere_audio_player)


func _update_atmosphere_audio(delta: float) -> void:
	if not _has_audio_output or _atmosphere_audio_player == null:
		return
	if not _atmosphere_audio_player.playing:
		_atmosphere_audio_player.play()
	var playback := _atmosphere_audio_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var refill_limit := mini(int(AudioServer.get_mix_rate() * 0.045), maxi(int(AudioServer.get_mix_rate() * delta * 1.25), int(AudioServer.get_mix_rate() * 0.02)))
	var frame_count := mini(playback.get_frames_available(), refill_limit)
	if frame_count <= 0:
		return
	var entry := _ease01((elapsed - ATMOSPHERE_ENTRY_START) / ATMOSPHERE_RAMP_DURATION)
	if _atmosphere_filter != null:
		_atmosphere_filter.cutoff_hz = lerpf(1100.0, 4800.0, entry)
	var intensity := _atmosphere_intensity(elapsed)
	var sample_rate := AudioServer.get_mix_rate()
	var samples := PackedVector2Array()
	samples.resize(frame_count)
	for index in range(frame_count):
		_atmosphere_noise_state = lerpf(_atmosphere_noise_state, _atmosphere_rng.randf_range(-1.0, 1.0), 0.025)
		var hiss := _atmosphere_rng.randf_range(-1.0, 1.0) * 0.2
		var hull_rumble := sin(_atmosphere_phase) * 0.14
		var sample_value := (_atmosphere_noise_state * 0.66 + hiss + hull_rumble) * intensity * 0.12
		samples[index] = Vector2(sample_value, sample_value)
		_atmosphere_phase = fposmod(_atmosphere_phase + TAU * lerpf(54.0, 96.0, entry) / sample_rate, TAU)
	playback.push_buffer(samples)


func _atmosphere_intensity(time_value: float) -> float:
	var pressure_hum := _ease01(time_value / 16.0) * 0.12
	var atmospheric_drag := _ease01((time_value - ATMOSPHERE_ENTRY_START) / ATMOSPHERE_RAMP_DURATION) * 0.78
	return maxf(pressure_hum, atmospheric_drag)


func _play_radio_artifact() -> void:
	if not _has_audio_output or _radio_artifact_player == null:
		return
	if not _radio_artifact_player.playing:
		_radio_artifact_player.play()
	var playback := _radio_artifact_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var frame_count := mini(playback.get_frames_available(), int(AudioServer.get_mix_rate() * 0.055))
	if frame_count <= 0:
		return
	var samples := PackedVector2Array()
	samples.resize(frame_count)
	var sample_rate := AudioServer.get_mix_rate()
	for index in range(frame_count):
		var envelope := minf(1.0, minf(float(index + 1) / 24.0, float(frame_count - index) / 32.0))
		var carrier := sin(TAU * 1750.0 * float(index) / sample_rate) * 0.035
		var hiss := _radio_artifact_rng.randf_range(-0.2, 0.2)
		var click := _radio_artifact_rng.randf_range(-0.18, 0.18) if _radio_artifact_rng.randf() < 0.018 else 0.0
		var sample_value := clampf((carrier + hiss + click) * envelope, -1.0, 1.0)
		samples[index] = Vector2(sample_value, sample_value)
	playback.push_buffer(samples)


func _update_radio_artifacts() -> void:
	if not _has_audio_output or _radio_transmission_end_usec <= 0:
		return
	var now_usec := Time.get_ticks_usec()
	if now_usec >= _radio_transmission_end_usec:
		_radio_transmission_end_usec = 0
		return
	if now_usec >= _radio_next_artifact_usec:
		_play_radio_artifact()
		_radio_next_artifact_usec = now_usec + 720_000


func _update_radio_chatter() -> void:
	while _next_radio_chatter_index < RADIO_CHATTER.size():
		var exchange := RADIO_CHATTER[_next_radio_chatter_index]
		if elapsed < float(exchange["time"]):
			return
		_next_radio_chatter_index += 1
		if elapsed - float(exchange["time"]) > RADIO_CHATTER_LATENESS:
			continue
		caption_label.text = "COMMS // %s: %s" % [String(exchange["speaker"]), String(exchange["line"])]
		_announce_radio(caption_label.text)
		return


func _skip_radio_chatter_before(time_value: float) -> void:
	while _next_radio_chatter_index < RADIO_CHATTER.size():
		if float(RADIO_CHATTER[_next_radio_chatter_index]["time"]) > time_value:
			return
		_next_radio_chatter_index += 1


func _set_squad_signal_lost(signal_lost: bool) -> void:
	_squad_signal_lost = signal_lost
	if _squad_signal_material != null:
		_squad_signal_material.emission_energy_multiplier = 0.04 if signal_lost else 1.5


func _planet_fire_intensity(time_value: float) -> float:
	if _planet_fire_blind_at < 0.0:
		return 1.0
	return 1.0 - _ease01((time_value - _planet_fire_blind_at) / 12.0)


func _landing_impact_caption() -> String:
	match landing_outcome:
		"CLEAN":
			return "COMMS // CONTROL: Clean touchdown. Beacon is green; second wave, descend."
		"HARD":
			return "COMMS // ROOK: Hard impact! You're upright. Beacon is blinking—follow the marker."
		"DAMAGED":
			return "COMMS // VALE: Ugly landing. Integrity is low, but the beacon still transmits."
		_:
			return "COMMS // CONTROL: Lead telemetry is gone. Abort deployment; recovery team, mark the site."


func _landing_aftermath_caption() -> String:
	match landing_outcome:
		"CLEAN":
			return "COMMS // MOTH: All eight on the ground, lead. You opened the window. They're coming through."
		"HARD":
			return "COMMS // ROOK: Your landing bent the beacon. It's still transmitting. I'm moving to you."
		"DAMAGED":
			return "COMMS // VALE: Hold position. Search team is riding your signal."
		_:
			return "COMMS // VALE: Lead suit is dark. We lost the first push. Rescue wave is inbound."


func _update_suit_audio() -> void:
	var stress := 0.3
	if elapsed < TUBE_HOLD_END:
		stress = 0.28
	elif elapsed < EJECTION_START:
		stress = lerpf(0.38, 0.76, _ease01((elapsed - TUBE_HOLD_END) / (EJECTION_START - TUBE_HOLD_END)))
	elif elapsed < CONTROL_BLEND_START:
		stress = lerpf(0.76, 1.0, _ease01((elapsed - EJECTION_START) / (CONTROL_BLEND_START - EJECTION_START)))
	elif elapsed < HANDOFF_TIME:
		stress = lerpf(0.9, 0.68, _control_blend())
	elif _hazard_index_for_time(elapsed) >= 0:
		stress = 0.88
	elif elapsed >= IMPACT_START:
		stress = 0.9
	elif integrity < 70.0:
		stress = maxf(stress, 0.7 + (70.0 - integrity) / 100.0)
	stress = clampf(stress, 0.0, 1.0)
	var breath_phase := 0.5 + 0.5 * sin(elapsed * TAU * (0.2 + 0.12 * stress))
	var heartbeat_phase := 0.5 + 0.5 * sin(elapsed * TAU * (0.85 + 0.55 * stress))
	var beats_per_minute := lerpf(58.0, 128.0, stress) + heartbeat_phase * lerpf(0.0, 12.0, stress)
	breath_audio.pitch_scale = lerpf(0.9, 1.16, stress) + sin(elapsed * 1.7) * 0.025
	breath_audio.volume_db = lerpf(-29.0, -18.0, stress) + (breath_phase - 0.5) * lerpf(0.6, 2.0, stress)
	heartbeat_audio.pitch_scale = beats_per_minute / 67.0
	heartbeat_audio.volume_db = lerpf(-32.0, -16.0, stress) + (heartbeat_phase - 0.5) * lerpf(0.6, 2.0, stress)
	_update_music_mix()


func _start_music() -> void:
	if not _has_audio_output or _music_started:
		return
	music_audio.play()
	_music_started = true


func _update_music_mix() -> void:
	if not _music_started:
		return
	var fade_in := _ease01(elapsed / 12.0)
	var volume_db := lerpf(-24.0, -12.0, fade_in)
	if elapsed < _radio_duck_until:
		volume_db -= 5.0
	music_audio.volume_db = volume_db


func _record_landing_outcome() -> void:
	if _outcome_recorded:
		return
	_outcome_recorded = true
	if integrity <= 0.0:
		landing_outcome = "FAILED"
	elif corridor_choice > 0:
		landing_outcome = "HARD"
	elif integrity < 60.0:
		landing_outcome = "DAMAGED"
	else:
		landing_outcome = "CLEAN"


func _beat_for_time(time_value: float) -> Dictionary:
	for beat in MISSION_BEATS:
		if time_value < float(beat["end"]):
			return beat
	return MISSION_BEATS.back()


func _operator_z_for_time(time_value: float) -> float:
	if time_value < EJECTION_START:
		return 0.0
	if time_value < HANDOFF_TIME:
		var duration := HANDOFF_TIME - EJECTION_START
		var ejection_time := time_value - EJECTION_START
		var initial_speed := (2.0 * EJECTION_DISTANCE / duration) - DESCENT_SPEED
		var deceleration := (initial_speed - DESCENT_SPEED) / duration
		return -(initial_speed * ejection_time - 0.5 * deceleration * ejection_time * ejection_time)
	return -EJECTION_DISTANCE - (time_value - HANDOFF_TIME) * DESCENT_SPEED


func _forward_speed_kms(time_value: float = -1.0) -> float:
	var sample_time := elapsed if time_value < 0.0 else time_value
	if sample_time < EJECTION_START:
		return 0.0
	if sample_time >= HANDOFF_TIME:
		return DESCENT_SPEED
	var duration := HANDOFF_TIME - EJECTION_START
	var initial_speed := (2.0 * EJECTION_DISTANCE / duration) - DESCENT_SPEED
	var deceleration := (initial_speed - DESCENT_SPEED) / duration
	return initial_speed - deceleration * (sample_time - EJECTION_START)


func _control_blend() -> float:
	return _ease01((elapsed - CONTROL_BLEND_START) / (HANDOFF_TIME - CONTROL_BLEND_START))


func _ease01(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _add_box(position: Vector3, size: Vector3, material: StandardMaterial3D, node_name: String) -> MeshInstance3D:
	return _add_box_to(self, position, size, material, node_name)


func _add_box_to(parent: Node3D, position: Vector3, size: Vector3, material: StandardMaterial3D, node_name: String) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = position
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	return mesh_instance


func _add_cylinder_to(parent: Node3D, position: Vector3, rotation: Vector3, radius: float, height: float, material: StandardMaterial3D, node_name: String) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 10
	mesh_instance.mesh = cylinder
	mesh_instance.position = position
	mesh_instance.rotation = rotation
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	return mesh_instance


func _add_kit_piece(model_name: String, position: Vector3, scale_value: Vector3, rotation: Vector3, material: StandardMaterial3D, parent: Node3D = null) -> Node3D:
	if not _kit_scenes.has(model_name):
		var path := "res://assets/kenney_space_station/%s.glb" % model_name
		var loaded := load(path) as PackedScene
		if loaded == null:
			push_error("Missing approved Kenney module: " + path)
			return null
		_kit_scenes[model_name] = loaded

	var instance := (_kit_scenes[model_name] as PackedScene).instantiate()
	if not instance is Node3D:
		push_error("Kenney module is not a Node3D scene: " + model_name)
		instance.queue_free()
		return null
	var piece := instance as Node3D
	piece.position = position
	piece.scale = scale_value
	piece.rotation = rotation
	if parent == null:
		add_child(piece)
	else:
		parent.add_child(piece)
	_apply_material_override(piece, material)
	return piece


func _apply_material_override(node: Node, material: StandardMaterial3D) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = material
	for child in node.get_children():
		_apply_material_override(child, material)
