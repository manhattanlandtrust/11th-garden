# METADATA
# title: "Asking an officer to step down"
# description: >-
#   An officer who stops coming is told, in writing,
#   before being asked to make way.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#asking-an-officer-to-step-down"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "asking-an-officer-to-step-down"
#     title: "Asking an officer to step down"
#     comments: "file://./comments.md#asking-an-officer-to-step-down"
#     kind: "permission"
#     topic: "officers"
#     subject: "The Executive Body"
#     action: "ask an officer to step down"
#     facts:
#       - id: "meetings-missed-in-a-row"
#         type: "number"
#         label: "the number of meetings in a row the officer missed"
#       - id: "told-in-writing"
#         type: "yes-no"
#         label: "the officer was told by letter or email"
#         negative: "the officer was not told"
#     requirements:
#       - id: "three-missed"
#         condition:
#           match: "all"
#           tests:
#             - fact: "meetings-missed-in-a-row"
#               compare: "at-least"
#               to: {number: 3}
#         reason: "Only an officer who missed three meetings in a row."
#       - id: "told"
#         condition:
#           match: "all"
#           tests: [{fact: "told-in-writing", is: true}]
#         reason: "The officer is told first, by letter or electronically."
#     standard: "membership.fairgarden.org/policies/officer-absence"
package handbook["11th.garden"].policies["asking-an-officer-to-step-down"]

import rego.v1

# METADATA
# title: "Asking an officer to step down"
# description: >-
#   The Executive Body may ask an officer to step down only
#   if all of these are true:
#
#   (a) the number of meetings in a row the officer missed is at least 3;
#
#   (b) the officer was told by letter or email.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "meetings-missed-in-a-row"
#     - "told-in-writing"
#   standard: "membership.fairgarden.org/policies/officer-absence"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# meetings-missed-in-a-row: the number of meetings in a row the officer missed;
# a number
# told-in-writing: whether the officer was told by letter or email;
# true or false
told_fact("meetings-missed-in-a-row") := input.facts["meetings-missed-in-a-row"] if {
	is_number(input.facts["meetings-missed-in-a-row"])
}

told_fact("told-in-writing") := input.facts["told-in-writing"] if is_boolean(input.facts["told-in-writing"])

fact_pairs contains [id, value] if {
	some id in ["meetings-missed-in-a-row", "told-in-writing"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["meetings-missed-in-a-row", "told-in-writing"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of meetings in a row the officer missed is at least 3
met contains "three-missed" if facts["meetings-missed-in-a-row"] >= 3

# (b) the officer was told by letter or email
met contains "told" if facts["told-in-writing"] == true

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
#     "three-missed": "Only an officer who missed three meetings in a row."
#     told: "The officer is told first, by letter or electronically."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"asking-an-officer-to-step-down": {
		"says": "Ask an officer to step down",
		"outcome": "executive",
		"label": "the Executive Body",
		"authority": "executive",
	},
}
