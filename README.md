# serde-mojo

Blocked by:

- https://github.com/modular/modular/issues/5754
- https://github.com/modular/modular/issues/5720

Blocked on nested structs. There's no way to call deserialize on the field that implments Deserialize yet. Theoretically this seems like it should just work via the `field_type`, but it does not yet

## Issues

`__struct_field_ref` only takes a `comptime` index. As such, the deserialization is driven by the thing that implments `Deserialize` instead of by the `Deserializer`. This leads to awkward situations where the `Deserializer` has to deserialize the whole possible-object first, so that the struct can ask for specific fields. If the order could be guaranteed in the serialization format, this wouldn't be an issue. But, JSON exists.
