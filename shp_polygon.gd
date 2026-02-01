## Represents a PolygonZ record (type 15) from a .shp file
class_name ShapeFilePolygon

extends ShapeFileRecord

var bbox 
var parts_idx
var num_points
var rings : Array[PackedVector2Array]

func _init():
	# Polygon
	type = 5

func get_ring_idx(ringnr):
	if ringnr < parts_idx.size():
		return parts_idx[ringnr]
	else:
		return num_points


## Reads PolygonZ record contents froma shape file (.shp) stream
func read_from_file(f : FileAccess, _bytes_to_read : int):
	bbox = []
	for i in 4:
		bbox.append(f.get_double())
	var num_parts = f.get_32()
	num_points = f.get_32()
	parts_idx = []
	rings = []
	for i in num_parts:
		parts_idx.append(f.get_32())	
	var cur_ring = PackedVector2Array()
	var j = 0
	var next_ring_idx = get_ring_idx(j+1)
	for i in num_points:
		if i == next_ring_idx:
			rings.append(cur_ring)
			cur_ring = PackedVector2Array()
			j += 1
			next_ring_idx = get_ring_idx(j+1)
		# Note: We implicitley convert a double to a float here
		cur_ring.append(Vector2(f.get_double(), f.get_double()))
	rings.append(cur_ring)
	

## Returns all the polygons defined in this record
func get_polygons() -> Array[PackedVector2Array]:
	return rings
	


func dbg_dump():
	print("PolygonZ:")
	print("    bbox:", bbox)
	print("   rings:", rings.size())
	print("  points:", num_points)
	
