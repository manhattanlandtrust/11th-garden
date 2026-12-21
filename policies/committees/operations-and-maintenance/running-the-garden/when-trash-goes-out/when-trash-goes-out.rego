# METADATA
# title: "When trash goes out"
# description: "Trash is never left on the curb to wait."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#when-trash-goes-out"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "when-trash-goes-out"
#     title: "When trash goes out"
#     comments: "file://./comments.md#when-trash-goes-out"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Trash"
#     action: "go out on the curb"
#     facts:
#       - id: "night"
#         type: "choice"
#         label: "the night"
#         choices:
#           - {id: "sunday", label: "Sunday"}
#           - {id: "monday", label: "Monday"}
#           - {id: "tuesday", label: "Tuesday"}
#           - {id: "wednesday", label: "Wednesday"}
#           - {id: "thursday", label: "Thursday"}
#           - {id: "friday", label: "Friday"}
#           - {id: "saturday", label: "Saturday"}
#       - id: "hour"
#         type: "number"
#         label: "the hour, on a 24-hour clock"
#       - id: "recycling"
#         type: "yes-no"
#         label: "it is recycling"
#         negative: "it is trash"
#     requirements:
#       - id: "collection-night"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "night", among: ["tuesday", "thursday", "sunday"]}
#             - {fact: "hour", compare: "at-least", to: {number: 20}}
#         reason: "Tuesday, Thursday or Sunday, after 8 pm;
#           DSNY prefers Thursday."
#       - id: "recycling"
#         condition:
#           match: "all"
#           tests: [{fact: "night", among: ["tuesday"]}]
#         unless: {match: "all", tests: [{fact: "recycling", is: false}]}
#         reason: "Recycling goes out on Tuesday night."
#     standard: "operations.fairgarden.org/policies/trash"
package handbook["11th.garden"].policies["when-trash-goes-out"]

import rego.v1

# METADATA
# title: "When trash goes out"
# description: >-
#   Trash may go out on the curb only if all of these are true:
#
#   (a) all of these are true:
#         (i) the night is Tuesday, Thursday, or Sunday;
#         (ii) the hour, on a 24-hour clock is at least 20;
#   (b) the night is Tuesday, unless it is trash.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "night"
#     - "hour"
#     - "recycling"
#   standard: "operations.fairgarden.org/policies/trash"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# night: the night; one of sunday, monday, tuesday, wednesday, thursday,
# friday, saturday
# hour: the hour, on a 24-hour clock; a number
# recycling: whether it is recycling; true or false
told_fact("night") := input.facts.night if {
	is_string(input.facts.night)
	input.facts.night in {"sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"}
}

told_fact("hour") := input.facts.hour if is_number(input.facts.hour)

told_fact("recycling") := input.facts.recycling if is_boolean(input.facts.recycling)

fact_pairs contains [id, value] if {
	some id in ["night", "hour", "recycling"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["night", "hour", "recycling"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the night is Tuesday, Thursday, or Sunday;
#       (ii) the hour, on a 24-hour clock is at least 20
met contains "collection-night" if {
	facts.night in {"tuesday", "thursday", "sunday"}
	facts.hour >= 20
}

# (b) the night is Tuesday, unless it is trash
met contains "recycling" if facts.night == "tuesday"

# When (b) is not asked.
waived contains "recycling" if facts.recycling == false

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     "collection-night": "Tuesday, Thursday or Sunday, after 8 pm;
#       DSNY prefers Thursday."
#     recycling: "Recycling goes out on Tuesday night."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
