# METADATA
# title: "Electing the Executive Body"
# description: "The members choose the Executive Body each October, in secret."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#electing-the-executive-body"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "electing-the-executive-body"
#     title: "Electing the Executive Body"
#     comments: "file://./comments.md#electing-the-executive-body"
#     kind: "permission"
#     topic: "officers"
#     subject: "A nominee"
#     verb: "is"
#     action: "elected to the Executive Body"
#     terms:
#       - id: "month"
#         label: "The month of the election"
#         type: "months"
#         value: ["october"]
#     facts:
#       - id: "nominated"
#         type: "yes-no"
#         label: "they were nominated and seconded"
#         negative: "they were not nominated"
#       - id: "candidate-may-serve"
#         type: "yes-no"
#         label: "they are a full member holding no other position"
#         negative: "they are not a full member, or hold another position"
#       - id: "secret-ballot"
#         type: "yes-no"
#         label: "the vote was by secret ballot"
#         negative: "the vote was by a show of hands"
#       - id: "candidate-votes"
#         type: "number"
#         label: "the number of votes for them"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast"
#     requirements:
#       - id: "nominated"
#         condition: {match: "all", tests: [{fact: "nominated", is: true}]}
#         reason: "They were nominated in September, and seconded."
#       - id: "eligible"
#         condition:
#           match: "all"
#           tests: [{fact: "candidate-may-serve", is: true}]
#         reason: "Only full members can run."
#       - id: "secret"
#         condition: {match: "all", tests: [{fact: "secret-ballot", is: true}]}
#         reason: "Elections are by secret ballot."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "candidate-votes"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "votes-cast"}}
#         reason: "It takes a simple majority of the votes cast."
#     standard: "meetings.fairgarden.org/policies/elections"
package handbook["11th.garden"].policies["electing-the-executive-body"]

import rego.v1

# METADATA
# title: "Electing the Executive Body"
# description: >-
#   A nominee is elected to the Executive Body only if all of these are true:
#
#   (a) they were nominated and seconded;
#
#   (b) they are a full member holding no other position;
#
#   (c) the vote was by secret ballot;
#
#   (d) the number of votes for them is more than 50% of the votes cast.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "nominated"
#     - "candidate-may-serve"
#     - "secret-ballot"
#     - "candidate-votes"
#     - "votes-cast"
#   terms:
#     - "month"
#   standard: "meetings.fairgarden.org/policies/elections"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# The month of the election
	"month": ["october"],
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# nominated: whether they were nominated and seconded; true or false
# candidate-may-serve: whether they are a full member holding no other position;
# true or false
# secret-ballot: whether the vote was by secret ballot; true or false
# candidate-votes: the number of votes for them; a number
# votes-cast: the number of votes cast; a number
told_fact("nominated") := input.facts.nominated if is_boolean(input.facts.nominated)

told_fact("candidate-may-serve") := input.facts["candidate-may-serve"] if is_boolean(input.facts["candidate-may-serve"])

told_fact("secret-ballot") := input.facts["secret-ballot"] if is_boolean(input.facts["secret-ballot"])

told_fact("candidate-votes") := input.facts["candidate-votes"] if is_number(input.facts["candidate-votes"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

fact_pairs contains [id, value] if {
	some id in ["nominated", "candidate-may-serve", "secret-ballot", "candidate-votes", "votes-cast"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["nominated", "candidate-may-serve", "secret-ballot", "candidate-votes", "votes-cast"]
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

# (a) they were nominated and seconded
met contains "nominated" if facts.nominated == true

# (b) they are a full member holding no other position
met contains "eligible" if facts["candidate-may-serve"] == true

# (c) the vote was by secret ballot
met contains "secret" if facts["secret-ballot"] == true

# (d) the number of votes for them is more than 50% of the votes cast
met contains "majority" if hundredths(facts["candidate-votes"]) * 2 > 1 * hundredths(facts["votes-cast"])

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
#     nominated: "They were nominated in September, and seconded."
#     eligible: "Only full members can run."
#     secret: "Elections are by secret ballot."
#     majority: "It takes a simple majority of the votes cast."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
