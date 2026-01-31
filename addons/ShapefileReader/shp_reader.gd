extends Node
"""
(c) 2026 by Pascal Schuppli. This code is released under the MIT license.

Read geometry data stored in .shp (Shape) files. Note: Not all types are
implemented.

Working types: 15 (PolygonZ)

(c) 2026 by Pascal Schuppli

This code is released under the MIT license.
"""
class_name ShapeFileReader

var version := 0
var type:= -1
var mbr 

var records = []


func _init():
	pass

func load(filename):
	
	var f = FileAccess.open(filename, FileAccess.READ)
	
	var magic = read_big_endian_int32(f)
	assert(magic==9994, "Wrong magic number for shapefile (should be 9994)")
	for i in 5:
		f.get_32()
	var length = read_big_endian_int32(f)*2
	version = f.get_32()
	assert(version==1000, "We only read version 1000, but this is {}".format(version))
	type = f.get_32()
	mbr = []
	for i in 4:
		mbr.append(f.get_double())
	var min_z = f.get_double()
	var max_z = f.get_double()
	var min_m = f.get_double()
	var max_m = f.get_double()
	
	print("Length:", length)
	print(type)
	print(mbr)
	
	var bytes_left = length - 100  # 100 is the header size in bytes
	while bytes_left > 0:
		var record = read_record(f)
		if not record:
			print("Unread bytes: ", bytes_left)
			break
		bytes_left -= (8+record.content_length)
		records.append(record)
	
func read_big_endian_int32(f):
	var rn1 = f.get_8()
	var rn2 = f.get_8()
	var rn3 = f.get_8()
	var rn4 = f.get_8()
	return (rn1 << 24) + (rn2 << 16) + (rn3 << 8) + rn4
	
func read_record(f : FileAccess):
	var record_nr = read_big_endian_int32(f)
	var content_length = read_big_endian_int32(f)*2
	# type info is the first 4 bytes of the record's content
	var record_type = f.get_32()
	print("Record nr:", record_nr)
	print("Content Length:", content_length)	
	print("Type:", record_type)
	if record_type == 15:
		var record = ShapeFilePolygonZ.new()
		record.content_length = content_length
		record.read(f, content_length-4)
		return record
	else:
		print("Unknown type")
		return null
	
