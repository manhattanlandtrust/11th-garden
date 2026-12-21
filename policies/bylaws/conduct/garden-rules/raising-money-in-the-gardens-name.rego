# METADATA
# title: "Raising money in the garden’s name"
# description: >-
#   Money raised for the garden reaches it, and everyone can see how much.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#raising-money-in-the-gardens-name"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "raising-money-in-the-gardens-name"
#     title: "Raising money in the garden’s name"
#     comments: "file://./comments.md#raising-money-in-the-gardens-name"
#     kind: "permission"
#     topic: "money"
#     subject: "Someone"
#     action: "raise money in the garden’s name"
#     facts:
#       - id: "approved"
#         type: "yes-no"
#         label: "they have permission"
#         negative: "they have no permission"
#       - id: "results-reported"
#         type: "yes-no"
#         label: "they report the results to the Executive Body"
#         negative: "they do not report the results"
#     requirements:
#       - id: "permission"
#         condition: {match: "all", tests: [{fact: "approved", is: true}]}
#         reason: "With permission first."
#       - id: "reported"
#         condition:
#           match: "all"
#           tests: [{fact: "results-reported", is: true}]
#         reason: "And reporting the results to the Executive Body."
#     standard: "events.fairgarden.org/policies/fundraising"
package handbook["11th.garden"].policies["raising-money-in-the-gardens-name"]

import rego.v1

# METADATA
# title: "Raising money in the garden’s name"
# description: >-
#   Someone may raise money in the garden’s name only if all of these are true:
#
#   (a) they have permission;
#
#   (b) they report the results to the Executive Body.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "approved"
#     - "results-reported"
#   standard: "events.fairgarden.org/policies/fundraising"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# approved: whether they have permission; true or false
# results-reported: whether they report the results to the Executive Body;
# true or false
told_fact("approved") := input.facts.approved if is_boolean(input.facts.approved)

told_fact("results-reported") := input.facts["results-reported"] if is_boolean(input.facts["results-reported"])

fact_pairs contains [id, value] if {
	some id in ["approved", "results-reported"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["approved", "results-reported"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they have permission
met contains "permission" if facts.approved == true

# (b) they report the results to the Executive Body
met contains "reported" if facts["results-reported"] == true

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
#     permission: "With permission first."
#     reported: "And reporting the results to the Executive Body."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
