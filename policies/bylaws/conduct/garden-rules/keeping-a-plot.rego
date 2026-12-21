# METADATA
# title: "Keeping a plot"
# description: >-
#   Every plot is gardened, and nobody loses theirs without ten days to put
#   it right.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-a-plot"
#     title: "Keeping a plot"
#     comments: "file://./comments.md#keeping-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Whoever has a plot or a bed"
#     action: "keep it"
#     facts:
#       - id: "kept-up"
#         type: "yes-no"
#         label: "it is weeded, watered and fed, and its insects controlled"
#         negative: "it is neglected"
#       - id: "notified-in-writing"
#         type: "yes-no"
#         label: "they were told in writing that it is neglected"
#         negative: "nobody has told them in writing"
#       - id: "days-since-notice"
#         type: "number"
#         label: "the time since they were told"
#         unit: "days"
#     requirements:
#       - id: "kept-up"
#         condition:
#           match: "any"
#           tests:
#             - fact: "kept-up"
#               is: true
#             - fact: "notified-in-writing"
#               is: false
#             - fact: "days-since-notice"
#               compare: "less-than"
#               to: {number: 10}
#         reason: "A neglected plot goes back to the community garden ten days
#           after its owner is told in writing, if nothing changes."
#     standard: "operations.fairgarden.org/policies/resource-keeping"
package handbook["11th.garden"].policies["keeping-a-plot"]

import rego.v1

# METADATA
# title: "Keeping a plot"
# description: >-
#   Whoever has a plot or a bed may keep it only
#   if at least one of these is true:
#     (i) it is weeded, watered and fed, and its insects controlled;
#     (ii) nobody has told them in writing;
#     (iii) the time since they were told is less than 10 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kept-up"
#     - "notified-in-writing"
#     - "days-since-notice"
#   standard: "operations.fairgarden.org/policies/resource-keeping"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kept-up: whether it is weeded, watered and fed, and its insects controlled;
# true or false
# notified-in-writing: whether they were told in writing that it is neglected;
# true or false
# days-since-notice: the time since they were told; a number of days
told_fact("kept-up") := input.facts["kept-up"] if is_boolean(input.facts["kept-up"])

told_fact("notified-in-writing") := input.facts["notified-in-writing"] if is_boolean(input.facts["notified-in-writing"])

told_fact("days-since-notice") := input.facts["days-since-notice"] if is_number(input.facts["days-since-notice"])

fact_pairs contains [id, value] if {
	some id in ["kept-up", "notified-in-writing", "days-since-notice"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["kept-up", "notified-in-writing", "days-since-notice"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) it is weeded, watered and fed, and its insects controlled;
#       (ii) nobody has told them in writing;
#       (iii) the time since they were told is less than 10 days
met contains "kept-up" if facts["kept-up"] == true

met contains "kept-up" if facts["notified-in-writing"] == false

met contains "kept-up" if facts["days-since-notice"] < 10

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
#     "kept-up": "A neglected plot goes back to the community garden ten days
#       after its owner is told in writing, if nothing changes."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
