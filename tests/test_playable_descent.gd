extends SceneTree

var failed := 0
var passed := 0


func _initialize() -> void:
	await process_frame
	await run_tests()
	print("PLAYABLE_DESCENT Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func run_tests() -> void:
	var scene: Node = load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	await physics_frame

	check_eq(scene is Node3D, true, "main scene is 3D")
	check_eq(scene.get_node_or_null("Camera3D") is Camera3D, true, "camera exists")
	check_eq(scene.camera.physics_interpolation_mode, Node3D.PHYSICS_INTERPOLATION_MODE_OFF, "camera renders the interpolated helmet pose without double interpolation")
	check_eq(scene.get_node_or_null("Operator") is CharacterBody3D, true, "powered suit uses a physics body")
	check_eq(scene.get_node_or_null("Operator/SuitCollision") is CollisionShape3D, true, "powered suit has a collision shape")
	check_eq(scene.get_node_or_null("Operator/SuitVisual/HeadCameraAnchor") is Marker3D, true, "camera mount is attached to the visual helmet")
	check_eq(scene.get_node_or_null("Operator/SuitVisual") is Node3D, true, "suit response is isolated from its collision body")
	check_eq((scene._head_camera_anchor.global_basis * Vector3.FORWARD).dot(Vector3.FORWARD) > 0.99, true, "neutral helmet view points down the descent path")
	check_eq(scene.get_node("Operator/SuitVisual").get_child_count() >= 30, true, "all armor meshes receive visual-only impulse")
	check_eq((scene.get_node("Operator") as CharacterBody3D).collision_mask, 0, "suit ignores un-authored world geometry")
	check_eq(count_area_nodes(scene), scene.HAZARD_EVENTS.size(), "authored hazard areas are the only proximity contacts")
	check_eq(scene.operator.global_basis.y.dot(Vector3.FORWARD) > 0.99, true, "operator is oriented headfirst into the drop")
	check_eq(scene.get_node_or_null("Planet") is Node3D, true, "planet exists")
	var planet_surface := (scene.get_node("Planet/Surface") as MeshInstance3D).mesh as SphereMesh
	check_eq(planet_surface.radius, scene.PLANET_RADIUS, "planet is a close, large-scale landing target")
	var early_planet_ratio: float = scene.PLANET_RADIUS / absf(scene.planet.position.z - scene._operator_z_for_time(30.0))
	var late_planet_ratio: float = scene.PLANET_RADIUS / absf(scene.planet.position.z - scene._operator_z_for_time(scene.TOUCHDOWN_TIME))
	check_eq(early_planet_ratio > 0.55, true, "planet dominates the horizon from the first minute")
	check_eq(late_planet_ratio > early_planet_ratio, true, "planet's apparent size grows throughout the descent")
	check_eq(scene.camera.far > absf(scene.planet.position.z) + scene.PLANET_RADIUS, true, "camera clipping includes the monumental planet from the opening")
	var landing_deck_top_z: float = scene.planet.position.z + scene.PLANET_RADIUS + scene.LANDING_PAD_THICKNESS
	check_eq(absf(landing_deck_top_z + scene.OPERATOR_COLLIDER_LENGTH * 0.5 - scene._operator_z_for_time(scene.TOUCHDOWN_TIME)) < 0.001, true, "touchdown aligns the suit with the visible landing deck")
	check_eq(scene.get_node_or_null("LandingSite/AssaultLandingDeck") is MeshInstance3D, true, "planet approach has a visible assault landing deck")
	check_eq(scene.get_node_or_null("LandingSite/ApproachTerrain") is MeshInstance3D, true, "landing is framed by a broad terrain patch")
	check_eq((scene.get_node("LandingSite/ApproachTerrain") as MeshInstance3D).global_basis.y.dot(Vector3.BACK) > 0.99, true, "landing terrain faces the approaching suit")
	check_eq(scene.get_node_or_null("LandingSite/BlueApproach") is MeshInstance3D, true, "clean approach lane is marked on the ground")
	check_eq(scene.get_node_or_null("LandingSite/AmberApproach") is MeshInstance3D, true, "hard approach lane is marked on the ground")
	check_eq(scene.get_node_or_null("Starfield") is MultiMeshInstance3D, true, "distant starfield is present")
	check_eq(scene.get_node_or_null("Hazard") is Node3D, true, "first telegraphed hazard exists")
	check_eq(scene.get_node_or_null("HazardTwo") is Node3D, true, "second telegraphed hazard exists")
	check_eq(scene.get_node_or_null("Hazard/CarrierKeel") is MeshInstance3D, true, "first threat is an identifiable carrier wreck")
	check_eq(scene.get_node_or_null("HazardEvent02/InterceptorFuselage") is MeshInstance3D, true, "later threat has a distinct interceptor silhouette")
	check_eq(scene.get_node_or_null("HazardEvent07/LiveReactor") is MeshInstance3D, true, "later threat uses a distinct reactor visual")
	check_eq(scene.get_node_or_null("Hazard/WarningPylon"), null, "encounters no longer reuse the red warning gate")
	check_eq(scene.get_node_or_null("Hazard/ClearLaneMarker"), null, "safe routes use the tactical HUD instead of a blue pole")
	check_eq(scene.get_node_or_null("Hazard/BeaconLamp"), null, "hazard escape directions are not hidden in world markers")
	check_eq(scene.HAZARD_EVENTS.size(), 8, "descent contains authored, paced threat encounters")
	check_eq(scene.get_node_or_null("CrossingRaider") is Node3D, true, "crossing raider target is present")
	check_eq(count_collision_objects(scene._player_target), 0, "shooting targets add no collision objects")
	check_eq(scene.get_node_or_null("Hazard/ContactArea") is Area3D, true, "hazard contact uses a physics overlap volume")
	check_eq(scene.get_node_or_null("Hazard/ContactArea/DangerVolume") is CollisionShape3D, true, "hazard overlap has a collision shape")
	check_eq(scene.get_node_or_null("CleanCorridor") is Node3D, true, "clean landing lane exists")
	check_eq(scene.get_node_or_null("HUD/DescentNavigator") is Control, true, "tactical navigation HUD overlays the gameplay view")
	check_eq(scene._navigation_hud.size.is_equal_approx(scene.get_viewport().get_visible_rect().size), true, "tracking HUD covers the full gameplay viewport")
	var navigator_panel: Rect2 = scene._navigation_hud.call("panel_rect")
	check_eq(navigator_panel.intersects((scene.get_node("HUD/MissionProgress") as Control).get_global_rect()), false, "navigation data panel stays clear of mission progress")
	check_eq(navigator_panel.intersects((scene.get_node("HUD/Prompt") as Control).get_global_rect()), false, "navigation data panel stays clear of the control prompt")
	check_eq(scene.get_node_or_null("OrbitalDropPods") is MultiMeshInstance3D, true, "opening drop pods use one multimesh")
	check_eq(scene.get_node_or_null("BattleFire") is MultiMeshInstance3D, true, "battle bolts use one multimesh")
	check_eq(scene.get_node_or_null("DistantWarbands") is MultiMeshInstance3D, true, "distant battle formations use one multimesh")
	check_eq(scene.get_node_or_null("VelocityStreaks"), null, "star-like velocity streaks are removed")
	check_eq(scene.get_node_or_null("Audio/Radio"), null, "radio static bed is removed")
	check_eq(scene.get_node_or_null("CinematicEffects/PostFX") is ColorRect, true, "cinematic screen effects are available")
	check_eq(ResourceLoader.exists("res://assets/kenney_space_station/floor.glb"), true, "licensed station module imported")
	check_eq(ResourceLoader.exists("res://assets/suit_audio/helmet_breathing.mp3"), true, "CC0 suit breathing is present")
	check_eq(ResourceLoader.exists("res://assets/suit_audio/heartbeat_four_beats.mp3"), true, "CC0 heartbeat is present")
	check_eq(ResourceLoader.exists("res://assets/music/goliath_scott_buckley.mp3"), true, "attributed battle score is present")
	check_eq(ResourceLoader.exists("res://assets/kenney_scifi_sounds/thrusterFire_000.ogg"), true, "CC0 thruster and release effect is present")

	check_eq(scene.MISSION_LENGTH, 240.0, "mission follows the authored four-minute target")
	check_eq(scene.HANDOFF_TIME, 30.0, "control handoff follows the chaotic opening")
	check_eq(scene._beat_for_time(0.0)["name"], "SEALED TUBE", "mission opens in the quiet launch tube")
	check_eq(scene._beat_for_time(6.0)["name"], "EJECTION COUNTDOWN", "countdown reaches ejection quickly")
	check_eq(scene._beat_for_time(10.0)["name"], "EJECTION", "rapid ejection has its own beat")
	check_eq(scene._beat_for_time(20.0)["name"], "DESCENT FORMATION", "first half-minute stays chaotic")
	check_eq(scene._beat_for_time(28.0)["name"], "CONTROL HANDOFF", "manual control ramps in continuously")
	check_eq(scene._beat_for_time(30.0)["name"], "WING ASSEMBLY", "control becomes available at thirty seconds")
	check_eq(scene._beat_for_time(41.0)["name"], "CARRIER BREAKUP", "first encounter has a specific scripted beat")
	check_eq(scene.RADIO_CHATTER.size() >= 18, true, "the descent includes timed chatter between combatants")
	check_eq(scene._beat_for_time(scene.MOTH_SIGNAL_LOSS_TIME)["event"], "squad_link_lost", "the lost-call-sign beat drives a squad signal event")
	check_eq(scene._beat_for_time(scene.MOTH_SIGNAL_REJOIN_TIME)["event"], "beacon_restored", "the approach beat restores the squad and blinds the relay")
	check_eq(scene._radio_voice_tuning("VALE") != scene._radio_voice_tuning("MOTH"), true, "radio speakers have distinct vocal profiles")
	check_eq(scene._freefall_instability(100.0) > 0.0, true, "AI-assisted freefall remains dynamically unstable after handoff")
	check_eq(scene.DESCENT_SPEED >= 12.0, true, "sustained descent is at least ten times the former 1.2-unit speed")
	check_eq(scene._operator_z_for_time(7.0), 0.0, "operator remains restrained during tube countdown")
	check_eq(scene._operator_z_for_time(8.0), 0.0, "ejection motion begins on the release beat")
	check_eq(scene._forward_speed_kms(8.0) > 22.0, true, "ejection opens at battlefield speed")
	check_eq(scene._forward_speed_kms(30.0), scene.DESCENT_SPEED, "ejection decelerates smoothly to descent speed")
	check_eq(scene._operator_z_for_time(30.0), -385.0, "high-speed opening carries through control handoff")
	var corridor_midpoint: float = (scene.CORRIDOR_START + scene.TOUCHDOWN_TIME) * 0.5
	check_eq(absf(scene._operator_z_for_time(corridor_midpoint) - scene.get_node("CleanCorridor").position.z) < 0.01, true, "landing corridors align with the retimed descent")
	check_eq(absf(scene._operator_z_for_time(39.0) - scene.get_node("Hazard").position.z) < 1.0, true, "first debris field aligns with the earlier descent")
	check_eq(absf(scene._operator_z_for_time(169.0) - scene.get_node("HazardTwo").position.z) < 1.0, true, "second debris field aligns with the retimed descent")
	check_eq(ProjectSettings.get_setting("audio/general/text_to_speech"), true, "spoken radio is enabled for local system voices")
	var radio_bus_index: int = AudioServer.get_bus_index("RadioFX")
	check_eq(radio_bus_index >= 0, true, "radio artifacts have a dedicated processing bus")
	if radio_bus_index >= 0:
		check_eq(AudioServer.get_bus_effect_count(radio_bus_index) >= 2, true, "radio artifacts use filtering and saturation")
	var radio_artifacts := scene.get_node_or_null("RadioArtifacts") as AudioStreamPlayer
	check_eq(radio_artifacts != null, true, "radio squelch is generated as an in-game audio stream")
	if radio_artifacts != null:
		check_eq(radio_artifacts.stream is AudioStreamGenerator, true, "radio bursts are generated without a continuous static asset")
		check_eq(radio_artifacts.bus, "RadioFX", "radio bursts route through the distorted effects bus")
	check_eq(scene._beat_for_time(53.0)["name"], "INTERCEPTOR WRECK", "second debris encounter has an authored beat")
	check_eq(scene._combat_target_index_for_time(150.0), 4, "later shooting interactions remain individually actionable")
	check_eq(scene._hazard_index_for_time(39.0), 0, "first debris window has an explicit cue interval")
	check_eq(scene._hazard_index_for_time(90.0), 2, "later debris windows remain individually actionable")
	check_eq(scene._hazard_index_for_time(120.0), -1, "damage cannot occur outside an authored threat window")
	check_eq(scene._beat_for_time(240.0)["name"], "AFTERMATH", "mission has a readable aftermath")
	check_eq(InputMap.has_action("move_up"), true, "explicit up control action exists")
	check_eq(InputMap.has_action("move_down"), true, "explicit down control action exists")
	check_eq(InputMap.has_action("fire_weapon"), true, "weapon fire has a dedicated input action")
	check_eq(scene.COMBAT_TARGET_EVENTS.size(), 6, "six crossing raider engagements keep the descent active")
	check_eq(scene._combat_target_index_for_time(46.0), 0, "first crossing target has a discrete firing window")
	var breath_stream := (scene.get_node("Audio/Breath") as AudioStreamPlayer).stream as AudioStreamMP3
	var heartbeat_stream := (scene.get_node("Audio/Heartbeat") as AudioStreamPlayer).stream as AudioStreamMP3
	var score_stream := (scene.get_node("Audio/Music") as AudioStreamPlayer).stream as AudioStreamMP3
	var atmosphere_stream := (scene.get_node("Audio/Atmosphere") as AudioStreamPlayer).stream as AudioStreamGenerator
	var release_stream := (scene.get_node("Audio/Release") as AudioStreamPlayer).stream as AudioStreamOggVorbis
	check_eq(breath_stream.loop, true, "suit breathing loops")
	check_eq(heartbeat_stream.loop, true, "suit heartbeat loops")
	check_eq(score_stream.loop, true, "licensed score repeats when the track ends")
	check_eq(atmosphere_stream != null, true, "procedural suit and atmospheric drag sound is available")
	check_eq(AudioServer.get_bus_index("AtmosphereFX") >= 0, true, "atmospheric texture has its own mix bus")
	check_eq(scene._atmosphere_intensity(scene.ATMOSPHERE_ENTRY_START + scene.ATMOSPHERE_RAMP_DURATION) > scene._atmosphere_intensity(100.0), true, "atmospheric drag sound grows as the planet approaches")
	check_eq(scene.RADIO_TTS_VOLUME > 48, true, "radio chatter is mixed above the previous quiet voice level")
	check_eq(release_stream.get_length() > 0.0, true, "ejection release cue is available")
	check_eq(scene.get_node_or_null("Audio/Engine"), null, "low-quality launch engine cue is replaced")
	check_eq((scene.get_node("Audio/Breath") as AudioStreamPlayer).playing, scene._has_audio_output, "breathing follows audio-device availability")
	check_eq((scene.get_node("Audio/Heartbeat") as AudioStreamPlayer).playing, scene._has_audio_output, "heartbeat follows audio-device availability")
	scene.elapsed = 2.0
	scene._update_suit_audio()
	var calm_breath_pitch: float = scene.breath_audio.pitch_scale
	var calm_heartbeat_pitch: float = scene.heartbeat_audio.pitch_scale
	scene.elapsed = 20.0
	scene._update_suit_audio()
	check_eq(scene.breath_audio.pitch_scale != calm_breath_pitch, true, "breathing changes under ejection stress")
	check_eq(scene.heartbeat_audio.pitch_scale != calm_heartbeat_pitch, true, "heartbeat accelerates under ejection stress")
	check_eq(scene.breath_audio.volume_db <= -16.0, true, "breathing stays below the dialogue mix")
	check_eq(scene.heartbeat_audio.volume_db <= -14.0, true, "heartbeat stays below the dialogue mix")
	scene._music_started = true
	scene.elapsed = 0.0
	scene._update_music_mix()
	var tube_music_level: float = scene.music_audio.volume_db
	scene.elapsed = 5.0
	scene._update_music_mix()
	check_eq(scene.music_audio.volume_db > tube_music_level, true, "score builds audibly during the sealed-tube hold")
	scene.elapsed = 400.0
	scene._update_music_mix()
	check_eq(scene.music_audio.volume_db >= -12.0, true, "score remains audible late in the descent")
	scene._music_started = false
	scene.elapsed = 2.0
	scene._update_cinematic_effects()
	check_eq((scene.get_node("CinematicEffects/PostFX") as ColorRect).visible, true, "cinematic film treatment stays active in the opening")
	check_eq(float(scene._cinematic_material.get_shader_parameter("motion_blur_strength")) < 0.002, true, "quiet tube hold keeps motion blur restrained")
	check_eq(float(scene._cinematic_material.get_shader_parameter("film_grain_strength")) > 0.0, true, "film grain persists through calm and action")
	check_eq(float(scene._cinematic_material.get_shader_parameter("letterbox_fraction")) > 0.0, true, "cinematic frame bars persist through gameplay")
	for cinematic_time in [30.0, 60.0, 150.0, 220.0, 239.0]:
		scene.elapsed = cinematic_time
		scene._update_cinematic_effects()
		check_eq((scene.get_node("CinematicEffects/PostFX") as ColorRect).visible, true, "cinematic film remains active at %.0f seconds" % cinematic_time)
	scene.elapsed = 10.0
	scene.reduced_camera_motion = false
	scene._update_cinematic_effects()
	var full_blur_strength: float = scene._cinematic_material.get_shader_parameter("motion_blur_strength")
	check_eq((scene.get_node("CinematicEffects/PostFX") as ColorRect).visible, true, "ejection activates cinematic blur and color fringing")
	scene.reduced_camera_motion = true
	scene._update_cinematic_effects()
	var reduced_blur_strength: float = scene._cinematic_material.get_shader_parameter("motion_blur_strength")
	check_eq(reduced_blur_strength < full_blur_strength, true, "reduced-motion mode softens cinematic effects")
	scene.reduced_camera_motion = false
	var maximum_shake := 0.0
	for shake_time in [30.0, 60.0, 100.0, 150.0, 180.0, 210.0, 220.0, 235.0]:
		maximum_shake = maxf(maximum_shake, scene._camera_ambient_offset(shake_time).length())
	check_eq(maximum_shake > 0.3, true, "mixed-frequency camera shake has visible force through freefall")
	scene.reduced_camera_motion = true
	var reduced_shake := 0.0
	for shake_time in [30.0, 60.0, 100.0, 150.0, 180.0, 210.0, 220.0, 235.0]:
		reduced_shake = maxf(reduced_shake, scene._camera_ambient_offset(shake_time).length())
	check_eq(reduced_shake < maximum_shake, true, "reduced-motion option lowers continuous camera shake")
	scene.reduced_camera_motion = false

	scene._reset_run(false)
	check_eq(scene._music_started, scene._has_audio_output, "music starts immediately on the opening reset")
	check_eq(scene._head_camera_blend(26.0), 0.0, "helmet view begins with the control handoff transition")
	check_eq(scene._head_camera_blend(28.0) > 0.0 and scene._head_camera_blend(28.0) < 1.0, true, "camera blends toward first person as controls come online")
	check_eq(scene._head_camera_blend(30.0), 1.0, "camera is first person when control is fully handed over")
	scene.elapsed = 60.0
	scene.operator.position = Vector3(0.0, 0.0, scene._operator_z_for_time(scene.elapsed))
	scene.operator.reset_physics_interpolation()
	scene._update_camera(2.0)
	check_eq(scene.camera.global_position.distance_to(scene._head_camera_anchor.global_position) < 0.6, true, "controlled descent camera follows the moving helmet mount")
	check_eq((scene.camera.global_basis * Vector3.FORWARD).dot(scene._head_camera_anchor.global_basis * Vector3.FORWARD) > 0.98, true, "first-person camera orientation follows the head mount")
	check_eq(scene._operator_visual.visible, false, "first-person framing hides suit meshes that would clip into the view")
	var helmet_basis: Basis = scene._head_camera_anchor.global_basis
	scene._operator_visual.rotation.z += 0.12
	scene._operator_visual.reset_physics_interpolation()
	scene._update_camera(1.0)
	check_eq((scene.camera.global_basis * Vector3.FORWARD).dot(scene._head_camera_anchor.global_basis * Vector3.FORWARD) > 0.98, true, "helmet lean and roll are reflected by the camera")
	check_eq(scene._head_camera_anchor.global_basis != helmet_basis, true, "visual suit impulse moves the head mount")
	scene.elapsed = 36.0
	scene.operator.position.z = scene._operator_z_for_time(scene.elapsed)
	scene.operator.reset_physics_interpolation()
	scene._update_camera(1.0)
	scene._update_navigation_hud()
	check_eq(scene._navigation_hud.get("_mode"), "threat", "the upcoming wreck cue opens the tactical route display")
	check_eq(scene._navigation_hud.get("_threat_name"), "CARRIER", "the route display identifies the approaching wreck")
	check_eq(scene._navigation_hud.get("_evade_direction"), "UP / RIGHT", "the HUD displays the authored clear course")
	check_eq(float(scene._navigation_hud.get("_range_km")) > 0.0, true, "the route display gives distance to the threat")
	check_eq(scene._navigation_hud.get("_tracking_target_position"), scene.get_node("Hazard").global_position, "screen reticle tracks the actual authored wreck node")
	var tracked_projection: Dictionary = scene._navigation_hud.call("_project_world_position", scene.get_node("Hazard").global_position)
	check_eq(tracked_projection["on_screen"], true, "world target projection places the wreck in the camera view")
	var offscreen_projection: Dictionary = scene._navigation_hud.call(
		"_project_world_position",
		scene.camera.global_position + scene.camera.global_basis * Vector3(1000.0, 0.0, -10.0)
	)
	check_eq(offscreen_projection["on_screen"], false, "offscreen targets switch to edge guidance")
	check_eq(float(offscreen_projection["position"].x) <= scene._navigation_hud.size.x - 26.0, true, "edge guidance remains inside the viewport")
	scene._navigation_hud.call("show_flight", scene.camera)
	check_eq(scene._navigation_hud.get("_mode"), "flight", "the center flight reticle remains visible between authored threats")
	scene.elapsed = 46.0
	scene._update_camera(1.0 / 60.0)
	scene._update_combat_target()
	scene._update_navigation_hud()
	check_eq(scene._navigation_hud.get("_mode"), "combat", "crossing targets replace the flight reticle with combat guidance")
	check_eq(scene._navigation_hud.get("_combat_target_name"), "RAIDER SCOUT", "combat HUD identifies the crossing target")
	scene._player_target.global_position = scene.camera.global_position + scene.camera.global_basis * Vector3(0.0, 0.0, -12.0)
	check_eq(scene._fire_player_weapon(), true, "centered target can be hit with the fire action")
	check_eq(scene._combat_target_results[0], "HIT", "successful shot resolves the target")
	check_eq(scene._player_target.visible, false, "destroyed target leaves the crossing lane")
	check_eq(scene._navigation_hud.get("_combat_target_hit"), true, "HUD confirms a successful shot")
	check_eq(scene._fire_player_weapon(), false, "weapon cooldown debounces repeated shots")
	scene._reset_run(true)
	scene.elapsed = 46.0
	scene._update_camera(1.0 / 60.0)
	scene._update_combat_target()
	scene._player_target.global_position = scene.camera.global_position + scene.camera.global_basis * Vector3(50.0, 0.0, -12.0)
	check_eq(scene._fire_player_weapon(), false, "shots outside the center aim radius miss")
	check_eq(scene.integrity, 100.0, "a miss only applies its consequence when the target escapes")
	scene.elapsed = 52.1
	scene._update_combat_target()
	check_eq(scene._combat_target_results[0], "MISSED", "escaped target records a missed engagement")
	check_eq(scene.integrity, 94.0, "missed engagement applies bounded damage without a collision")
	scene._reset_run(true)
	scene.elapsed = scene.LANDING_REVEAL_TIME - 1.0
	scene._update_landing_site()
	check_eq(scene._landing_site.visible, false, "landing site stays concealed before its reveal cue")
	scene.elapsed = scene.LANDING_REVEAL_TIME
	scene._update_landing_site()
	check_eq(scene._landing_site.visible, true, "the landing deck appears on its timed reveal")
	scene.elapsed = scene.CORRIDOR_START
	scene._update_navigation_hud()
	check_eq(scene._navigation_hud.get("_mode"), "landing", "the route display changes to lane selection near touchdown")
	check_eq(scene._navigation_hud.get("_tracking_target_position"), scene.get_node("LandingSite/AssaultLandingDeck").global_position, "landing HUD tracks the assault deck")
	scene.elapsed = scene.TOUCHDOWN_TIME
	scene.operator.position = Vector3(-4.0, -0.2, scene._operator_z_for_time(scene.elapsed) + 10.0)
	scene.corridor_choice = -1
	scene._enter_phase(scene._beat_for_time(scene.elapsed))
	check_eq(scene._landing_touchdown, true, "impact reaches the rendered landing deck")
	check_eq(scene.operator.position.z, scene._operator_z_for_time(scene.TOUCHDOWN_TIME), "touchdown stops the suit at the ground")
	check_eq(scene.operator.velocity, Vector3.ZERO, "the suit no longer falls after impact")
	check_eq(scene._landing_site.visible, true, "the landing scene remains visible through the aftermath")
	scene.elapsed = scene.TOUCHDOWN_TIME + 0.6
	scene._update_camera(0.1)
	check_eq(scene._operator_visual.visible, true, "suit visuals return as the camera pulls back for landing")
	scene._physics_process(1.0 / 60.0)
	check_eq(scene.operator.position.z, scene._operator_z_for_time(scene.TOUCHDOWN_TIME), "post-impact physics holds the suit on the pad")
	scene._reset_run(false)
	scene.elapsed = 7.0
	scene._update_hud()
	check_eq(scene.prompt_label.text.contains("EJECTION IN 3"), true, "countdown is legible before release")
	scene.elapsed = 10.0
	scene.operator.position = Vector3(0.0, 0.0, scene._operator_z_for_time(scene.elapsed))
	scene._update_formation()
	scene._update_background_fighters()
	scene._update_squad_formation()
	scene._update_combat_effects()
	check_eq(scene._escort_ships.all(func(ship: Node3D) -> bool: return ship.visible), true, "fleet appears and maneuvers after ejection")
	check_eq(scene._escort_ships.size(), scene.CLOSE_FIGHTER_COUNT, "close fleet contains opposing pass-by fighters")
	check_eq(scene._rain_multimesh_instance.multimesh.instance_count, scene.DROP_POD_COUNT, "drop formations contain a large pack of pods")
	check_eq(scene._background_fighter_instance.multimesh.instance_count, scene.BACKGROUND_FIGHTER_COUNT, "distant warbands are instanced for scale")
	check_eq(scene._background_fighter_instance.visible, true, "distant warbands appear during the battle")
	check_eq(scene._formation_suit_root.visible, true, "friendly squad suits join the opening formation")
	check_eq(scene._combat_multimesh_instance.visible, true, "cross-fleet fire appears during the opening battle")
	check_eq(scene._combat_profiles.size(), scene.SHIP_PROJECTILE_COUNT + scene.COVER_FIRE_COUNT + scene.PLANET_FIRE_COUNT, "battle includes ship, covering and planetary fire")
	check_eq(scene._combat_profiles[scene.SHIP_PROJECTILE_COUNT]["kind"], "cover", "friendly covering fire has its own stream")
	check_eq(scene._combat_profiles[scene.SHIP_PROJECTILE_COUNT + scene.COVER_FIRE_COUNT]["kind"], "planet", "hostile fire originates from the planet")
	check_eq(scene._combat_multimesh_instance.multimesh.mesh is CylinderMesh, true, "weapon tracers use tapered 3D bolts")
	check_eq(scene._combat_material.shader.code.contains("ion_bands"), true, "weapon tracers use animated emissive banding")
	check_eq(scene._combat_multimesh_instance.multimesh.use_custom_data, true, "weapon shader receives faction color per tracer")
	check_eq(scene._formation_suit_profiles.size(), scene.COMPANION_SUIT_COUNT, "a full allied suit formation accompanies the player")
	check_eq(scene._formation_suit_actors.size(), scene.COMPANION_SUIT_COUNT, "companion suits use visible individual actors")
	check_eq(scene._formation_suit_actors[scene.SQUAD_SIGNAL_MEMBER_INDEX].name.contains("MOTH"), true, "the missing call sign maps to a visible squad member")
	scene._update_squad_formation()
	var nearest_squad_suit := INF
	for suit_actor in scene._formation_suit_actors:
		nearest_squad_suit = minf(nearest_squad_suit, suit_actor.global_position.distance_to(scene.operator.global_position))
	check_eq(nearest_squad_suit < 25.0, true, "the allied squad stays clearly inside the player's view")
	scene.elapsed = 17.5
	scene._update_radio_chatter()
	check_eq(scene.caption_label.text.contains("MOTH: Veyra's relay"), true, "timed chatter updates the radio subtitle")
	check_eq(scene._next_radio_chatter_index, 1, "radio chatter advances once when its timecode is reached")
	scene.elapsed = scene.MOTH_SIGNAL_LOSS_TIME
	scene._enter_phase(scene._beat_for_time(scene.MOTH_SIGNAL_LOSS_TIME))
	check_eq(scene._squad_signal_lost, true, "the callsign-lost event dims the squadmate telemetry")
	check_eq(scene._squad_signal_material.emission_energy_multiplier < 0.1, true, "lost squad signal has a visible telemetry consequence")
	scene.elapsed = scene.MOTH_SIGNAL_LOSS_TIME + 8.0
	scene.operator.position = Vector3(0.0, 0.0, scene._operator_z_for_time(scene.elapsed))
	scene._update_squad_formation()
	var moth_separated_offset: Vector3 = scene._formation_suit_actors[scene.SQUAD_SIGNAL_MEMBER_INDEX].global_position - scene.operator.global_position
	scene.elapsed = scene.MOTH_SIGNAL_REJOIN_TIME
	scene._enter_phase(scene._beat_for_time(scene.MOTH_SIGNAL_REJOIN_TIME))
	check_eq(scene._squad_signal_lost, false, "the beacon-restored event returns the squadmate signal")
	check_eq(scene._planet_fire_blind_at, scene.MOTH_SIGNAL_REJOIN_TIME, "restored beacon starts the surface-fire suppression")
	check_eq(scene._planet_fire_intensity(scene.MOTH_SIGNAL_REJOIN_TIME), 1.0, "planetary fire fades in from its current state")
	check_eq(scene._planet_fire_intensity(scene.MOTH_SIGNAL_REJOIN_TIME + 12.0), 0.0, "the relay's fire is visibly suppressed after the beacon code")
	scene.elapsed = scene.MOTH_SIGNAL_REJOIN_TIME + 8.0
	scene.operator.position = Vector3(0.0, 0.0, scene._operator_z_for_time(scene.elapsed))
	scene._update_squad_formation()
	var moth_rejoined_offset: Vector3 = scene._formation_suit_actors[scene.SQUAD_SIGNAL_MEMBER_INDEX].global_position - scene.operator.global_position
	check_eq(moth_rejoined_offset.distance_to(moth_separated_offset) > 4.0, true, "the squadmate visibly rejoins after the signal returns")
	check_eq(scene._squad_signal_material.emission_energy_multiplier > 1.0, true, "restored squad telemetry lights again")
	scene._reset_run(false)
	var smallest_escort_clearance := INF
	var smooth_escort_pass := true
	var missing_ship_collision := 0
	for ship_index in range(scene._escort_profiles.size()):
		var profile: Dictionary = scene._escort_profiles[ship_index]
		for sample in range(101):
			var ship_offset: Vector3 = scene._escort_trajectory(profile, float(sample) / 100.0)
			smallest_escort_clearance = minf(smallest_escort_clearance, absf(ship_offset.x) - 6.0)
		var before_curve_midpoint: Vector3 = scene._escort_trajectory(profile, 0.499)
		var after_curve_midpoint: Vector3 = scene._escort_trajectory(profile, 0.501)
		smooth_escort_pass = smooth_escort_pass and before_curve_midpoint.distance_to(after_curve_midpoint) < 10.0
		for ship_part in scene._escort_ships[ship_index].get_children():
			if ship_part is CollisionObject3D:
				missing_ship_collision += 1
	check_eq(smallest_escort_clearance >= 16.0, true, "escort routes keep ships clear of the full player steering envelope")
	check_eq(smooth_escort_pass, true, "escort trajectories are continuous rather than looping oscillations")
	check_eq(missing_ship_collision, 0, "fighter meshes have no collision bodies")
	var smallest_distant_clearance := INF
	for profile in scene._background_fighter_profiles:
		for sample in range(101):
			var ship_offset: Vector3 = scene._background_fighter_trajectory(profile, float(sample) / 100.0)
			smallest_distant_clearance = minf(smallest_distant_clearance, absf(ship_offset.x) - 6.0)
	check_eq(smallest_distant_clearance >= 79.0, true, "distant warbands remain outside the player collision envelope")
	var drop_pod_mesh := scene._rain_multimesh_instance.multimesh.mesh as CapsuleMesh
	check_eq(drop_pod_mesh != null, true, "ejection traffic uses capsule-shaped armored drops, not orange blocks")
	check_eq(drop_pod_mesh.material == scene._edge_material, true, "drop pods use restrained metallic armor rather than hazard orange")
	var closest_drop_clearance := INF
	for profile in scene._rain_profiles:
		closest_drop_clearance = minf(closest_drop_clearance, float(profile["x"]) - 6.0)
	check_eq(closest_drop_clearance >= 22.0, true, "ejection pods pass outside the player's steering envelope")
	check_eq(scene._hazard_debris_profiles.size(), 32, "all authored debris fields include fast moving fragments")
	check_eq((scene._armor_material.albedo_texture is NoiseTexture2D) and scene._armor_material.normal_enabled, true, "armor has procedural surface and normal detail")
	check_eq((scene._rock_material.albedo_texture is NoiseTexture2D) and scene._rock_material.normal_enabled, true, "wreckage has procedural surface and normal detail")
	var ship_position_at_ejection: Vector3 = scene._escort_ships[0].position
	scene.elapsed = 16.0
	scene.operator.position.z = scene._operator_z_for_time(scene.elapsed)
	scene._update_formation()
	check_eq(scene._escort_ships[0].position.distance_to(ship_position_at_ejection) > 1.0, true, "formation ships execute visible maneuvers")

	var flyby_profile: Dictionary = scene._escort_profiles[0].duplicate()
	scene._escort_profiles[0]["hostile"] = false
	scene._escort_profiles[0]["x"] = 0.0
	scene._escort_profiles[0]["y"] = 0.0
	scene._escort_profiles[0]["phase"] = 0.0
	scene._escort_profiles[0]["pass_phase"] = 0.0
	scene._escort_profiles[0]["pass_speed"] = 0.1
	scene.elapsed = 8.0
	scene._update_formation()
	var fighter_z_before_pass: float = scene._escort_ships[0].position.z - scene.operator.position.z
	scene.elapsed = 15.0
	scene._update_formation()
	var fighter_z_after_pass: float = scene._escort_ships[0].position.z - scene.operator.position.z
	check_eq(fighter_z_before_pass < 0.0 and fighter_z_after_pass > 0.0, true, "friendly fighter visibly passes the operator")
	scene._escort_profiles[0] = flyby_profile

	var planet_fire_index: int = scene.SHIP_PROJECTILE_COUNT + scene.COVER_FIRE_COUNT
	var planet_fire_profile: Dictionary = scene._combat_profiles[planet_fire_index]
	var saved_planet_fire_profile: Dictionary = planet_fire_profile.duplicate()
	planet_fire_profile["speed"] = 0.1
	planet_fire_profile["phase"] = 0.0
	scene.elapsed = 8.0
	var planet_shot_start: Vector3 = scene._combat_projectile_transform(planet_fire_profile, scene.elapsed).origin
	scene.elapsed = 8.5
	var planet_shot_advanced: Vector3 = scene._combat_projectile_transform(planet_fire_profile, scene.elapsed).origin
	var planet_shot_target: Vector3 = scene.operator.global_position + Vector3(float(planet_fire_profile["target_x"]), float(planet_fire_profile["target_y"]), 12.0)
	check_eq(planet_shot_advanced.distance_to(planet_shot_target) < planet_shot_start.distance_to(planet_shot_target), true, "hostile bolts travel from the planet toward the operator")
	scene._combat_profiles[planet_fire_index] = saved_planet_fire_profile

	scene.elapsed = 100.0
	scene.operator.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
	scene._physics_process(1.0 / 60.0)
	check_eq(scene.operator.rotation.y != 0.0, true, "AI-assisted suit attitude continues to correct in freefall")
	scene.elapsed = 200.0
	scene.operator.position.z = scene._operator_z_for_time(scene.elapsed)
	scene._update_formation()
	scene._update_background_fighters()
	scene._update_squad_formation()
	scene._update_combat_effects()
	check_eq(scene._escort_ships.all(func(ship: Node3D) -> bool: return ship.visible), true, "fighter fly-bys continue through the descent")
	check_eq(scene._background_fighter_instance.visible, true, "distant warbands remain active through the descent")
	check_eq(scene._formation_suit_root.visible, true, "allied suit formation remains with the operator")
	check_eq(scene._combat_multimesh_instance.visible, true, "covering and hostile fire continue through the descent")
	check_eq((scene._background_fighter_instance.global_position - scene.operator.global_position).length() < 0.001, true, "distant warbands remain framed around the player at mid-descent")
	check_eq((scene._combat_multimesh_instance.global_position - scene.operator.global_position).length() < 0.001, true, "battle fire remains framed around the player at mid-descent")
	scene.elapsed = scene.TOUCHDOWN_TIME - 1.0
	scene._update_formation()
	scene._update_background_fighters()
	scene._update_squad_formation()
	scene._update_combat_effects()
	check_eq(scene._combat_multimesh_instance.visible, true, "weapons continue into the final freefall")
	check_eq(scene._formation_suit_root.visible, true, "friendly suits stay with the operator until impact")
	scene.elapsed = scene.BATTLE_END
	scene._update_formation()
	scene._update_background_fighters()
	scene._update_squad_formation()
	scene._update_combat_effects()
	check_eq(scene._combat_multimesh_instance.visible, false, "battle effects clear at impact approach")
	check_eq(scene._formation_suit_root.visible, false, "formation clears as impact begins")

	var debris_profile: Dictionary = scene._hazard_debris_profiles[0]
	var saved_debris_profile: Dictionary = debris_profile.duplicate()
	debris_profile["speed"] = 0.25
	debris_profile["phase"] = 0.0
	scene.elapsed = scene.HAZARD_ONE_WINDOW.x
	scene._update_hazard_visuals()
	var debris_position_start: Vector3 = (debris_profile["node"] as Node3D).position
	scene.elapsed += 1.0
	scene._update_hazard_visuals()
	var debris_position_advanced: Vector3 = (debris_profile["node"] as Node3D).position
	check_eq((debris_profile["node"] as Node3D).visible, true, "fast debris becomes visible in the hazard approach")
	check_eq(debris_position_advanced.distance_to(debris_position_start) > 1.0, true, "debris sweeps through the corridor at speed")
	scene._hazard_debris_profiles[0] = saved_debris_profile

	scene._reset_run(false)
	scene.elapsed = 5.0
	scene._update_camera(1.0)
	check_eq(scene.camera.global_position.z >= -17.5 and scene.camera.global_position.z <= 5.5, true, "calm tube camera remains within passage")
	check_eq(absf(scene.camera.global_position.x) <= 3.6, true, "tube framing leaves lateral clearance")
	scene.elapsed = 10.0
	scene.operator.position = Vector3(8.0, 0.0, scene._operator_z_for_time(scene.elapsed))
	scene._update_camera(1.0)
	scene._update_drop_pods()
	check_eq(scene.camera.global_position.z < -17.5, true, "ejection camera clears the tube with the accelerated operator")
	check_eq(scene.camera.global_position.distance_to(scene.operator.global_position) < 12.0, true, "ejection camera stays framed on the operator")
	check_eq((scene.get_node("OrbitalDropPods") as MultiMeshInstance3D).visible, true, "drop pods are visible during the opening")
	check_eq((scene._rain_multimesh_instance.global_position - scene.operator.global_position).length() < 0.001, true, "drop pod bounds follow the operator instead of culling during ejection")
	scene._reset_run(false)
	scene.elapsed = 10.0
	scene.operator.position = Vector3(0.0, 0.0, scene._operator_z_for_time(scene.elapsed))
	scene._update_camera(1.0)
	var full_motion_offset: float = absf(scene.camera.global_position.x)
	scene._reset_run(false)
	scene.reduced_camera_motion = true
	scene.elapsed = 10.0
	scene.operator.position = Vector3(0.0, 0.0, scene._operator_z_for_time(scene.elapsed))
	scene._update_camera(1.0)
	var reduced_motion_offset: float = absf(scene.camera.global_position.x)
	check_eq(reduced_motion_offset < full_motion_offset, true, "reduced-motion mode lowers opening camera shake")
	scene._update_hud()
	check_eq(scene.status_label.text.contains("MOTION REDUCED"), true, "motion setting is visible in the HUD")
	var motion_toggle := InputEventKey.new()
	motion_toggle.pressed = true
	motion_toggle.keycode = KEY_M
	scene._unhandled_input(motion_toggle)
	check_eq(scene.reduced_camera_motion, false, "M toggles reduced camera motion")
	for shake_time in [0.0, 5.0, 30.0, 50.0, 150.0, 235.0, 239.0]:
		check_eq(scene._camera_shake_intensity(shake_time) > 0.0, true, "cinematic camera shake remains active at %.0f seconds" % shake_time)
	var original_seed: int = scene.seed
	var original_hazard_x: float = scene.hazard_x
	scene._reset_run(true)
	scene._update_drop_pods()
	check_eq(scene.elapsed, scene.HANDOFF_TIME, "replay starts at control handoff")
	check_eq((scene.get_node("OrbitalDropPods") as MultiMeshInstance3D).visible, false, "drop pods clear at control handoff")
	check_eq(scene.seed, original_seed, "replay retains the same seed")
	check_eq(scene.hazard_x, original_hazard_x, "replay retains deterministic hazard placement")
	check_eq(scene.thrust, scene.THRUST_MAX, "thrust replay reset")
	check_eq(scene.integrity, 100.0, "integrity replay reset")
	check_eq(scene.first_run, false, "handoff replay enables chamber skip")

	scene.elapsed = 26.0
	Input.action_press("move_right")
	scene._physics_process(0.1)
	var x_at_handoff_start: float = scene.lateral_position
	scene.elapsed = 28.0
	scene._physics_process(0.1)
	var x_during_handoff: float = scene.lateral_position
	scene.elapsed = 30.0
	scene._physics_process(0.1)
	Input.action_release("move_right")
	check_eq(x_during_handoff > x_at_handoff_start, true, "steering gradually enters during handoff")
	check_eq(scene.lateral_position > x_during_handoff, true, "steering remains continuous at full control")
	scene._reset_run(true)

	Input.action_press("move_right")
	Input.action_press("correction")
	scene._thruster_cooldown = 1.0
	var start_x: float = scene.lateral_position
	scene._physics_process(0.1)
	Input.action_release("move_right")
	Input.action_release("correction")
	check_eq(scene.lateral_position > start_x, true, "steering input moves the suit")
	check_eq(scene.thrust < scene.THRUST_MAX, true, "correction consumes visible reserve")
	check_eq(scene._thruster_impulse > 0.0, true, "correction fires a tactile thruster pulse")
	check_eq(scene._thruster_core_material.emission_energy_multiplier > 1.5, true, "thruster cores brighten on correction")
	check_eq(scene._flight_friction(scene.TOUCHDOWN_TIME - 1.0) > scene._flight_friction(100.0), true, "atmospheric drag adds weight as the surface approaches")

	scene._reset_run(true)
	var physical_start: Vector3 = scene.operator.position
	Input.action_press("move_right")
	Input.action_press("move_up")
	for _frame in range(6):
		await physics_frame
	Input.action_release("move_right")
	Input.action_release("move_up")
	check_eq(scene.operator.position.x > physical_start.x, true, "physics body responds to steering over real physics frames")
	check_eq(scene.operator.position.y > physical_start.y, true, "physics body responds to vertical steering over real physics frames")
	check_eq(scene.operator.position.z < physical_start.z, true, "physics body advances through the descent")
	scene._reset_run(true)
	var vertical_start: float = scene.operator.position.y
	Input.action_press("move_down")
	scene._physics_process(0.1)
	Input.action_release("move_down")
	check_eq(scene.operator.position.y < vertical_start, true, "down input moves the suit down")
	scene._process(0.0)
	check_eq(absf(scene.get_node("Starfield").global_position.z - scene.operator.get_global_transform_interpolated().origin.z) < 0.001, true, "distant starfield remains framed around the high-speed descent")

	scene._reset_run(true)
	scene.lateral_velocity = 4.5
	for _frame in range(30):
		scene._update_operator_impulse(1.0 / 60.0)
	var movement_lean: float = scene._visual_rotation_offset.z
	scene.lateral_velocity = 0.0
	var spring_overshoot := false
	for _frame in range(90):
		scene._update_operator_impulse(1.0 / 60.0)
		spring_overshoot = spring_overshoot or scene._visual_rotation_offset.z > 0.0
	check_eq(movement_lean < 0.0, true, "suit visual leans into lateral acceleration")
	check_eq(spring_overshoot, true, "suit visual overshoots and settles after the input stops")
	check_eq((scene.operator.scale - Vector3.ONE).length() < 0.0001, true, "suit impulse leaves the physical collision body unchanged")

	scene.paused = true
	var first_hazard: Node3D = scene.get_node("Hazard")
	scene.elapsed = 35.0
	scene.operator.position = Vector3(scene.hazard_x, 0.0, scene._operator_z_for_time(scene.elapsed))
	var integrity_before_contact: float = scene.integrity
	await physics_frame
	await physics_frame
	check_eq(scene.integrity, integrity_before_contact, "hazard physics cannot register before its authored window")

	scene.elapsed = 39.0
	scene.operator.position = Vector3(scene.hazard_x, 0.0, first_hazard.position.z)
	await physics_frame
	await physics_frame
	check_eq(scene.integrity, integrity_before_contact - scene.HAZARD_DAMAGE, "one physical contact applies one bounded damage event")
	check_eq(scene.hazard_outcomes[0], "IMPACT", "hazard records its consequence")

	scene.operator.position.x = 6.0
	await physics_frame
	await physics_frame
	scene.operator.position.x = scene.hazard_x
	await physics_frame
	await physics_frame
	check_eq(scene.integrity, integrity_before_contact - scene.HAZARD_DAMAGE, "re-entering the same debris volume is debounced")

	var second_event: Dictionary = scene.HAZARD_EVENTS[1]
	var second_field: Node3D = scene.get_node("HazardEvent02")
	scene.elapsed = 65.0
	var integrity_before_second: float = scene.integrity
	scene.operator.position = Vector3(float(second_event["safe_x"]), 0.0, second_field.position.z)
	await physics_frame
	await physics_frame
	check_eq(scene.integrity, integrity_before_second, "horizontal escape lane stays outside the physical danger volume")
	scene.operator.position = Vector3(float(second_event["x"]), float(second_event["safe_y"]), second_field.position.z)
	await physics_frame
	await physics_frame
	check_eq(scene.integrity, integrity_before_second, "vertical escape clears the same threat without lateral dodge")
	scene.operator.position = Vector3(float(second_event["x"]), float(second_event["y"]), second_field.position.z)
	scene._collision_cooldown = 0.0
	await physics_frame
	await physics_frame
	check_eq(scene.integrity, integrity_before_second - scene.HAZARD_DAMAGE, "interceptor wreck makes a physical contact when both axes miss")
	check_eq(scene.hazard_outcomes[1], "IMPACT", "interceptor wreck records its own outcome")

	scene.operator.position = Vector3(scene.hazard_two_x, 0.0, scene.get_node("HazardTwo").position.z)
	scene.elapsed = 169.0
	integrity_before_contact = scene.integrity
	scene._collision_cooldown = 0.0
	await physics_frame
	await physics_frame
	check_eq(scene.integrity, integrity_before_contact - scene.HAZARD_DAMAGE, "later authored debris contact damages the suit once")
	check_eq(scene.hazard_outcomes[5], "IMPACT", "later hazard records its consequence")
	scene.paused = false
	scene.elapsed = 200.0
	scene.operator.position = Vector3(0.0, 0.0, scene._operator_z_for_time(scene.elapsed))
	scene.operator.reset_physics_interpolation()
	scene._update_camera(0.1)
	var camera_before_follow: float = scene.camera.global_position.z
	scene.operator.position.z -= 1.0
	scene.operator.reset_physics_interpolation()
	scene._update_camera(0.1)
	check_eq(scene.camera.global_position.z < camera_before_follow, true, "camera follows the descent after movement")

	scene.phase_name = "LANDING CORRIDOR"
	scene.elapsed = scene.CORRIDOR_START + 1.0
	scene.lateral_position = 0.0
	scene.integrity = 100.0
	Input.action_press("move_right")
	scene._physics_process(0.1)
	Input.action_release("move_right")
	check_eq(scene.corridor_choice, 1, "right input selects the hard corridor")
	check_eq(scene.lateral_position > 0.0, true, "corridor selection visibly moves the suit")

	scene.elapsed = scene.TOUCHDOWN_TIME + 1.0
	scene.lateral_position = -4.0
	scene.corridor_choice = -1
	scene._process(1.0)
	check_eq(scene.landing_outcome, "CLEAN", "clean corridor produces a clean landing")
	check_eq(scene.caption_label.text.contains("You opened the window"), true, "clean landing plays its squad aftermath")
	check_eq(scene._landing_impact_caption().contains("Clean touchdown"), true, "clean landing has a matching impact call")

	scene._reset_run(true)
	scene.integrity = 100.0
	scene.corridor_choice = 1
	scene.elapsed = scene.TOUCHDOWN_TIME + 1.0
	scene._process(1.0)
	check_eq(scene.landing_outcome, "HARD", "hard corridor produces a hard landing")
	check_eq(scene.caption_label.text.contains("bent the beacon"), true, "hard landing changes the aftermath line")
	check_eq(scene._landing_impact_caption().contains("Hard impact"), true, "hard landing has a matching impact call")
	scene.landing_outcome = "DAMAGED"
	check_eq(scene._landing_impact_caption().contains("Integrity is low"), true, "damaged landing gets a distinct impact call")
	scene.landing_outcome = "FAILED"
	check_eq(scene._landing_aftermath_caption().contains("lost the first push"), true, "failed landing gets a distinct aftermath")

	scene.release_audio.stop()
	scene.thruster_audio.stop()
	scene.impact_audio.stop()
	scene.breath_audio.stop()
	scene.heartbeat_audio.stop()
	scene.music_audio.stop()
	if not scene._radio_voice_id.is_empty():
		DisplayServer.tts_stop()
	scene.queue_free()
	await process_frame


func check_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, expected, actual])


func count_area_nodes(node: Node) -> int:
	var count := 1 if node is Area3D else 0
	for child in node.get_children():
		count += count_area_nodes(child)
	return count


func count_collision_objects(node: Node) -> int:
	var count := 1 if node is CollisionObject3D else 0
	for child in node.get_children():
		count += count_collision_objects(child)
	return count
