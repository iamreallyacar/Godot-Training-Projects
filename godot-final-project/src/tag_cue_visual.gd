class_name TagCueVisual
extends RefCounted

enum CueKind {
	NONE,
	FLAME_FLICKER,
	DROPLETS,
	ICE_BORDER,
	DRIPS,
	GLOBS,
	SPARKLES,
	STONE_OVERLAY,
}

var tag: StringName = &""
var kind: CueKind = CueKind.NONE
var color: Color = Color.TRANSPARENT
var label: String = ""
