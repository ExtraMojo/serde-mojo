from extramojo.io.buffered import BufferedReader, BufferedWriter
from extramojo.bstr.bstr import SplitIterator, SplitIteratorPos, StartEnd


from serde_mojo import Serializer, Serialize
from serde_mojo.deserializer import FieldId


struct DelimWriter[W: Movable & Writer, //, Record: Serialize & Movable](
    Movable & Serializer
):
    """Write delimited data."""

    var delim: String
    """The delimiter to use."""
    var writer: BufferedWriter[Self.W]
    """The `BufferedWriter` to write to."""

    fn __init__(
        out self,
        var writer: BufferedWriter[Self.W],
        *,
        var delim: String,
        write_header: Bool,
    ) raises:
        """Create a `DelimWriter`.

        Args:
            writer: The `BufferedWriter` to write to.
            delim: The delimiter to use.
            write_header: Whether or not to write headers.
        """
        self.writer = writer^
        self.delim = delim^
        if write_header:
            self.write_header()

    fn __moveinit__(out self, deinit existing: Self):
        self.delim = existing.delim^
        self.writer = existing.writer^

    fn __enter__(var self) -> Self:
        return self^

    fn flush(mut self):
        self.writer.flush()

    fn close(mut self) raises:
        self.flush()
        self.writer.close()

    fn write_header(mut self) raises:
        comptime names = Self.Record.names
        for i in range(0, len(names)):
            self.writer.write(names[i])
            if i != len(names) - 1:
                self.writer.write(self.delim)
            else:
                self.writer.write("\n")

    fn begin_struct(mut self, name: String, field_count: Int) raises:
        # Don't need to do anything
        return

    fn begin_field(mut self, name: String, index: Int) raises:
        # Don't need to do anything
        return

    fn end_field(mut self, index: Int, is_last: Bool) raises:
        if not is_last:
            self.writer.write(self.delim)

    fn end_struct(mut self) raises:
        self.writer.write("\n")

    fn serialize_scalar[dtype: DType](mut self, value: Scalar[dtype]) raises:
        self.writer.write(value)

    fn serialize_string(mut self, read value: String) raises:
        self.writer.write(value)
