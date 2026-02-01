## Represents a PolygonZ record (type 15) from a .shp file
class_name ShapeFilePolygonZ

extends ShapeFileRecord

var bbox 
var parts_idx
var num_points
var rings : Array[PackedVector3Array]
var m : PackedFloat64Array
var zmin : float
var zmax: float
var mmin: float
var mmax: float

func _init():
	# PolygonZ 
	type = 15

func get_ring_idx(ringnr):
	if ringnr < parts_idx.size():
		return parts_idx[ringnr]
	else:
		return num_points


## Reads PolygonZ record contents froma shape file (.shp) stream
func read_from_file(f : FileAccess, bytes_to_read : int):
	bbox = []
	for i in 4:
		bbox.append(f.get_double())
	var num_parts = f.get_32()
	num_points = f.get_32()
	parts_idx = []
	rings = []
	for i in num_parts:
		parts_idx.append(f.get_32())	
	var cur_ring = PackedVector3Array()
	var j = 0
	var next_ring_idx = get_ring_idx(j+1)
	for i in num_points:
		if i == next_ring_idx:
			rings.append(cur_ring)
			cur_ring = PackedVector3Array()
			j += 1
			next_ring_idx = get_ring_idx(j+1)
		# Note: We implicitley convert a double to a float here
		cur_ring.append(Vector3(f.get_double(), f.get_double(), 0))
	rings.append(cur_ring)
	
	bytes_to_read -= 40 + num_parts * 4 + num_points * 16	
	if bytes_to_read < 16:
		return
	zmin = f.get_double()
	zmax = f.get_double()
	
	if bytes_to_read < 16+8*num_points:
		return
		
	j = 0
	next_ring_idx = get_ring_idx(j+1)
	var x = 0
	for i in num_points:
		if i == next_ring_idx:
			j += 1
			x = 0
			next_ring_idx = get_ring_idx(j+1)
		rings[j][x].z = f.get_double()
		x += 1				
	
	bytes_to_read -= 16 + num_points * 8
		
	m = PackedFloat64Array()
	if bytes_to_read >= 16:
		mmin = f.get_double()
		mmax = f.get_double()
		if bytes_to_read == 16+8*num_points:			
			for i in num_points:
				m.append(f.get_double())

## Returns all the polygons defined in this record
func get_polygons() -> Array[PackedVector3Array]:
	return rings
	


func dbg_dump():
	print("PolygonZ:")
	print("    bbox:", bbox)
	print("   rings:", rings.size())
	print("  points:", num_points)
	
