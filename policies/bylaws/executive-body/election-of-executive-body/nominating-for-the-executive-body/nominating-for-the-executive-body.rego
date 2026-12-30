# METADATA
# title: "Nominating for the Executive Body"
# description: >-
#   Anyone voting can put a name forward, with someone else’s support.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#nominating-for-the-executive-body"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "nominating-for-the-executive-body"
#     title: "Nominating for the Executive Body"
#     comments: "file://./comments.md#nominating-for-the-executive-body"
#     kind: "permission"
#     topic: "officers"
#     subject: "A nomination for the Executive Body"
#     action: "stand"
#     terms:
#       - id: "month"
#         label: "The month of the nominations"
#         type: "months"
#         value: ["september"]
#     facts:
#       - id: "at-the-nominating-meeting"
#         type: "yes-no"
#         label: "it was made at the September general meeting"
#         negative: "it was made at another time"
#       - id: "for-a-vacancy"
#         type: "yes-no"
#         label: "it fills a vacancy, at the next general meeting after it"
#         negative: "it is not for a vacancy"
#       - id: "seconded"
#         type: "yes-no"
#         label: "another voting member seconded it"
#         negative: "nobody seconded it"
#       - id: "candidate-may-serve"
#         type: "yes-no"
#         label: "the nominee is a full member holding no other position"
#         negative: "the nominee is not a full member,
#           or holds another position"
#     requirements:
#       - id: "september"
#         condition:
#           match: "all"
#           tests: [{fact: "at-the-nominating-meeting", is: true}]
#         unless: {match: "all", tests: [{fact: "for-a-vacancy", is: true}]}
#         reason: "Nominations are made at the September general meeting;
#           for a vacancy, at the next general meeting."
#       - id: "seconded"
#         condition: {match: "all", tests: [{fact: "seconded", is: true}]}
#         reason: "Another voting member seconds it."
#       - id: "full-member"
#         condition:
#           match: "all"
#           tests: [{fact: "candidate-may-serve", is: true}]
#         reason: "Only full members can run."
#     standard: "meetings.fairgarden.org/policies/nominations"
package handbook["11th.garden"].policies["nominating-for-the-executive-body"]

import rego.v1

# METADATA
# title: "Nominating for the Executive Body"
# description: >-
#   A nomination for the Executive Body may stand only if all of these are true:
#
#   (a) it was made at the September general meeting, unless it fills a vacancy,
#   at the next general meeting after it;
#
#   (b) another voting member seconded it;
#
#   (c) the nominee is a full member holding no other position.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "at-the-nominating-meeting"
#     - "for-a-vacancy"
#     - "seconded"
#     - "candidate-may-serve"
#   terms:
#     - "month"
#   standard: "meetings.fairgarden.org/policies/nominations"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# The month of the nominations
	"month": ["september"],
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# at-the-nominating-meeting: whether it was made at the September general
# meeting; true or false
# for-a-vacancy: whether it fills a vacancy, at the next general meeting after
# it; true or false
# seconded: whether another voting member seconded it; true or false
# candidate-may-serve: whether the nominee is a full member holding no other
# position; true or false
told_fact("at-the-nominating-meeting") := input.facts["at-the-nominating-meeting"] if {
	is_boolean(input.facts["at-the-nominating-meeting"])
}

told_fact("for-a-vacancy") := input.facts["for-a-vacancy"] if is_boolean(input.facts["for-a-vacancy"])

told_fact("seconded") := input.facts.seconded if is_boolean(input.facts.seconded)

told_fact("candidate-may-serve") := input.facts["candidate-may-serve"] if is_boolean(input.facts["candidate-may-serve"])

fact_pairs contains [id, value] if {
	some id in ["at-the-nominating-meeting", "for-a-vacancy", "seconded", "candidate-may-serve"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["at-the-nominating-meeting", "for-a-vacancy", "seconded", "candidate-may-serve"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was made at the September general meeting, unless it fills a vacancy,
#     at the next general meeting after it
met contains "september" if facts["at-the-nominating-meeting"] == true

# (b) another voting member seconded it
met contains "seconded" if facts.seconded == true

# (c) the nominee is a full member holding no other position
met contains "full-member" if facts["candidate-may-serve"] == true

# When (a) is not asked.
waived contains "september" if facts["for-a-vacancy"] == true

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
#     september: "Nominations are made at the September general meeting;
#       for a vacancy, at the next general meeting."
#     seconded: "Another voting member seconds it."
#     "full-member": "Only full members can run."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
