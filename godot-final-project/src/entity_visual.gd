class_name EntityVisual
extends RefCounted

enum Shape {
	ROUNDED_SQUARE,
	CIRCLE,
	SQUARE,
	OVAL,
	TRIANGLE,
	DIAMOND,
	TRAPEZOID,
	HEXAGON,
	VERTICAL_BAR,
	WIDE_RECTANGLE,
	CLUSTER,
	NEUTRAL,
}

var shape: Shape = Shape.NEUTRAL
var color: Color = Color(0.8, 0.8, 0.85)
