extends SceneTree
## Offline decoding only: no player, audio bus, controller or hardware output.


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 4:
		push_error("Expected SOURCE TARGET OFFSET SECONDS")
		quit(1)
		return
	var source := args[0]
	var stream: AudioStream
	if source.get_extension().to_lower() == "ogg":
		stream = AudioStreamOggVorbis.load_from_file(source)
	elif source.get_extension().to_lower() == "mp3":
		var mp3 := AudioStreamMP3.new()
		mp3.data = FileAccess.get_file_as_bytes(source)
		stream = mp3
	else:
		push_error("Only Ogg/MP3 source recordings supported by this offline helper")
		quit(1)
		return
	if stream == null or FileAccess.file_exists(args[1]):
		push_error("Invalid source or target exists")
		quit(1)
		return
	stream.set("loop", false)
	var offset := maxf(0.0, args[2].to_float())
	var seconds := minf(clampf(args[3].to_float(), 0.02, 6.0), stream.get_length() - offset)
	if seconds <= 0:
		quit(1)
		return
	var playback := stream.instantiate_playback()
	if not playback.has_method("mix_audio"):
		push_error("Godot build lacks offline mix_audio")
		quit(1)
		return
	var rate := int(AudioServer.get_mix_rate())
	playback.start(offset)
	var frames: PackedVector2Array = playback.mix_audio(1.0, roundi(seconds * rate))
	playback.stop()
	var pcm := PackedByteArray()
	pcm.resize(frames.size() * 4)
	for i in range(frames.size()):
		pcm.encode_s16(i * 4, roundi(clampf(frames[i].x, -1, 1) * 32767))
		pcm.encode_s16(i * 4 + 2, roundi(clampf(frames[i].y, -1, 1) * 32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = true
	wav.mix_rate = rate
	wav.data = pcm
	var result := wav.save_to_wav(args[1])
	print(JSON.stringify({"rate": rate, "frames": frames.size(), "source": source, "exit": result}))
	quit(0 if result == OK and not frames.is_empty() else 1)
