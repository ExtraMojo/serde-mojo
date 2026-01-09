trait Serializer:
    """Formats implement this."""

    fn begin_struct(mut self, name: String, field_count: Int) raises:
        ...

    fn begin_field(mut self, name: String, index: Int) raises:
        ...

    fn end_field(mut self, index: Int, is_last: Bool) raises:
        ...

    fn end_struct(mut self) raises:
        ...

    fn serialize_scalar[dtype: DType](mut self, value: Scalar[dtype]) raises:
        ...

    fn serialize_string(mut self, read value: String) raises:
        ...
