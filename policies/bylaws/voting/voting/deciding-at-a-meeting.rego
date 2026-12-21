# METADATA
# title: "Deciding at a meeting"
# description: "The full members decide, by a majority, in person."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#deciding-at-a-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "deciding-at-a-meeting"
#     title: "Deciding at a meeting"
#     comments: "file://./comments.md#deciding-at-a-meeting"
#     kind: "permission"
#     topic: "voting"
#     subject: "A motion"
#     action: "pass"
#     facts:
#       - id: "quorum-present"
#         type: "yes-no"
#         label: "a quorum is present"
#         negative: "there is no quorum"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for it"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast"
#     requirements:
#       - id: "quorum"
#         condition: {match: "all", tests: [{fact: "quorum-present", is: true}]}
#         reason: "A quorum is required for anything to be voted on."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "votes-cast"}}
#         reason: "Voting is by the majority."
#     standard: "meetings.fairgarden.org/policies/deciding"
package handbook["11th.garden"].policies["deciding-at-a-meeting"]

import rego.v1

# METADATA
# title: "Deciding at a meeting"
# description: >-
#   A motion may pass only if all of these are true:
#
#   (a) a quorum is present;
#
#   (b) the number of votes for it is more than 50% of the votes cast.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "quorum-present"
#     - "votes-for"
#     - "votes-cast"
#   standard: "meetings.fairgarden.org/policies/deciding"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# quorum-present: whether a quorum is present; true or false
# votes-for: the number of votes for it; a number
# votes-cast: the number of votes cast; a number
told_fact("quorum-present") := input.facts["quorum-present"] if is_boolean(input.facts["quorum-present"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

fact_pairs contains [id, value] if {
	some id in ["quorum-present", "votes-for", "votes-cast"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["quorum-present", "votes-for", "votes-cast"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) a quorum is present
met contains "quorum" if facts["quorum-present"] == true

# (b) the number of votes for it is more than 50% of the votes cast
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["votes-cast"])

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
#     quorum: "A quorum is required for anything to be voted on."
#     majority: "Voting is by the majority."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
