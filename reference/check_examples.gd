extends SceneTree
## The acceptance test (mpn-move-list.md §11, the implementation guide's
## "Acceptance" 1 and 2): every example record must be valid, each one with
## a .txt beside it must render to that .txt byte for byte, and every record
## in mpn-examples/invalid/ must be refused. Since 18 December 2026 every
## example must also pass the strict validator (mpn_validator.gd), and every
## invalid one must fail it. Prints one line per record and
## exits 0 when all of them do as they should, 1 otherwise.
##
##   godot --headless --path reference --import
##   godot --headless --path reference -s check_examples.gd


func _initialize() -> void:
	var examples := ProjectSettings.globalize_path("res://").path_join("../mpn-examples").simplify_path()
	var failed := 0
	var checked := 0
	for name in DirAccess.get_files_at(examples):
		if not name.ends_with(".mpn"):
			continue
		var expected_path := examples.path_join(name.get_basename() + ".txt")
		var bytes := FileAccess.get_file_as_bytes(examples.path_join(name))
		var document := MpnCodec.parse_bytes(bytes)
		if String(document.get("error", "")) != "":
			print("FAIL %s: not a valid record (%s)" % [name, document["error"]])
			failed += 1
			continue
		var strict := MpnValidator.validate_bytes(bytes)
		if not bool(strict["ok"]):
			var first: Dictionary = (strict["problems"] as Array)[0] if not (strict["problems"] as Array).is_empty() else {}
			print("FAIL %s: refused by the strict validator (line %s: %s)" % [name, first.get("line", "?"), first.get("reason", "")])
			failed += 1
			continue
		if not FileAccess.file_exists(expected_path):
			print("ok   %s: a valid %s record (no move list to compare)" % [name, document["version"]])
			continue
		checked += 1
		var got := MpnMoveList.text(document)
		var want := FileAccess.get_file_as_string(expected_path)
		if got == want:
			print("ok   %s: the move list matches %s byte for byte" % [name, expected_path.get_file()])
		else:
			failed += 1
			print("FAIL %s: the move list differs from %s" % [name, expected_path.get_file()])
	var invalid := examples.path_join("invalid")
	var refused := 0
	for name in DirAccess.get_files_at(invalid):
		if not name.ends_with(".mpn"):
			continue
		var bytes := FileAccess.get_file_as_bytes(invalid.path_join(name))
		var document := MpnCodec.parse_bytes(bytes)
		if bool(MpnValidator.validate_bytes(bytes)["ok"]):
			failed += 1
			print("FAIL invalid/%s: the strict validator accepts it, but it is broken" % name)
			continue
		if String(document.get("error", "")) == "":
			failed += 1
			print("FAIL invalid/%s: accepted, but it is broken" % name)
		else:
			refused += 1
			print("ok   invalid/%s: refused (%s)" % [name, document["error"]])
	print("%d move list(s) compared, %d broken record(s) refused, %d failure(s)" % [checked, refused, failed])
	quit(1 if failed > 0 or checked == 0 or refused == 0 else 0)
