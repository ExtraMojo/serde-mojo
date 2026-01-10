from reflection import (
    struct_field_count,
    struct_field_type_by_name,
    struct_field_names,
    struct_field_types,
    get_type_name,
)
from sys.intrinsics import _type_is_eq

from serde_mojo import Serializer


trait Serialize:
    """Types that can be serialized implement this."""

    comptime names = struct_field_names[Self]()
    comptime types = struct_field_types[Self]()

    fn serialize[S: Serializer](self, mut serializer: S) raises -> None:
        serializer.begin_struct(get_type_name[Self](), len(Self.names))

        @parameter
        for i in range(0, len(Self.names)):
            comptime field_name = Self.names[i]
            comptime field_type = Self.types[i]
            serializer.begin_field(field_name, i)

            var field = UnsafePointer(to=__struct_field_ref(i, self))
            print("Serialzing ", get_type_name[field_type]())

            @parameter
            if get_type_name[field_type]() == get_type_name[Int8]():
                serializer.serialize_scalar[DType.int8](field.bitcast[Int8]()[])
            elif get_type_name[field_type]() == get_type_name[Int16]():
                serializer.serialize_scalar[DType.int16](
                    field.bitcast[Int16]()[]
                )
            elif get_type_name[field_type]() == get_type_name[Int32]():
                serializer.serialize_scalar[DType.int32](
                    field.bitcast[Int32]()[]
                )
            elif get_type_name[field_type]() == get_type_name[Int64]():
                serializer.serialize_scalar[DType.int64](
                    field.bitcast[Int64]()[]
                )
            elif get_type_name[field_type]() == get_type_name[Int]():
                serializer.serialize_scalar[DType.int64](
                    field.bitcast[Int64]()[]
                )
            elif get_type_name[field_type]() == get_type_name[UInt8]():
                serializer.serialize_scalar[DType.uint8](
                    field.bitcast[UInt8]()[]
                )
            elif get_type_name[field_type]() == get_type_name[UInt16]():
                serializer.serialize_scalar[DType.uint16](
                    field.bitcast[UInt16]()[]
                )
            elif get_type_name[field_type]() == get_type_name[UInt32]():
                serializer.serialize_scalar[DType.uint32](
                    field.bitcast[UInt32]()[]
                )
            elif get_type_name[field_type]() == get_type_name[UInt64]():
                serializer.serialize_scalar[DType.uint64](
                    field.bitcast[UInt64]()[]
                )
            elif get_type_name[field_type]() == get_type_name[UInt]():
                serializer.serialize_scalar[DType.uint64](
                    field.bitcast[UInt64]()[]
                )
            elif get_type_name[field_type]() == get_type_name[Float32]():
                serializer.serialize_scalar[DType.float32](
                    field.bitcast[Float32]()[]
                )
            elif get_type_name[field_type]() == get_type_name[Float64]():
                serializer.serialize_scalar[DType.float64](
                    field.bitcast[Float64]()[]
                )
            elif get_type_name[field_type]() == get_type_name[Bool]():
                serializer.serialize_scalar[DType.bool](field.bitcast[Bool]()[])
            elif get_type_name[field_type]() == get_type_name[String]():
                serializer.serialize_string(field.bitcast[String]()[])
            # TODO: support dict-like type
            # TODO: support Sequence type
            # TODO: support nested struct
            else:
                raise Error("Unsupported type: " + get_type_name[field_type]())
            serializer.end_field(i, len(Self.names) - 1 == i)
        serializer.end_struct()
