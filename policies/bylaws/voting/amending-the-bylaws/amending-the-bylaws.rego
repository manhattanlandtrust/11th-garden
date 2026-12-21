# METADATA
# title: "Amending the by-laws"
# description: >-
#   The by-laws change only after the members have had two meetings to think
#   about it, and by three-quarters of those voting.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#amending-the-by-laws"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "amending-the-bylaws"
#     title: "Amending the by-laws"
#     comments: "file://./comments.md#amending-the-by-laws"
#     kind: "permission"
#     topic: "amendments"
#     subject: "An amendment to the by-laws"
#     action: "pass"
#     facts:
#       - id: "discussed-first"
#         type: "yes-no"
#         label: "it was proposed, then discussed at the following meeting"
#         negative: "it was not proposed and discussed first"
#       - id: "voted-at-subsequent-meeting"
#         type: "yes-no"
#         label: "the vote is at the meeting after the discussion"
#         negative: "the vote is at the same meeting as the discussion"
#       - id: "votes-for"
#         type: "number"
#         label: "the number voting for it, absentee ballots among them"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number voting, absentee ballots among them"
#     requirements:
#       - id: "discussed"
#         condition:
#           match: "all"
#           tests: [{fact: "discussed-first", is: true}]
#         reason: "It is proposed at a general meeting,
#           and on the agenda and discussed at the following meeting."
#       - id: "subsequent"
#         condition:
#           match: "all"
#           tests: [{fact: "voted-at-subsequent-meeting", is: true}]
#         reason: "Voting takes place at the meeting after the one
#           where it is discussed."
#       - id: "three-quarters"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "at-least"
#               to: {share: {numerator: 3, denominator: 4, of: "votes-cast"}}
#         reason: "It takes three-quarters of those voting,
#           absentee ballots among them."
#     standard: "procedure.fairgarden.org/policies/amending-the-bylaws"
package handbook["11th.garden"].policies["amending-the-bylaws"]

import rego.v1

# METADATA
# title: "Amending the by-laws"
# description: >-
#   An amendment to the by-laws may pass only if all of these are true:
#
#   (a) it was proposed, then discussed at the following meeting;
#
#   (b) the vote is at the meeting after the discussion;
#
#   (c) the number voting for it, absentee ballots among them is at least 75% of
#   the number voting, absentee ballots among them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "amendments"
#   facts:
#     - "discussed-first"
#     - "voted-at-subsequent-meeting"
#     - "votes-for"
#     - "votes-cast"
#   standard: "procedure.fairgarden.org/policies/amending-the-bylaws"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# discussed-first: whether it was proposed, then discussed at the following
# meeting; true or false
# voted-at-subsequent-meeting: whether the vote is at the meeting after the
# discussion; true or false
# votes-for: the number voting for it, absentee ballots among them; a number
# votes-cast: the number voting, absentee ballots among them; a number
told_fact("discussed-first") := input.facts["discussed-first"] if is_boolean(input.facts["discussed-first"])

told_fact("voted-at-subsequent-meeting") := input.facts["voted-at-subsequent-meeting"] if {
	is_boolean(input.facts["voted-at-subsequent-meeting"])
}

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

fact_pairs contains [id, value] if {
	some id in ["discussed-first", "voted-at-subsequent-meeting", "votes-for", "votes-cast"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["discussed-first", "voted-at-subsequent-meeting", "votes-for", "votes-cast"]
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

# (a) it was proposed, then discussed at the following meeting
met contains "discussed" if facts["discussed-first"] == true

# (b) the vote is at the meeting after the discussion
met contains "subsequent" if facts["voted-at-subsequent-meeting"] == true

# (c) the number voting for it, absentee ballots among them is at least 75% of
#     the number voting, absentee ballots among them
met contains "three-quarters" if hundredths(facts["votes-for"]) * 4 >= 3 * hundredths(facts["votes-cast"])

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
#     discussed: "It is proposed at a general meeting,
#       and on the agenda and discussed at the following meeting."
#     subsequent: "Voting takes place at the meeting after the one
#       where it is discussed."
#     "three-quarters": "It takes three-quarters of those voting,
#       absentee ballots among them."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
