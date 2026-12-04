extends RefCounted
class_name ContentCatalog

const CLASS_NAMES := ["Class 1", "Class 2", "Class 3", "Class 4", "Class 5", "Class 6"]
const SETTINGS := [
    ["Counting", "Addition", "Subtraction", "Shapes", "Money", "Measurement"],
    ["Place value", "Addition", "Subtraction", "Multiplication", "Division", "Time"],
    ["Multiplication", "Division", "Fractions", "Money", "Length", "Perimeter"],
    ["Large numbers", "Fractions", "Decimals", "Area", "Time", "Word problems"],
    ["Factors", "Fractions", "Decimals", "Percentages", "Area", "Data"],
    ["Ratio", "Percentages", "Integers", "Geometry", "Volume", "Mixed problems"]
]
const PLACES := ["Adum Market", "Kumasi Central", "Lake Road", "Asempa Farm", "New Town", "School Park", "Kejetia Station", "Green Valley"]

static func make_mission(class_index: int, level_index: int) -> Dictionary:
    var grade := class_index + 1
    var level := level_index + 1
    var topic: String = SETTINGS[class_index][(level_index * 2 + class_index) % SETTINGS[class_index].size()]
    var place: String = PLACES[(level_index + class_index * 2) % PLACES.size()]
    var a := maxi(2, grade * 2 + level * 2)
    var b := maxi(2, grade + level + 1)
    var answer := 0
    var story := ""
    var hint := ""
    var operation := (level_index + class_index) % 4
    match operation:
        0:
            answer = a + b
            story = "At %s, your team collects %d items in the morning and %d more in the afternoon. How many altogether?" % [place, a, b]
            hint = "Put the two amounts together: add them."
        1:
            var larger := maxi(a, b) + b
            var smaller := mini(a, b)
            answer = larger - smaller
            story = "A shop at %s had %d oranges and sold %d. How many remain?" % [place, larger, smaller]
            hint = "Find the difference by subtracting the amount sold."
        2:
            answer = a * b
            story = "Your class arranges %d rows of chairs with %d chairs in each row at %s. How many chairs?" % [a, b, place]
            hint = "Equal groups can be found by multiplying."
        3:
            var groups := maxi(2, mini(a, b))
            var total := groups * maxi(2, grade + level)
            answer = total / groups
            story = "At %s, %d mangoes are shared equally among %d baskets. How many in each basket?" % [place, total, groups]
            hint = "Share equally: divide the total by the number of groups."
    var choices: Array[int] = [answer]
    var offset := maxi(2, int(ceil(float(answer) * 0.12)))
    while choices.size() < 4:
        var candidate := maxi(0, answer + randi_range(-offset, offset))
        if candidate != answer and not choices.has(candidate):
            choices.append(candidate)
    choices.shuffle()
    var correct_index := choices.find(answer)
    return {
        "id": "C%d-L%02d" % [grade, level],
        "class_index": class_index,
        "level_index": level_index,
        "title": "%s: %s" % [topic, ["Market Mission", "Community Challenge", "Builder's Task", "Journey Mission"][level_index % 4]],
        "topic": topic,
        "story": story,
        "hint": hint,
        "choices": choices,
        "correct_index": correct_index,
        "answer": answer,
        "reward": 10 + grade * 2 + level
    }

static func all_missions() -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    for c in range(6):
        for l in range(15):
            result.append(make_mission(c, l))
    return result
