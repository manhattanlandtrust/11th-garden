# METADATA
# title: "Staying a full member"
# description: >-
#   A full member decides for everyone, so they take their share of the
#   committees and the meetings.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#staying-a-full-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "staying-a-full-member"
#     title: "Staying a full member"
#     comments: "file://./comments.md#staying-a-full-member"
#     kind: "permission"
#     topic: "membership"
#     subject: "A full member"
#     verb: "is"
#     action: "still a full member, not reduced to a key member"
#     facts:
#       - id: "on-a-committee"
#         type: "yes-no"
#         label: "they are on a committee"
#         negative: "they are on no committee"
#       - id: "months-as-full-member"
#         type: "number"
#         label: "the time since they became a full member"
#         unit: "months"
#       - id: "meetings-missed-in-a-row"
#         type: "number"
#         label: "the number of meetings in a row they have missed"
#       - id: "meetings-attended"
#         type: "number"
#         label: "the number of meetings they came to this year"
#       - id: "meetings-held"
#         type: "number"
#         label: "the number of meetings held this year"
#     requirements:
#       - id: "on-a-committee"
#         condition:
#           match: "any"
#           tests:
#             - fact: "on-a-committee"
#               is: true
#             - fact: "months-as-full-member"
#               compare: "less-than"
#               to: {number: 6}
#         reason: "A full member joins a committee within six months,
#           or is reduced to a key member."
#       - id: "not-four-in-a-row"
#         condition:
#           match: "all"
#           tests:
#             - fact: "meetings-missed-in-a-row"
#               compare: "less-than"
#               to: {number: 4}
#         reason: "Missing four meetings in a row reduces a full member to a
#           key member."
#       - id: "half-the-meetings"
#         condition:
#           match: "all"
#           tests:
#             - fact: "meetings-attended"
#               compare: "at-least"
#               to: {share: {numerator: 1, denominator: 2, of: "meetings-held"}}
#         reason: "Missing more than half the meetings in a year reduces a full
#           member to a key member."
#     standard: "membership.fairgarden.org/policies/staying-active"
package handbook["11th.garden"].policies["staying-a-full-member"]

import rego.v1

# METADATA
# title: "Staying a full member"
# description: >-
#   A full member is still a full member, not reduced to a key member only
#   if all of these are true:
#
#   (a) at least one of these is true:
#         (i) they are on a committee;
#         (ii) the time since they became a full member is less than 6 months;
#   (b) the number of meetings in a row they have missed is fewer than 4;
#
#   (c) the number of meetings they came to this year is at least 50% of the
#   meetings held this year.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "on-a-committee"
#     - "months-as-full-member"
#     - "meetings-missed-in-a-row"
#     - "meetings-attended"
#     - "meetings-held"
#   standard: "membership.fairgarden.org/policies/staying-active"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# on-a-committee: whether they are on a committee; true or false
# months-as-full-member: the time since they became a full member;
# a number of months
# meetings-missed-in-a-row: the number of meetings in a row they have missed;
# a number
# meetings-attended: the number of meetings they came to this year; a number
# meetings-held: the number of meetings held this year; a number
told_fact("on-a-committee") := input.facts["on-a-committee"] if is_boolean(input.facts["on-a-committee"])

told_fact("months-as-full-member") := input.facts["months-as-full-member"] if {
	is_number(input.facts["months-as-full-member"])
}

told_fact("meetings-missed-in-a-row") := input.facts["meetings-missed-in-a-row"] if {
	is_number(input.facts["meetings-missed-in-a-row"])
}

told_fact("meetings-attended") := input.facts["meetings-attended"] if is_number(input.facts["meetings-attended"])

told_fact("meetings-held") := input.facts["meetings-held"] if is_number(input.facts["meetings-held"])

fact_pairs contains [id, value] if {
	some id in [
		"on-a-committee",
		"months-as-full-member",
		"meetings-missed-in-a-row",
		"meetings-attended",
		"meetings-held",
	]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"on-a-committee",
		"months-as-full-member",
		"meetings-missed-in-a-row",
		"meetings-attended",
		"meetings-held",
	]
	not id in told
]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) they are on a committee;
#       (ii) the time since they became a full member is less than 6 months
met contains "on-a-committee" if facts["on-a-committee"] == true

met contains "on-a-committee" if facts["months-as-full-member"] < 6

# (b) the number of meetings in a row they have missed is fewer than 4
met contains "not-four-in-a-row" if facts["meetings-missed-in-a-row"] < 4

# (c) the number of meetings they came to this year is at least 50% of the
#     meetings held this year
met contains "half-the-meetings" if hundredths(facts["meetings-attended"]) * 2 >= 1 * hundredths(facts["meetings-held"])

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
#     "on-a-committee": "A full member joins a committee within six months,
#       or is reduced to a key member."
#     "not-four-in-a-row": "Missing four meetings in a row reduces a full member
#       to a key member."
#     "half-the-meetings": "Missing more than half the meetings in a year
#       reduces a full member to a key member."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
