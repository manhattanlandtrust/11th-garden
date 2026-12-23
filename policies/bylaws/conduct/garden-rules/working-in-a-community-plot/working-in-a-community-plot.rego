# METADATA
# title: "Working in a community plot"
# description: >-
#   Anyone in the garden can grow something, with a plot of their own
#   or without.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#working-in-a-community-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "working-in-a-community-plot"
#     title: "Working in a community plot"
#     comments: "file://./comments.md#working-in-a-community-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Someone"
#     action: "work in a community plot"
#     facts:
#       - id: "is-a-member"
#         type: "yes-no"
#         label: "they are a member who wishes to work in the garden"
#         negative: "they are not a member"
#     requirements:
#       - id: "is-a-member"
#         condition: {match: "all", tests: [{fact: "is-a-member", is: true}]}
#         reason: "Community plots are open to any members
#           who wish to work in the garden."
package handbook["11th.garden"].policies["working-in-a-community-plot"]

import rego.v1

# METADATA
# title: "Working in a community plot"
# description: >-
#   Someone may work in a community plot only if they are a member
#   who wishes to work in the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "is-a-member"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# is-a-member: whether they are a member who wishes to work in the garden;
# true or false
told_fact("is-a-member") := input.facts["is-a-member"] if is_boolean(input.facts["is-a-member"])

fact_pairs contains ["is-a-member", value] if value := told_fact("is-a-member")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["is-a-member"] if not "is-a-member" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are a member who wishes to work in the garden
met contains "is-a-member" if facts["is-a-member"] == true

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
#     "is-a-member": "Community plots are open to any members
#       who wish to work in the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
