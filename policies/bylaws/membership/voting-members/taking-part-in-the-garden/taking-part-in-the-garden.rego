# METADATA
# title: "Taking part in the garden"
# description: "The garden is kept by the people who use it."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#taking-part-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "taking-part-in-the-garden"
#     title: "Taking part in the garden"
#     comments: "file://./comments.md#taking-part-in-the-garden"
#     kind: "permission"
#     topic: "membership"
#     subject: "A member"
#     verb: "is"
#     action: "taking part as they should"
#     facts:
#       - id: "area-maintained"
#         type: "yes-no"
#         label: "they maintain their assigned area or plot, if they have one"
#         negative: "they neglect their assigned area or plot"
#       - id: "takes-part-in-activities"
#         type: "yes-no"
#         label: "they participate in garden activities"
#         negative: "they take part in nothing"
#     requirements:
#       - id: "area-maintained"
#         condition:
#           match: "all"
#           tests: [{fact: "area-maintained", is: true}]
#         reason: "They maintain their assigned area or plot."
#       - id: "takes-part-in-activities"
#         condition:
#           match: "all"
#           tests: [{fact: "takes-part-in-activities", is: true}]
#         reason: "They participate in garden activities."
package handbook["11th.garden"].policies["taking-part-in-the-garden"]

import rego.v1

# METADATA
# title: "Taking part in the garden"
# description: >-
#   A member is taking part as they should only if all of these are true:
#
#   (a) they maintain their assigned area or plot, if they have one;
#
#   (b) they participate in garden activities.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "area-maintained"
#     - "takes-part-in-activities"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# area-maintained: whether they maintain their assigned area or plot,
# if they have one; true or false
# takes-part-in-activities: whether they participate in garden activities;
# true or false
told_fact("area-maintained") := input.facts["area-maintained"] if is_boolean(input.facts["area-maintained"])

told_fact("takes-part-in-activities") := input.facts["takes-part-in-activities"] if {
	is_boolean(input.facts["takes-part-in-activities"])
}

fact_pairs contains [id, value] if {
	some id in ["area-maintained", "takes-part-in-activities"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["area-maintained", "takes-part-in-activities"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they maintain their assigned area or plot, if they have one
met contains "area-maintained" if facts["area-maintained"] == true

# (b) they participate in garden activities
met contains "takes-part-in-activities" if facts["takes-part-in-activities"] == true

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
#     "area-maintained": "They maintain their assigned area or plot."
#     "takes-part-in-activities": "They participate in garden activities."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
