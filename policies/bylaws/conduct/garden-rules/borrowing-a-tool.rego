# METADATA
# title: "Borrowing a tool"
# description: "The garden’s tools stay in the garden, for everyone."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#borrowing-a-tool"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "borrowing-a-tool"
#     title: "Borrowing a tool"
#     comments: "file://./comments.md#borrowing-a-tool"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "borrow a garden tool"
#     facts:
#       - id: "leaves-the-space"
#         type: "yes-no"
#         label: "they would take it out of the garden"
#         negative: "it stays in the garden"
#       - id: "cleared"
#         type: "yes-no"
#         label: "the head of Operations and Maintenance cleared it"
#         negative: "nobody cleared it"
#     requirements:
#       - id: "stays"
#         condition:
#           match: "all"
#           tests: [{fact: "leaves-the-space", is: false}]
#         reason: "Tools may not be removed from the garden."
#       - id: "cleared"
#         condition: {match: "all", tests: [{fact: "cleared", is: true}]}
#         reason: "Borrowing tools is cleared through the head of the Operations
#           and Maintenance Committee."
#     standard: "operations.fairgarden.org/policies/resource-lending"
package handbook["11th.garden"].policies["borrowing-a-tool"]

import rego.v1

# METADATA
# title: "Borrowing a tool"
# description: >-
#   A member may borrow a garden tool only if all of these are true:
#
#   (a) it stays in the garden;
#
#   (b) the head of Operations and Maintenance cleared it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "leaves-the-space"
#     - "cleared"
#   standard: "operations.fairgarden.org/policies/resource-lending"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# leaves-the-space: whether they would take it out of the garden; true or false
# cleared: whether the head of Operations and Maintenance cleared it;
# true or false
told_fact("leaves-the-space") := input.facts["leaves-the-space"] if is_boolean(input.facts["leaves-the-space"])

told_fact("cleared") := input.facts.cleared if is_boolean(input.facts.cleared)

fact_pairs contains [id, value] if {
	some id in ["leaves-the-space", "cleared"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["leaves-the-space", "cleared"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it stays in the garden
met contains "stays" if facts["leaves-the-space"] == false

# (b) the head of Operations and Maintenance cleared it
met contains "cleared" if facts.cleared == true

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
#     stays: "Tools may not be removed from the garden."
#     cleared: "Borrowing tools is cleared through the head of the Operations
#       and Maintenance Committee."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
