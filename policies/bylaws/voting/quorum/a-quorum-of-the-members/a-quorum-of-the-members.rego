# METADATA
# title: "A quorum of the members"
# description: >-
#   Decisions are made by enough of the members, and of the Executive Body,
#   to speak for everyone.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-quorum-of-the-members"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-quorum-of-the-members"
#     title: "A quorum of the members"
#     comments: "file://./comments.md#a-quorum-of-the-members"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A general or special meeting"
#     verb: "is"
#     action: "quorate"
#     terms:
#       - id: "reschedule-days"
#         label: "How long until a meeting without a quorum is held again"
#         type: "number"
#         value: 8
#         unit: "days"
#     facts:
#       - id: "members-present"
#         type: "number"
#         label: "the number of full members present"
#       - id: "voting-members"
#         type: "number"
#         label: "the number of full members"
#       - id: "executive-present"
#         type: "number"
#         label: "the number of the Executive Body present"
#     requirements:
#       - id: "thirty-percent"
#         condition:
#           match: "all"
#           tests:
#             - fact: "members-present"
#               compare: "at-least"
#               to:
#                 share: {numerator: 3, denominator: 10, of: "voting-members"}
#         reason: "A quorum is 30% of the full body."
#       - id: "four-executive"
#         condition:
#           match: "all"
#           tests:
#             - fact: "executive-present"
#               compare: "at-least"
#               to: {number: 4}
#         reason: "At least four of them are from the Executive Body."
#     standard: "meetings.fairgarden.org/policies/quorum"
package handbook["11th.garden"].policies["a-quorum-of-the-members"]

import rego.v1

# METADATA
# title: "A quorum of the members"
# description: >-
#   A general or special meeting is quorate only if all of these are true:
#
#   (a) the number of full members present is at least 30% of the full members;
#
#   (b) the number of the Executive Body present is at least 4.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "members-present"
#     - "voting-members"
#     - "executive-present"
#   terms:
#     - "reschedule-days"
#   standard: "meetings.fairgarden.org/policies/quorum"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# How long until a meeting without a quorum is held again
	"reschedule-days": 8,
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# members-present: the number of full members present; a number
# voting-members: the number of full members; a number
# executive-present: the number of the Executive Body present; a number
told_fact("members-present") := input.facts["members-present"] if is_number(input.facts["members-present"])

told_fact("voting-members") := input.facts["voting-members"] if is_number(input.facts["voting-members"])

told_fact("executive-present") := input.facts["executive-present"] if is_number(input.facts["executive-present"])

fact_pairs contains [id, value] if {
	some id in ["members-present", "voting-members", "executive-present"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["members-present", "voting-members", "executive-present"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of full members present is at least 30% of the full members
met contains "thirty-percent" if hundredths(facts["members-present"]) * 10 >= 3 * hundredths(facts["voting-members"])

# (b) the number of the Executive Body present is at least 4
met contains "four-executive" if facts["executive-present"] >= 4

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
#     "thirty-percent": "A quorum is 30% of the full body."
#     "four-executive": "At least four of them are from the Executive Body."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
