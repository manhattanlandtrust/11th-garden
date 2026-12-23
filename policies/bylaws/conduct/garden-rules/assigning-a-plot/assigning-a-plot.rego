# METADATA
# title: "Assigning a plot"
# description: >-
#   Plots go to full members in the order they asked, and nobody hands one on.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#assigning-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "assigning-a-plot"
#     title: "Assigning a plot"
#     comments: "file://./comments.md#assigning-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "be given a plot"
#     facts:
#       - id: "eligible-for-it"
#         type: "yes-no"
#         label: "they are a full member"
#         negative: "they are not a full member"
#       - id: "next-in-line"
#         type: "yes-no"
#         label: "they are the next name on the waiting list"
#         negative: "someone is ahead of them on the waiting list"
#       - id: "resource-approved"
#         type: "yes-no"
#         label: "the Executive Body approved it"
#         negative: "the Executive Body has not approved it"
#     requirements:
#       - id: "full"
#         condition:
#           match: "all"
#           tests: [{fact: "eligible-for-it", is: true}]
#         reason: "Full members are eligible for a plot."
#       - id: "next"
#         condition: {match: "all", tests: [{fact: "next-in-line", is: true}]}
#         reason: "A vacant plot goes to the next name on the chronological
#           waiting list. No one can give a plot or a bed to anyone."
#       - id: "approved"
#         condition:
#           match: "all"
#           tests: [{fact: "resource-approved", is: true}]
#         reason: "The Executive Body approves each one."
#     standard: "operations.fairgarden.org/policies/resource-allocation"
package handbook["11th.garden"].policies["assigning-a-plot"]

import rego.v1

# METADATA
# title: "Assigning a plot"
# description: >-
#   A member may be given a plot only if all of these are true:
#
#   (a) they are a full member;
#
#   (b) they are the next name on the waiting list;
#
#   (c) the Executive Body approved it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "eligible-for-it"
#     - "next-in-line"
#     - "resource-approved"
#   standard: "operations.fairgarden.org/policies/resource-allocation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# eligible-for-it: whether they are a full member; true or false
# next-in-line: whether they are the next name on the waiting list;
# true or false
# resource-approved: whether the Executive Body approved it; true or false
told_fact("eligible-for-it") := input.facts["eligible-for-it"] if is_boolean(input.facts["eligible-for-it"])

told_fact("next-in-line") := input.facts["next-in-line"] if is_boolean(input.facts["next-in-line"])

told_fact("resource-approved") := input.facts["resource-approved"] if is_boolean(input.facts["resource-approved"])

fact_pairs contains [id, value] if {
	some id in ["eligible-for-it", "next-in-line", "resource-approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["eligible-for-it", "next-in-line", "resource-approved"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are a full member
met contains "full" if facts["eligible-for-it"] == true

# (b) they are the next name on the waiting list
met contains "next" if facts["next-in-line"] == true

# (c) the Executive Body approved it
met contains "approved" if facts["resource-approved"] == true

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
#     full: "Full members are eligible for a plot."
#     next: "A vacant plot goes to the next name on the chronological waiting
#       list. No one can give a plot or a bed to anyone."
#     approved: "The Executive Body approves each one."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
