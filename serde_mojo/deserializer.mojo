@fieldwise_init
struct FieldId(ImplicitlyCopyable):
    var name: String
    var index: Int


trait OwnedDeserializer:
    """Formats implement this."""

    comptime GenericField: Movable

    fn deserialize_scalar[
        dtype: DType
    ](mut self, field_id: FieldId) raises -> Scalar[dtype]:
        ...

    fn deserialize_string(mut self, field_id: FieldId) raises -> String:
        ...

    fn get_field(mut self, field_id: FieldId) raises -> Self.GenericField:
        ...

    fn begin_struct(mut self, name: String, field_count: Int) raises:
        ...

    fn begin_field(mut self, name: String, index: Int) raises:
        ...

    fn end_field(mut self, index: Int, is_last: Bool) raises:
        ...

    fn end_struct(mut self) raises:
        ...
