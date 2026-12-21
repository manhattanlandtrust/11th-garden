# METADATA
# title: "From Sapling to Tree"
# description: >-
#   Full members have shown, over a year, that they will look after the garden.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#from-sapling-to-tree"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "becoming-a-full-member"
#     title: "From Sapling to Tree"
#     comments: "file://./comments.md#from-sapling-to-tree"
#     kind: "permission"
#     topic: "membership"
#     subject: "A Sapling"
#     action: "become a Tree, a full member"
#     facts:
#       - id: "months-since-joining"
#         type: "number"
#         label: "the time since they became a Sprout"
#         unit: "months"
#       - id: "sped-up"
#         type: "yes-no"
#         label: "the Executive Body sped up their process"
#         negative: "the Executive Body did not speed it up"
#       - id: "meetings-attended"
#         type: "number"
#         label: "the number of meetings they came to this year"
#       - id: "meetings-held"
#         type: "number"
#         label: "the number of meetings held this year"
#       - id: "kept-their-hours"
#         type: "yes-no"
#         label: "they kept their open and volunteer hours"
#         negative: "they fell short of their open or volunteer hours"
#       - id: "took-part"
#         type: "yes-no"
#         label: "they took part in garden activities"
#         negative: "they took no part in garden activities"
#       - id: "members-approved"
#         type: "yes-no"
#         label: "the members approved them by a simple majority"
#         negative: "the members did not approve them"
#     requirements:
#       - id: "a-year"
#         condition:
#           match: "all"
#           tests:
#             - fact: "months-since-joining"
#               compare: "at-least"
#               to: {number: 12}
#         unless: {match: "all", tests: [{fact: "sped-up", is: true}]}
#         reason: "A year passes from becoming a Sprout,
#           unless the Executive Body speeds it up."
#       - id: "half-the-meetings"
#         condition:
#           match: "all"
#           tests:
#             - fact: "meetings-attended"
#               compare: "at-least"
#               to: {share: {numerator: 1, denominator: 2, of: "meetings-held"}}
#         reason: "They attend at least half of the general meetings."
#       - id: "hours"
#         condition:
#           match: "all"
#           tests: [{fact: "kept-their-hours", is: true}]
#         reason: "They keep the open and volunteer hours the Garden Rules ask
#           of members."
#       - id: "active"
#         condition: {match: "all", tests: [{fact: "took-part", is: true}]}
#         reason: "They take part in garden activities."
#       - id: "voted"
#         condition:
#           match: "all"
#           tests: [{fact: "members-approved", is: true}]
#         reason: "The members approve them by a simple majority."
#     standard: "membership.fairgarden.org/policies/full-membership"
package handbook["11th.garden"].policies["becoming-a-full-member"]

import rego.v1

# METADATA
# title: "From Sapling to Tree"
# description: >-
#   A Sapling may become a Tree, a full member only if all of these are true:
#
#   (a) the time since they became a Sprout is at least 12 months,
#   unless the Executive Body sped up their process;
#
#   (b) the number of meetings they came to this year is at least 50% of the
#   meetings held this year;
#
#   (c) they kept their open and volunteer hours;
#
#   (d) they took part in garden activities;
#
#   (e) the members approved them by a simple majority.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "months-since-joining"
#     - "sped-up"
#     - "meetings-attended"
#     - "meetings-held"
#     - "kept-their-hours"
#     - "took-part"
#     - "members-approved"
#   standard: "membership.fairgarden.org/policies/full-membership"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# months-since-joining: the time since they became a Sprout; a number of months
# sped-up: whether the Executive Body sped up their process; true or false
# meetings-attended: the number of meetings they came to this year; a number
# meetings-held: the number of meetings held this year; a number
# kept-their-hours: whether they kept their open and volunteer hours;
# true or false
# took-part: whether they took part in garden activities; true or false
# members-approved: whether the members approved them by a simple majority;
# true or false
told_fact("months-since-joining") := input.facts["months-since-joining"] if {
	is_number(input.facts["months-since-joining"])
}

told_fact("sped-up") := input.facts["sped-up"] if is_boolean(input.facts["sped-up"])

told_fact("meetings-attended") := input.facts["meetings-attended"] if is_number(input.facts["meetings-attended"])

told_fact("meetings-held") := input.facts["meetings-held"] if is_number(input.facts["meetings-held"])

told_fact("kept-their-hours") := input.facts["kept-their-hours"] if is_boolean(input.facts["kept-their-hours"])

told_fact("took-part") := input.facts["took-part"] if is_boolean(input.facts["took-part"])

told_fact("members-approved") := input.facts["members-approved"] if is_boolean(input.facts["members-approved"])

fact_pairs contains [id, value] if {
	some id in [
		"months-since-joining",
		"sped-up",
		"meetings-attended",
		"meetings-held",
		"kept-their-hours",
		"took-part",
		"members-approved",
	]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"months-since-joining",
		"sped-up",
		"meetings-attended",
		"meetings-held",
		"kept-their-hours",
		"took-part",
		"members-approved",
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

# (a) the time since they became a Sprout is at least 12 months,
#     unless the Executive Body sped up their process
met contains "a-year" if facts["months-since-joining"] >= 12

# (b) the number of meetings they came to this year is at least 50% of the
#     meetings held this year
met contains "half-the-meetings" if hundredths(facts["meetings-attended"]) * 2 >= 1 * hundredths(facts["meetings-held"])

# (c) they kept their open and volunteer hours
met contains "hours" if facts["kept-their-hours"] == true

# (d) they took part in garden activities
met contains "active" if facts["took-part"] == true

# (e) the members approved them by a simple majority
met contains "voted" if facts["members-approved"] == true

# When (a) is not asked.
waived contains "a-year" if facts["sped-up"] == true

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
#     "a-year": "A year passes from becoming a Sprout,
#       unless the Executive Body speeds it up."
#     "half-the-meetings": "They attend at least half of the general meetings."
#     hours: "They keep the open and volunteer hours the Garden Rules ask
#       of members."
#     active: "They take part in garden activities."
#     voted: "The members approve them by a simple majority."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
