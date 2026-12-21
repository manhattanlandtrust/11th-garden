# METADATA
# title: "The Chair in debate"
# description: >-
#   In a small garden, the Chair is a member too, and can say what they think.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-chair-in-debate"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-chair-in-debate"
#     title: "The Chair in debate"
#     comments: "file://./comments.md#the-chair-in-debate"
#     kind: "permission"
#     topic: "meetings"
#     subject: "The Chair"
#     action: "take part in debate on a motion"
#     facts:
#       - id: "temporary-chair-asked"
#         type: "yes-no"
#         label: "a point of order asked for a temporary chair for the motion"
#         negative: "nobody asked for a temporary chair"
#     requirements:
#       - id: "no-point-of-order"
#         condition:
#           match: "all"
#           tests: [{fact: "temporary-chair-asked", is: false}]
#         reason: "Unless a point of order is made requesting a temporary chair
#           for that motion."
#     standard: "meetings.fairgarden.org/policies/chair-in-debate"
package handbook["11th.garden"].policies["the-chair-in-debate"]

import rego.v1

# METADATA
# title: "The Chair in debate"
# description: >-
#   The Chair may take part in debate on a motion only
#   if nobody asked for a temporary chair.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "temporary-chair-asked"
#   standard: "meetings.fairgarden.org/policies/chair-in-debate"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# temporary-chair-asked: whether a point of order asked for a temporary chair
# for the motion; true or false
told_fact("temporary-chair-asked") := input.facts["temporary-chair-asked"] if {
	is_boolean(input.facts["temporary-chair-asked"])
}

fact_pairs contains ["temporary-chair-asked", value] if value := told_fact("temporary-chair-asked")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["temporary-chair-asked"] if not "temporary-chair-asked" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) nobody asked for a temporary chair
met contains "no-point-of-order" if facts["temporary-chair-asked"] == false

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
#     "no-point-of-order": "Unless a point of order is made requesting a
#       temporary chair for that motion."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"the-chair-in-debate": {
		"says": "Take part in debate on a motion",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
}
