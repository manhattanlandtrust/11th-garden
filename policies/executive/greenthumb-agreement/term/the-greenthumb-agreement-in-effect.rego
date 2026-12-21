# METADATA
# title: "The GreenThumb agreement in effect"
# description: "GreenThumb’s support lasts as long as the agreement does."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-greenthumb-agreement-in-effect"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-greenthumb-agreement-in-effect"
#     title: "The GreenThumb agreement in effect"
#     comments: "file://./comments.md#the-greenthumb-agreement-in-effect"
#     kind: "permission"
#     topic: "other"
#     subject: "The GreenThumb agreement"
#     verb: "is"
#     action: "in effect"
#     facts:
#       - id: "before-expiry"
#         type: "yes-no"
#         label: "it is before January 1, 2025"
#         negative: "it is January 1, 2025 or later"
#       - id: "terminated"
#         type: "yes-no"
#         label: "a party ended it"
#         negative: "nobody ended it"
#     requirements:
#       - id: "in-term"
#         condition: {match: "all", tests: [{fact: "before-expiry", is: true}]}
#         reason: "It ran from March 13, 2022 to December 31, 2024."
#       - id: "not-ended"
#         condition: {match: "all", tests: [{fact: "terminated", is: false}]}
#         reason: "Either party can end it sooner, on 30 days’ written notice."
package handbook["11th.garden"].policies["the-greenthumb-agreement-in-effect"]

import rego.v1

# METADATA
# title: "The GreenThumb agreement in effect"
# description: >-
#   The GreenThumb agreement is in effect only if all of these are true:
#
#   (a) it is before January 1, 2025;
#
#   (b) nobody ended it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "before-expiry"
#     - "terminated"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "the-greenthumb-agreement-in-effect"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# before-expiry: whether it is before January 1, 2025; true or false
# terminated: whether a party ended it; true or false
told_fact("before-expiry") := input.facts["before-expiry"] if is_boolean(input.facts["before-expiry"])

told_fact("terminated") := input.facts.terminated if is_boolean(input.facts.terminated)

fact_pairs contains [id, value] if {
	some id in ["before-expiry", "terminated"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["before-expiry", "terminated"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is before January 1, 2025
met contains "in-term" if facts["before-expiry"] == true

# (b) nobody ended it
met contains "not-ended" if facts.terminated == false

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
#     "in-term": "It ran from March 13, 2022 to December 31, 2024."
#     "not-ended": "Either party can end it sooner, on 30 days’ written notice."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
