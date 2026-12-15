extends SceneTree
## Source is the game's vector mark. Export metadata lives outside the PCK.
const DIR := "res://assets/brand/"
const BG := '<rect width="512" height="512" fill="#fff4dc"/>'
const START := '<g id="chain"'
const SCALE := ' transform="translate(110 110) scale(0.5703125)"'
const MONO := '<g transform="rotate(-7 256 256)" fill="white"><path fill-rule="evenodd" d="M92 58h107q32 0 32 34v93q0 36-32 36H92q-31 0-31-36V92q0-34 31-34 M119 61h56v70l-28-16-28 16z M92 256h107q32 0 32 34v96q0 36-32 36H92q-31 0-31-36v-96q0-34 31-34 M119 259h56v70l-28-16-28 16z M294 186h120q46 0 46 47v145q0 48-46 48H294q-46 0-46-48V233q0-47 46-47 M323 190h62v84l-31-17-31 17z M295 291h21v33h-21z M388 291h21v33h-21z M321 329q32 36 64 0v24q-32 30-64 0z"/><circle cx="148" cy="240" r="32"/><circle cx="240" cy="339" r="32"/><path d="M279 89q78-5 92 54m-39-14 41 22 24-40" stroke="white" stroke-width="25" stroke-linecap="round" stroke-linejoin="round" fill="none"/></g>'
var failed := false


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var svg := FileAccess.get_file_as_string("res://assets/parcel.svg")
	var start := svg.left(svg.find(BG))
	var adaptive := svg.replace(BG, "").replace(START, START + SCALE)
	_png(svg, "ios-1024", 1024)
	_png(svg, "play-512", 512, true)
	_png(svg, "launcher", 192)
	_png(adaptive, "foreground", 432, true)
	_png(start + BG + "</svg>", "background", 432)
	_png(start + "<g" + SCALE + ">" + MONO + "</g></svg>", "monochrome", 432, true)
	for size in [32, 48, 64]:
		_png(svg, "small-%d" % size, size)
	quit(1 if failed else 0)


func _png(svg: String, title: String, size: int, alpha := false) -> void:
	var img := Image.new()
	if img.load_svg_from_string(svg, 4.0) != OK:
		failed = true
		return
	img.resize(size, size, Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGBA8 if alpha else Image.FORMAT_RGB8)
	if img.save_png(DIR + title + ".png") != OK:
		failed = true
