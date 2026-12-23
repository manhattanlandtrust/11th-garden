# METADATA
# title: "Pets in the garden"
# description: >-
#   Pets are welcome, under control, and never use the garden as a toilet.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#pets-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "pets-in-the-garden"
#     title: "Pets in the garden"
#     comments: "file://./comments.md#pets-in-the-garden"
#     kind: "permission"
#     topic: "safety"
#     subject: "A pet"
#     action: "be in the garden"
#     facts:
#       - id: "on-a-leash"
#         type: "yes-no"
#         label: "it is on a leash"
#         negative: "it is off its leash"
#       - id: "cleans-up"
#         type: "yes-no"
#         label: "it uses the curb outside the garden"
#         negative: "it relieves itself in the garden"
#     requirements:
#       - id: "leash"
#         condition: {match: "all", tests: [{fact: "on-a-leash", is: true}]}
#         reason: "Pets must be kept on a leash at all times."
#       - id: "curb"
#         condition: {match: "all", tests: [{fact: "cleans-up", is: true}]}
#         reason: "Pets use the curb outside the garden."
#     standard: "operations.fairgarden.org/policies/animals"
package handbook["11th.garden"].policies["pets-in-the-garden"]

import rego.v1

# METADATA
# title: "Pets in the garden"
# description: >-
#   A pet may be in the garden only if all of these are true:
#
#   (a) it is on a leash;
#
#   (b) it uses the curb outside the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "on-a-leash"
#     - "cleans-up"
#   standard: "operations.fairgarden.org/policies/animals"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# on-a-leash: whether it is on a leash; true or false
# cleans-up: whether it uses the curb outside the garden; true or false
told_fact("on-a-leash") := input.facts["on-a-leash"] if is_boolean(input.facts["on-a-leash"])

told_fact("cleans-up") := input.facts["cleans-up"] if is_boolean(input.facts["cleans-up"])

fact_pairs contains [id, value] if {
	some id in ["on-a-leash", "cleans-up"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["on-a-leash", "cleans-up"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is on a leash
met contains "leash" if facts["on-a-leash"] == true

# (b) it uses the curb outside the garden
met contains "curb" if facts["cleans-up"] == true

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
#     leash: "Pets must be kept on a leash at all times."
#     curb: "Pets use the curb outside the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
