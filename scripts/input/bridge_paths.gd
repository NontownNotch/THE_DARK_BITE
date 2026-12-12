extends RefCounted
## Python and its WAV files must be real files outside the embedded PCK.


static func resolve(path: String) -> String:
	if OS.has_feature("editor") or not path.begins_with("res://"):
		return ProjectSettings.globalize_path(path)
	var folder := OS.get_executable_path().get_base_dir()
	var relative := path.trim_prefix("res://")
	var adjacent := folder.path_join(relative)
	if folder.get_file().to_lower() != "builds" or FileAccess.file_exists(adjacent):
		return adjacent
	var project := folder.get_base_dir()
	if FileAccess.file_exists(project.path_join("project.godot")):
		return project.path_join(relative)
	return adjacent
