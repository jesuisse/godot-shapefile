## Represents a Point record (type 1) from a .shp file
class_name ShapeFilePoint

extends ShapeFileRecord

var point : Vector2

## Reads PolygonZ record contents froma shape file (.shp) stream
func read_from_file(f : FileAccess, _bytes_to_read : int):
	point = Vector2(f.get_double(), f.get_double())


func dbg_dump():
	print("Point:")
	print("    (x,y):", point.x, " ", point.y)
