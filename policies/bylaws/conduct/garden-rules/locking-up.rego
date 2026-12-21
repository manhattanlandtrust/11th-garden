# METADATA
# title: "Locking up"
# description: "The garden is never left open."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#locking-up"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "locking-up"
#     title: "Locking up"
#     comments: "file://./comments.md#locking-up"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member leaving the garden last"
#     verb: "is"
#     action: "leaving it as they should"
#     facts:
#       - id: "gate-locked"
#         type: "yes-no"
#         label: "they locked the gate"
#         negative: "they left the gate unlocked"
#       - id: "property-secured"
#         type: "yes-no"
#         label: "they secured the garden property"
#         negative: "they left the garden property unsecured"
#     requirements:
#       - id: "locked"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "gate-locked", is: true}
#             - {fact: "property-secured", is: true}
#         reason: "Lock the garden gate and secure the garden property
#           when leaving."
#     standard: "operations.fairgarden.org/policies/locking-up"
package handbook["11th.garden"].policies["locking-up"]

import rego.v1

# METADATA
# title: "Locking up"
# description: >-
#   A member leaving the garden last is leaving it as they should only
#   if all of these are true:
#     (i) they locked the gate;
#     (ii) they secured the garden property.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "gate-locked"
#     - "property-secured"
#   standard: "operations.fairgarden.org/policies/locking-up"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# gate-locked: whether they locked the gate; true or false
# property-secured: whether they secured the garden property; true or false
told_fact("gate-locked") := input.facts["gate-locked"] if is_boolean(input.facts["gate-locked"])

told_fact("property-secured") := input.facts["property-secured"] if is_boolean(input.facts["property-secured"])

fact_pairs contains [id, value] if {
	some id in ["gate-locked", "property-secured"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["gate-locked", "property-secured"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) they locked the gate;
#       (ii) they secured the garden property
met contains "locked" if {
	facts["gate-locked"] == true
	facts["property-secured"] == true
}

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
#     locked: "Lock the garden gate and secure the garden property
#       when leaving."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
