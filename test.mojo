from reflection import struct_field_type_by_name


struct Point:
    var x: Int
    var y: Float64


fn example():
    # Get the type of field "x"
    comptime x_type = struct_field_type_by_name[Point, "x"]()
    # x_type.T is Int
    var value: x_type.T = 42
