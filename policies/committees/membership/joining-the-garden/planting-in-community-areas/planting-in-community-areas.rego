# METADATA
# title: "Planting in community areas"
# description: >-
#   The garden’s shared ground changes only as the full members agree.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#planting-in-community-areas"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "planting-in-community-areas"
#     title: "Planting in community areas"
#     comments: "file://./comments.md#planting-in-community-areas"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Someone"
#     action: "plant in an unclaimed community area"
#     facts:
#       - id: "planting-approved"
#         type: "yes-no"
#         label: "the full members approved it"
#         negative: "the full members have not approved it"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests: [{fact: "planting-approved", is: true}]
#         reason: "Planting in unclaimed community areas requires full
#           member approval."
#     standard: "operations.fairgarden.org/policies/planting-approval"
package handbook["11th.garden"].policies["planting-in-community-areas"]

import rego.v1

# METADATA
# title: "Planting in community areas"
# description: >-
#   Someone may plant in an unclaimed community area only
#   if the full members approved it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "planting-approved"
#   standard: "operations.fairgarden.org/policies/planting-approval"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# planting-approved: whether the full members approved it; true or false
told_fact("planting-approved") := input.facts["planting-approved"] if is_boolean(input.facts["planting-approved"])

fact_pairs contains ["planting-approved", value] if value := told_fact("planting-approved")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["planting-approved"] if not "planting-approved" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the full members approved it
met contains "approved" if facts["planting-approved"] == true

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
#     approved: "Planting in unclaimed community areas requires full
#       member approval."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
