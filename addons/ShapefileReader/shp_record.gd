extends Resource

class_name ShapeFileRecord

## record number
var record_number: int
## length of the content (including the 4 bytes for the integer storing the type)
var content_length: int
## The type of the record. This is actually part of the record's contents in the shape file
var type: int

func read_from_file(f: FileAccess, bytes_to_read: int):
	print_debug("unknown type ", type, " for record #", record_number)
	# jump over unknown data
	f.seek(f.get_position() + bytes_to_read)

func dbg_dump():
	print("Unsupported data type:")
	print("   Type: ", type)
	print("   Record #", record_number)
	print("   Data size", content_length)
