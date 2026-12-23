# METADATA
# title: "Around a plot"
# description: "The paths are clear for everyone."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#around-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "around-a-plot"
#     title: "Around a plot"
#     comments: "file://./comments.md#around-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A gardener"
#     verb: "is"
#     action: "keeping up the area around their plot"
#     facts:
#       - id: "kept-neat"
#         type: "yes-no"
#         label: "the area around their plot is neat and clean"
#         negative: "the area around their plot is untidy"
#     requirements:
#       - id: "kept-neat"
#         condition: {match: "all", tests: [{fact: "kept-neat", is: true}]}
#         reason: "Each gardener is responsible for keeping the area around
#           their plot neat and clean."
package handbook["11th.garden"].policies["around-a-plot"]

import rego.v1

# METADATA
# title: "Around a plot"
# description: >-
#   A gardener is keeping up the area around their plot only
#   if the area around their plot is neat and clean.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kept-neat"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kept-neat: whether the area around their plot is neat and clean; true or false
told_fact("kept-neat") := input.facts["kept-neat"] if is_boolean(input.facts["kept-neat"])

fact_pairs contains ["kept-neat", value] if value := told_fact("kept-neat")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["kept-neat"] if not "kept-neat" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the area around their plot is neat and clean
met contains "kept-neat" if facts["kept-neat"] == true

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
#     "kept-neat": "Each gardener is responsible for keeping the area around
#       their plot neat and clean."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
