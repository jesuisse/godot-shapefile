
## Represents a Polyline record (type 3) from a .shp file
class_name ShapeFilePolyline

extends ShapeFileRecord

var bbox 
var parts_idx
var num_points
var parts : Array[PackedVector2Array]


func get_part_idx(partnr):
	if partnr < parts_idx.size():
		return parts_idx[partnr]
	else:
		return num_points


## Reads Polyline record contents froma shape file (.shp) stream
func read_from_file(f : FileAccess, _bytes_to_read : int):
	bbox = []
	for i in 4:
		bbox.append(f.get_double())
	var num_parts = f.get_32()
	num_points = f.get_32()
	parts_idx = []
	parts = []
	for i in num_parts:
		parts_idx.append(f.get_32())	
	var cur_part = PackedVector2Array()
	var j = 0
	var next_part_idx = get_part_idx(j+1)
	for i in num_points:
		if i == next_part_idx:
			parts.append(cur_part)
			cur_part = PackedVector2Array()
			j += 1
			next_part_idx = get_part_idx(j+1)
		# Note: We implicitley convert a double to a float here
		cur_part.append(Vector2(f.get_double(), f.get_double()))
	parts.append(cur_part)
	

## Returns all the polygons defined in this record
func get_polylines() -> Array[PackedVector2Array]:
	return parts
	


func dbg_dump():
	print("Polyline:")
	print("    bbox:", bbox)
	print("   parts:", parts.size())
	print("  points:", num_points)
