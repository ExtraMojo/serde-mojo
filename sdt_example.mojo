from serde_sdt import DelimReader, DelimWriter
from serde_mojo import Serialize, Deserialize

from extramojo.io.buffered import BufferedWriter, BufferedReader


@fieldwise_init
struct Person(
    Copyable & ImplicitlyDestructible & Deserialize & Defaultable & Serialize
):
    """Example struct to serialize/deserialize."""

    var name: String
    var age: Int
    var score: Float64
    var active: Bool

    fn __init__(out self):
        self.name = "Seth"
        self.age = 34
        self.score = 100.0
        self.active = True


fn main() raises:
    var people: List[Person] = [
        Person("Horus", 1000000, 666.66, False),
        Person("Bill", 20, 1.0, True),
    ]
    var writer = DelimWriter[Record=Person](
        BufferedWriter(
            open("/Users/u103330/dev/serde-mojo/test_person.csv", "w")
        ),
        delim=",",
        write_header=True,
    )

    for person in people:
        person.serialize(writer)

    var reader = DelimReader[Person](
        BufferedReader(
            open("/Users/u103330/dev/serde-mojo/test_person.csv", "r")
        ),
        has_header=True,
        delim=ord(","),
    )

    for ref person in reader^:
        print(person.name, person.age, person.score, person.active)
