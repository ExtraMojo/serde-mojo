from extramojo.io.buffered import BufferedReader, BufferedWriter
from extramojo.bstr.bstr import SplitIterator, SplitIteratorPos, StartEnd

from serde_mojo import Deserialize, Deserializer
from serde_mojo.deserializer import FieldId

# TODO: support for:
# no-header read as sequence just in same order as struct
# header, use the header to determin which field is which, force something like a map type / sequecne type
# add a List type, [value : value : value]
# add a Map type, {name => value : name => value}
# add a struct type: StructName { name => value : name => value}


struct DelimReader[
    RowType: Deserialize & Movable & Defaultable & ImplicitlyDestructible
](Deserializer, Movable):
    """Read delimited data that is delimited by a single bytes.

    The `RowType` must implement `FromBytes` which is passed an iterator over the split up line.
    """

    var field_storage: InlineArray[StartEnd, Self.RowType.field_count]

    var delim: UInt8
    var reader: BufferedReader
    var buffer: List[UInt8]
    var len: Int
    var has_header: Bool
    var header_values: Optional[List[String]]
    var struct_field_to_header_index_map: Optional[Dict[String, Int]]
    var line_number: Int
    var col_number: Int
    var buffer_pos: Int

    fn __init__(
        out self,
        var reader: BufferedReader,
        *,
        delim: UInt8,
        has_header: Bool,
    ) raises:
        self.field_storage = InlineArray[StartEnd, Self.RowType.field_count](
            fill=StartEnd()
        )
        self.delim = delim
        self.reader = reader^
        self.buffer = List[UInt8]()
        self.len = 1
        self.has_header = has_header
        self.header_values = None
        self.struct_field_to_header_index_map = None
        self.line_number = 0
        self.col_number = 0
        self.buffer_pos = 0
        if self.has_header:
            self._skip_header()

    fn __moveinit__(out self, deinit existing: Self):
        self.field_storage = existing.field_storage^
        self.delim = existing.delim
        self.reader = existing.reader^
        self.buffer = existing.buffer^
        self.len = existing.len
        self.has_header = existing.has_header
        self.header_values = existing.header_values^
        self.line_number = existing.line_number
        self.col_number = existing.col_number
        self.buffer_pos = existing.buffer_pos
        self.struct_field_to_header_index_map = (
            existing.struct_field_to_header_index_map^
        )

    fn __len__(read self) -> Int:
        return self.len

    fn __iter__(var self) -> Self:
        return self^

    fn _skip_header(mut self) raises:
        self.buffer.clear()
        var bytes_read = self.reader.read_until(self.buffer, UInt(ord("\n")))
        self.line_number += 1

        if bytes_read == 0:
            self.len = 0
            raise Error("No header found")

        var header_values = List[String]()
        for header in SplitIterator(self.buffer, self.delim):
            header_values.append(String(StringSlice(unsafe_from_utf8=header)))
        self.header_values = Optional(header_values^)
        self.struct_field_to_header_index_map = Optional(
            {
                String(Self.RowType.field_names[i]): i
                for i in range(Self.RowType.field_count)
            }
        )

        if len(self.header_values.value()) != Self.RowType.field_count:
            # TODO: improve message
            raise Error("Found headers to not match RowType fields.")
        for i in range(len(self.header_values.value())):
            self.struct_field_to_header_index_map.value()[
                self.header_values.value()[i]
            ] = i

    fn __next__(mut self) raises StopIteration -> Self.RowType:
        self.buffer.clear()
        # TODO: somehow clear field storage?

        var bytes_read = 0
        try:
            bytes_read = self.reader.read_until(self.buffer, UInt(ord("\n")))
            self.line_number += 1
            self.col_number = 0
            self.buffer_pos = 0
            var tmp = String()
            tmp.write_bytes(self.buffer)
        except e:
            print("Come back and fix this." + String(e))
            raise StopIteration()

        if bytes_read == 0:
            self.len = 0
            raise StopIteration()

        try:
            return Self.RowType.deserialize(self)
        except e:
            print("Come back and fix this" + String(e))
            raise StopIteration()

    @staticmethod
    fn str_to_bool(x: StringSlice) raises -> Bool:
        if x == "True" or x == "true" or x == "T" or x == "t" or x == "1":
            return True
        elif x == "False" or x == "false" or x == "F" or x == "f" or x == "0":
            return False
        raise Error("Can't determine boolishness: " + x)

    fn begin_struct(mut self, name: String, field_count: Int) raises:
        if self.header_values:
            # Store fields in struct-field order in the storage
            for index, pos in enumerate(
                SplitIteratorPos(self.buffer, split_on=self.delim)
            ):
                ref header = self.header_values.value()[index]
                var field_idx = self.struct_field_to_header_index_map.value()[
                    header
                ]
                self.field_storage[field_idx] = pos
        else:
            # Assume order matches field ordering
            for index, pos in enumerate(
                SplitIteratorPos(self.buffer, split_on=self.delim)
            ):
                self.field_storage[index] = pos

        return

    fn begin_field(mut self, name: String, index: Int) raises:
        return

    fn end_field(mut self, index: Int, is_last: Bool) raises:
        return

    fn end_struct(mut self) raises:
        return

    fn deserialize_scalar[
        dtype: DType
    ](mut self, field_id: FieldId) raises -> Scalar[dtype]:
        var value = self.get_field(field_id)

        @parameter
        if dtype.is_floating_point():
            return Scalar[dtype](atof(StringSlice(unsafe_from_utf8=value)))
        elif dtype.is_integral():
            return Scalar[dtype](atol(StringSlice(unsafe_from_utf8=value)))
        elif dtype == DType.bool:
            return Scalar[dtype](
                Self.str_to_bool(StringSlice(unsafe_from_utf8=value))
            )
        else:
            raise Error("Unparsable dtype?")

    fn deserialize_string[
        origin: MutOrigin
    ](ref [origin]self, field_id: FieldId) raises -> StringSlice[origin]:
        var value = self.get_field(field_id)
        return rebind[StringSlice[origin]](StringSlice(unsafe_from_utf8=value))

    fn get_field[
        origin: MutOrigin,
    ](ref [origin]self, field_id: FieldId) raises -> Span[UInt8, origin]:
        # TODO: field ID can just be the index?
        var rng = self.field_storage[field_id.index]
        return rebind[Span[UInt8, origin]](self.buffer[rng.start : rng.end])
        # var split = SplitIterator(
        #     self.buffer[self.buffer_pos :], split_on=self.delim
        # )
        # var next = split.next()
        # self.buffer_pos += len(next) + 1
        # self.col_number += 1
        # print("Found:", StringSlice(unsafe_from_utf8=next))

        # return rebind[Span[UInt8, origin]](next)
