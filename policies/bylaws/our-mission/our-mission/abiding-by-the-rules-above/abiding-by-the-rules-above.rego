# METADATA
# title: "Keeping to the rules above the garden’s own"
# description: >-
#   The garden is on land the Manhattan Land Trust holds for it,
#   under a license, in a city with laws of its own.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-to-the-rules-above-the-gardens-own"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "abiding-by-the-rules-above"
#     title: "Keeping to the rules above the garden’s own"
#     comments: "file://./comments.md#keeping-to-the-rules-above-the-gardens-own"
#     kind: "permission"
#     topic: "other"
#     subject: "Something the garden does"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "keeps-the-bylaws"
#         type: "yes-no"
#         label: "it keeps to these by-laws"
#         negative: "it goes against these by-laws"
#       - id: "keeps-the-license"
#         type: "yes-no"
#         label: "it keeps to the MLT license agreement"
#         negative: "it goes against the MLT license agreement"
#       - id: "lawful"
#         type: "yes-no"
#         label: "it keeps to the city’s, the state’s and federal law"
#         negative: "it breaks a law"
#     requirements:
#       - id: "by-laws"
#         condition:
#           match: "all"
#           tests: [{fact: "keeps-the-bylaws", is: true}]
#         reason: "It keeps to these by-laws."
#       - id: "license"
#         condition:
#           match: "all"
#           tests: [{fact: "keeps-the-license", is: true}]
#         reason: "It keeps to every article of the MLT license agreement."
#       - id: "lawful"
#         condition: {match: "all", tests: [{fact: "lawful", is: true}]}
#         reason: "It keeps to every city, state and federal law that applies."
#     standard: "procedure.fairgarden.org/policies/compliance"
package handbook["11th.garden"].policies["abiding-by-the-rules-above"]

import rego.v1

# METADATA
# title: "Keeping to the rules above the garden’s own"
# description: >-
#   Something the garden does is allowed only if all of these are true:
#
#   (a) it keeps to these by-laws;
#
#   (b) it keeps to the MLT license agreement;
#
#   (c) it keeps to the city’s, the state’s and federal law.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "keeps-the-bylaws"
#     - "keeps-the-license"
#     - "lawful"
#   standard: "procedure.fairgarden.org/policies/compliance"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# keeps-the-bylaws: whether it keeps to these by-laws; true or false
# keeps-the-license: whether it keeps to the MLT license agreement;
# true or false
# lawful: whether it keeps to the city’s, the state’s and federal law;
# true or false
told_fact("keeps-the-bylaws") := input.facts["keeps-the-bylaws"] if is_boolean(input.facts["keeps-the-bylaws"])

told_fact("keeps-the-license") := input.facts["keeps-the-license"] if is_boolean(input.facts["keeps-the-license"])

told_fact("lawful") := input.facts.lawful if is_boolean(input.facts.lawful)

fact_pairs contains [id, value] if {
	some id in ["keeps-the-bylaws", "keeps-the-license", "lawful"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["keeps-the-bylaws", "keeps-the-license", "lawful"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it keeps to these by-laws
met contains "by-laws" if facts["keeps-the-bylaws"] == true

# (b) it keeps to the MLT license agreement
met contains "license" if facts["keeps-the-license"] == true

# (c) it keeps to the city’s, the state’s and federal law
met contains "lawful" if facts.lawful == true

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
#     "by-laws": "It keeps to these by-laws."
#     license: "It keeps to every article of the MLT license agreement."
#     lawful: "It keeps to every city, state and federal law that applies."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
