extends Node
"""
(c) 2026 by Pascal Schuppli. This code is released under the MIT license.

Read geometry data stored in .shp (Shape) files. Note: Not all types are
implemented.

Working types: 0 (Null), 1 (Point), 3 (Polyline), 5 (Polygon), 15 (PolygonZ)

(c) 2026 by Pascal Schuppli

This code is released under the MIT license.
"""
class_name ShapeFileReader

var version := 0
var type:= -1

## The bounding box for all the shapes in this shape file
var bbox : Rect2

## The records in this shape file
var records = []

var min_Z 
var max_Z



func _init():
	pass

## Load data from shape file
func load(filename):	
	var f = FileAccess.open(filename, FileAccess.READ)	
	var length = _read_file_header(f)
		
	var bytes_left = length - 100  # 100 is the header size in bytes
	while bytes_left > 0:
		var record = _read_record(f)
		bytes_left -= (8+record.content_length)
		records.append(record)
	if f.get_position() != length:
		print_debug("Warning: Did not read entire file!")
		print_debug("Last read position:", f.get_position())


func _read_file_header(f: FileAccess) -> int:
	var magic = _read_big_endian_int32(f)
	assert(magic==9994, "Wrong magic number for shapefile (should be 9994)")
	for i in 5:
		f.get_32()
	var length = _read_big_endian_int32(f)*2	
	version = f.get_32()
	assert(version==1000, "We only read version 1000, but this is {}".format([version]))
	type = f.get_32()
	var mbr = []
	for i in 4:
		mbr.append(f.get_double())
	bbox = Rect2(mbr[0], mbr[1], mbr[2]-mbr[0], mbr[3]-mbr[1])
	min_Z = f.get_double()
	max_Z = f.get_double()
	var min_m = f.get_double()
	var max_m = f.get_double()
	return length


## Get the number of records in this shape file
func get_record_count() -> int:
	return records.size()

## Get a specific record from this shape file
func get_record(nr : int) -> ShapeFileRecord:
	assert(nr >= 0, "parameter nr must be >= 0")
	assert(nr < records.size(), "parameter nr must be < {}".format([records.size()]))
	return records[nr]	

	
func _read_big_endian_int32(f):
	var rn1 = f.get_8()
	var rn2 = f.get_8()
	var rn3 = f.get_8()
	var rn4 = f.get_8()
	return (rn1 << 24) + (rn2 << 16) + (rn3 << 8) + rn4

	
func _read_record(f : FileAccess):
	var record_nr = _read_big_endian_int32(f)
	var content_length =_read_big_endian_int32(f)*2
	# type info is the first 4 bytes of the record's content
	var record_type = f.get_32()	
	var record
	if record_type == 0:
		record = ShapeFileNull.new()
	elif record_type == 1:
		record = ShapeFilePoint.new()
	elif record_type == 3:
		record = ShapeFilePolyline.new()
	elif record_type == 5:
		record = ShapeFilePolygon.new()
	elif record_type == 15:
		record = ShapeFilePolygonZ.new()
	else:
		record = ShapeFileRecord.new()
	
	record.type = record_type
	record.record_number = record_nr
	record.content_length = content_length
	record.read_from_file(f, content_length-4)
	return record
	
