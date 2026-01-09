from reflection import (
    struct_field_count,
    struct_field_type_by_name,
    struct_field_names,
    struct_field_types,
    get_type_name,
)
from sys.intrinsics import _type_is_eq

from serde_mojo import Deserializer
from serde_mojo.deserializer import FieldId


trait Deserialize(Defaultable, Movable):
    """Types that can be deserialized implement this."""

    comptime field_count = struct_field_count[Self]()
    comptime field_names = struct_field_names[Self]()
    comptime field_types = struct_field_types[Self]()

    @staticmethod
    fn deserialize[D: Deserializer](mut deserializer: D) raises -> Self:
        var ret = Self()

        deserializer.begin_struct(get_type_name[Self](), Self.field_count)

        @parameter
        for i in range(0, Self.field_count):
            comptime field_name = Self.field_names[i]
            comptime field_type = Self.field_types[i]
            comptime field_id = FieldId(field_name, i)
            deserializer.begin_field(field_name, i)

            # Since __struct_field_ref must take a comptime index
            # we have this not-ideal inversion of control where we have to ask the deserializer
            # for a given field instead of being handed one back.
            var field = UnsafePointer(to=__struct_field_ref(i, ret))
            print("Deserializing ", get_type_name[field_type]())

            # var value = deserializer.get_field(field_id)

            @parameter
            if get_type_name[field_type]() == get_type_name[Int8]():
                field.bitcast[Int8]()[] = deserializer.deserialize_scalar[
                    DType.int8
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[Int16]():
                field.bitcast[Int16]()[] = deserializer.deserialize_scalar[
                    DType.int16
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[Int32]():
                field.bitcast[Int32]()[] = deserializer.deserialize_scalar[
                    DType.int32
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[Int64]():
                field.bitcast[Int64]()[] = deserializer.deserialize_scalar[
                    DType.int64
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[Int]():
                field.bitcast[Int]()[] = Int(
                    deserializer.deserialize_scalar[DType.int64](field_id)
                )
            elif get_type_name[field_type]() == get_type_name[UInt8]():
                field.bitcast[UInt8]()[] = deserializer.deserialize_scalar[
                    DType.uint8
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[UInt16]():
                field.bitcast[UInt16]()[] = deserializer.deserialize_scalar[
                    DType.uint16
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[UInt32]():
                field.bitcast[UInt32]()[] = deserializer.deserialize_scalar[
                    DType.uint32
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[UInt64]():
                field.bitcast[UInt64]()[] = deserializer.deserialize_scalar[
                    DType.uint64
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[UInt]():
                field.bitcast[UInt]()[] = UInt(
                    deserializer.deserialize_scalar[DType.uint64](field_id)
                )
            elif get_type_name[field_type]() == get_type_name[Float32]():
                field.bitcast[Float32]()[] = deserializer.deserialize_scalar[
                    DType.float32
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[Float64]():
                field.bitcast[Float64]()[] = deserializer.deserialize_scalar[
                    DType.float64
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[Bool]():
                field.bitcast[Bool]()[] = deserializer.deserialize_scalar[
                    DType.bool
                ](field_id)
            elif get_type_name[field_type]() == get_type_name[String]():
                field.bitcast[String]()[] = deserializer.deserialize_string(
                    field_id
                )
            elif conforms_to(
                field_type, Deserialize
            ):  # Deserialize enforces Defaultable as well
                comptime t = struct_field_type_by_name[Self, "job"]()
                var x: t.T = {}

                # ref r = __struct_field_ref(i, ret)
                # print("hi")
                # var d = trait_downcast[Deserialize](r)
                # var result = UnsafePointer(to=d.deserialize(deserializer))
                # print(result)

                # Feels sketchy / wrong
                field.bitcast[field_type]()[] = x.deserialize(deserializer)
            # TODO: support dict-like type
            # TODO: support Sequence type
            # TODO: support nested struct
            else:
                raise Error("Unknown type: " + get_type_name[field_type]())
            deserializer.end_field(i, i == Self.field_count - 1)
        deserializer.end_struct()

        return ret^


struct Point:
    var x: Int
    var y: Float64


fn example():
    # Get the type of field "x"
    comptime x_type = struct_field_type_by_name_static[Point, "x"]()
    # x_type.T is Int
    var value: x_type.T = 42


@register_passable("trivial")
struct ReflectedType[T: __mlir_type.`!kgen.type`]:
    @always_inline("nodebug")
    fn __init__(out self):
        """Create a ReflectedType instance."""
        pass


fn struct_field_type_by_name_static[
    StructT: AnyType,
    name: StaticString,
]() -> ReflectedType[
    __mlir_attr[
        `#kgen.struct_field_type_by_name<`,
        StructT,
        `, `,
        name,
        `> : !kgen.type`,
    ]
]:
    return {}
