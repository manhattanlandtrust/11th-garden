# METADATA
# title: "Vetoing the members’ decision"
# description: >-
#   The Executive Body can stop a decision of the members it cannot carry out,
#   but only if nearly all of it agrees.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#vetoing-the-members-decision"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "vetoing-a-decision"
#     title: "Vetoing the members’ decision"
#     comments: "file://./comments.md#vetoing-the-members-decision"
#     kind: "permission"
#     topic: "voting"
#     subject: "The Executive Body"
#     action: "veto a decision of the members"
#     facts:
#       - id: "votes-for"
#         type: "number"
#         label: "the number of the Executive Body voting to veto"
#       - id: "executive-members"
#         type: "number"
#         label: "the number on the Executive Body"
#     requirements:
#       - id: "three-quarters"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "at-least"
#               to:
#                 share: {numerator: 3, denominator: 4, of: "executive-members"}
#         reason: "A veto takes ¾ of the Executive Body."
#     standard: "meetings.fairgarden.org/policies/veto"
package handbook["11th.garden"].policies["vetoing-a-decision"]

import rego.v1

# METADATA
# title: "Vetoing the members’ decision"
# description: >-
#   The Executive Body may veto a decision of the members only
#   if the number of the Executive Body voting to veto is at least 75% of the
#   number on the Executive Body.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "votes-for"
#     - "executive-members"
#   standard: "meetings.fairgarden.org/policies/veto"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# votes-for: the number of the Executive Body voting to veto; a number
# executive-members: the number on the Executive Body; a number
told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("executive-members") := input.facts["executive-members"] if is_number(input.facts["executive-members"])

fact_pairs contains [id, value] if {
	some id in ["votes-for", "executive-members"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["votes-for", "executive-members"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of the Executive Body voting to veto is at least 75% of the
#     number on the Executive Body
met contains "three-quarters" if hundredths(facts["votes-for"]) * 4 >= 3 * hundredths(facts["executive-members"])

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
#   reason_words: {"three-quarters": "A veto takes ¾ of the Executive Body."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"vetoing-a-decision": {
		"says": "Veto a decision of the members",
		"outcome": "executive",
		"label": "the Executive Body",
		"authority": "executive",
	},
}
