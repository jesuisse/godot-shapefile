## Represents a PolygonZ record (type 15) from a .shp file
class_name ShapeFilePolygonZ

extends ShapeFileRecord

var bbox 
var parts_idx
var points : PackedVector3Array
var m : PackedFloat64Array
var zmin : float
var zmax: float
var mmin: float
var mmax: float


func _init():
	# PolygonZ 
	type = 15

## Reads PolygonZ record contents froma shape file (.shp) stream
func read(f : FileAccess, bytes_to_read : int):
	bbox = []
	for i in 4:
		bbox.append(f.get_double())
	var num_parts = f.get_32()
	var num_points = f.get_32()
	parts_idx = []
	for i in num_parts:
		parts_idx.append(f.get_32())
	points = PackedVector3Array()
	for i in num_points:
		# Note: We implicitley convert a double to a float here
		points.append(Vector3(f.get_double(), f.get_double(), 0))
	bytes_to_read -= 40 + num_parts * 4 + num_points * 16
	if bytes_to_read >= 16:
		zmin = f.get_double()
		zmax = f.get_double()		
		if bytes_to_read >= 16+16*num_points:
			for i in num_points:
				points[i].z = f.get_double()
	else:
		return
	bytes_to_read -= 16 + num_points * 16
	print("Bytes left ", bytes_to_read)
	m = PackedFloat64Array()
	if bytes_to_read >= 16:
		mmin = f.get_double()
		mmax = f.get_double()
		if bytes_to_read == 16+8*num_points:
			for i in num_points:
				m.append(f.get_double())

func dbg_dump():
	print("PolygonZ:")
	print("    bbox:", bbox)
	print("   parts:", parts_idx.size())
	print("  points:", points.size())
	
