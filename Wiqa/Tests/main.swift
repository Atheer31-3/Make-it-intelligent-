import Foundation

let cases: [(String, Set<String>, [String])] = [
    ("MILK powder", ["Milk"], ["Milk"]),
    ("eggplant", ["Egg"], []),
    ("contains eggs", ["Egg"], ["Egg"]),
    ("may contain peanuts", ["Peanut"], ["Peanut"]),
    ("sugar", ["Milk"], []),
    ("milk", [], []),
    ("", ["Milk"], []),
    ("الحليب والملح", ["Milk"], ["Milk"]),
    ("فول سوداني", ["Peanut"], ["Peanut"]),
    ("SOY, milk; soy", ["Soybean", "Milk"], ["Milk", "Soybean"]),
    ("milk-free", ["Milk"], ["Milk"]),
    ("soybean", ["Egg"], [])
]
for (text, chosen, expected) in cases {
    precondition(LabelSearch.matches(text, selection: chosen) == expected, text)
}
print("Passed all \(cases.count) label checks")
