extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var shpreader = ShapeFileReader.new()
	shpreader.load("res://datasets/swissBOUNDARIES3D_1_5_TLM_KANTONSGEBIET.shp")
	for i in shpreader.records.size():
		var record = shpreader.records[i]
		record.dbg_dump()
