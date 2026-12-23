# METADATA
# title: "A quorum of the Executive Body"
# description: >-
#   The Executive Body decides with enough of it there, officers among them.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-quorum-of-the-executive-body"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-quorum-of-the-executive-body"
#     title: "A quorum of the Executive Body"
#     comments: "file://./comments.md#a-quorum-of-the-executive-body"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A meeting of the Executive Body"
#     verb: "is"
#     action: "quorate"
#     facts:
#       - id: "present"
#         type: "number"
#         label: "the number of the Executive Body present"
#       - id: "officers-present"
#         type: "number"
#         label: "the number of officers present"
#     requirements:
#       - id: "five"
#         condition:
#           match: "all"
#           tests: [{fact: "present", compare: "at-least", to: {number: 5}}]
#         reason: "At least five members of the Executive Body."
#       - id: "two-officers"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "officers-present", compare: "at-least", to: {number: 2}}
#         reason: "At least two of them officers."
#     standard: "meetings.fairgarden.org/policies/board-quorum"
package handbook["11th.garden"].policies["a-quorum-of-the-executive-body"]

import rego.v1

# METADATA
# title: "A quorum of the Executive Body"
# description: >-
#   A meeting of the Executive Body is quorate only if all of these are true:
#
#   (a) the number of the Executive Body present is at least 5;
#
#   (b) the number of officers present is at least 2.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "present"
#     - "officers-present"
#   standard: "meetings.fairgarden.org/policies/board-quorum"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# present: the number of the Executive Body present; a number
# officers-present: the number of officers present; a number
told_fact("present") := input.facts.present if is_number(input.facts.present)

told_fact("officers-present") := input.facts["officers-present"] if is_number(input.facts["officers-present"])

fact_pairs contains [id, value] if {
	some id in ["present", "officers-present"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["present", "officers-present"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of the Executive Body present is at least 5
met contains "five" if facts.present >= 5

# (b) the number of officers present is at least 2
met contains "two-officers" if facts["officers-present"] >= 2

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     five: "At least five members of the Executive Body."
#     "two-officers": "At least two of them officers."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
