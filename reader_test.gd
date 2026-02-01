extends Node2D



@export var size := Vector2(900, 600)

const putils = preload("res://polygon_utils.gd")


func scale_point(p, bbox, size):
	return Vector2(((p.x - bbox.position.x) / bbox.size.x) * size.x,
				600-(((p.y - bbox.position.y) / bbox.size.y) * size.y))


func _collect_polygons(record, shapereader):
	var polygons = []
		
	for poly in record.get_polygons():
			var p = PackedVector2Array()
			for point in poly:
				p.append(scale_point(Vector2(point.x, point.y), shapereader.bbox, size))
			polygons.append(p)
		
	for i in len(polygons):
		if len(polygons[i]) > 75:
			polygons[i] = putils.douglas_peucker(polygons[i], 0.1)

	return polygons

func _add_polygons(polygons):
	var i = 0
	for polygon in polygons:
		i+= 1
		var c = Color.from_hsv(1.0/64.0*i, 0.5+(32-i)*0.01, 0.5)
		var node = Polygon2D.new()
		node.polygon = polygon
		node.color = c
		add_child(node)
		"""
		var node = polygon_to_mesh_instance2d(polygon)
		if node != null:
			add_child(node)	
		"""
		"""
		var node = polyline_to_mesh_instance2d(polygon, 1)
		if node != null:
			add_child(node)
		"""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var shpreader = ShapeFileReader.new()	
	#shpreader.load("res://datasets/swissBOUNDARIES3D_1_5_TLM_KANTONSGEBIET.shp")
	shpreader.load("res://datasets/swissTLMRegio_Lake.shp")
	print(shpreader.bbox)	
	var polygons = []
	for i in shpreader.get_record_count():
		var record = shpreader.get_record(i)
		if record.type == 5 or record.type == 15:
			polygons.append_array(_collect_polygons(record, shpreader))
	
	_add_polygons(polygons)
	
	queue_redraw()

	
