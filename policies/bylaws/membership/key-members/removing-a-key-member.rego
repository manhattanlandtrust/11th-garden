# METADATA
# title: "Removing a key member"
# description: >-
#   A key member is on the way back to full membership, not settled outside it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#removing-a-key-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "removing-a-key-member"
#     title: "Removing a key member"
#     comments: "file://./comments.md#removing-a-key-member"
#     kind: "permission"
#     topic: "membership"
#     subject: "The members"
#     action: "remove a key member"
#     facts:
#       - id: "months-since-reduced"
#         type: "number"
#         label: "the time since they became a key member"
#         unit: "months"
#     requirements:
#       - id: "two-years"
#         condition:
#           match: "all"
#           tests:
#             - fact: "months-since-reduced"
#               compare: "at-least"
#               to: {number: 24}
#         reason: "A key member who has not become a full member within two
#           years of becoming a key member risks being removed as a member."
#     standard: "membership.fairgarden.org/policies/reduced-membership"
package handbook["11th.garden"].policies["removing-a-key-member"]

import rego.v1

# METADATA
# title: "Removing a key member"
# description: >-
#   The members may remove a key member only if the time since they became a key
#   member is at least 24 months.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "months-since-reduced"
#   standard: "membership.fairgarden.org/policies/reduced-membership"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# months-since-reduced: the time since they became a key member;
# a number of months
told_fact("months-since-reduced") := input.facts["months-since-reduced"] if {
	is_number(input.facts["months-since-reduced"])
}

fact_pairs contains ["months-since-reduced", value] if value := told_fact("months-since-reduced")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["months-since-reduced"] if not "months-since-reduced" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time since they became a key member is at least 24 months
met contains "two-years" if facts["months-since-reduced"] >= 24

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
#     "two-years": "A key member who has not become a full member within two
#       years of becoming a key member risks being removed as a member."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"removing-a-key-member": {
		"says": "Remove a key member",
		"outcome": "membership-2",
		"label": "the members",
		"authority": "membership",
	},
}
