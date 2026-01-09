from serde_mojo import Serialize, Deserialize, Deserializer
from serde_mojo.deserializer import FieldId
from emberjson import JSON, parse, Value


from reflection import (
    struct_field_count,
    struct_field_type_by_name,
    struct_field_names,
    struct_field_types,
    get_type_name,
)
from sys.intrinsics import _type_is_eq


@fieldwise_init
struct JsonDeserializer[root_origin: ImmutOrigin](Deserializer, Movable):
    var root: Pointer[JSON, Self.root_origin]

    comptime GenericField = Value

    fn __init__(out self, ref [Self.root_origin]json: JSON):
        self.root = Pointer(to=json)

    fn deserialize_scalar[
        dtype: DType
    ](mut self, field_id: FieldId) raises -> Scalar[dtype]:
        var field = self.root[][field_id.name].copy()
        if dtype.is_floating_point():
            return Scalar[dtype](field.float())
        elif dtype == DType.bool:
            return Scalar[dtype](field.bool())
        elif dtype.is_signed():
            return Scalar[dtype](field.int())
        else:
            # TODO: add more checks
            return Scalar[dtype](field.uint())

    fn deserialize_string(mut self, field_id: FieldId) raises -> String:
        var field = self.get_field(field_id)
        return field.string()

    fn get_field(mut self, field_id: FieldId) raises -> Self.GenericField:
        var ret = self.root[][field_id.name].copy()
        return ret^

    fn begin_struct(mut self, name: String, field_count: Int) raises:
        ...

    fn begin_field(mut self, name: String, index: Int) raises:
        ...

    fn end_field(mut self, index: Int, is_last: Bool) raises:
        ...

    fn end_struct(mut self) raises:
        ...


fn from_string[D: Deserialize](value: String) raises -> D:
    var json = parse(value)
    var deserializer = JsonDeserializer(json)
    return D.deserialize(deserializer)


# trait Hello:
#     fn hi(read self):
#         print("hi from default")


# __extension JSON(Serializer):

#     # I need to call

#     comptime names = struct_field_names[Self]()
#     comptime types = struct_field_types[Self]()

#     fn serialize[S: Serializer](self, mut serializer: S) raises -> None:
