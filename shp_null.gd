## Represents a Null record (type 0) from a .shp file
class_name ShapeFileNull

extends ShapeFileRecord

func _init():
	# Null
	type = 0

## Reads PolygonZ record contents froma shape file (.shp) stream
func read_from_file(_f : FileAccess, _bytes_to_read : int):
	return

func dbg_dump():
	print("Null Record")
	print("   Type: ", type)
	print("   Record #", record_number)
	print("   Data size", content_length)
