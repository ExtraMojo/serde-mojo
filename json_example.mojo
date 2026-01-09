from emberjson import *

# from serde_sdt import DelimReader, DelimWriter
from serde_mojo import Serialize, Deserialize
from serde_json import *

from extramojo.io.buffered import BufferedWriter, BufferedReader


@fieldwise_init
struct Job(
    Copyable & ImplicitlyDestructible & Deserialize & Defaultable & Serialize
):
    var title: String
    var years_exp: Int

    fn __init__(out self):
        self.title = "Unemployed"
        self.years_exp = 120


@fieldwise_init
struct Person(
    Copyable & ImplicitlyDestructible & Deserialize & Defaultable & Serialize
):
    """Example struct to serialize/deserialize."""

    var name: String
    var age: Int
    var score: Float64
    var active: Bool
    var job: Job

    fn __init__(out self):
        self.name = "Seth"
        self.age = 34
        self.score = 100.0
        self.active = True
        self.job = Job()


def main():
    var person = '{"name": "Seth", "age": 34, "score": 100.0, "active": true, "job": {"title": "dev", "years_exp": 10}}'
    var p = from_string[Person](person)
    print(p.name)
    print(p.age)
    print(p.score)
    print(p.active)
    print(p.job.title)
    print(p.job.years_exp)
    # var json = parse(person)
    # json.hi()
    # print(json)
    # var person = Person()
