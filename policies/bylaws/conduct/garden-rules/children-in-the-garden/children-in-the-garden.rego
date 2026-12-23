# METADATA
# title: "Children in the garden"
# description: "Children are welcome, and someone is always looking after them."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#children-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "children-in-the-garden"
#     title: "Children in the garden"
#     comments: "file://./comments.md#children-in-the-garden"
#     kind: "permission"
#     topic: "safety"
#     subject: "A child"
#     action: "be in the garden"
#     facts:
#       - id: "guardian-present"
#         type: "yes-no"
#         label: "a parent or guardian is with them"
#         negative: "no parent or guardian is with them"
#     requirements:
#       - id: "with-a-grown-up"
#         condition:
#           match: "all"
#           tests: [{fact: "guardian-present", is: true}]
#         reason: "All children are accompanied by a parent
#           or guardian at all times."
#     standard: "operations.fairgarden.org/policies/children"
package handbook["11th.garden"].policies["children-in-the-garden"]

import rego.v1

# METADATA
# title: "Children in the garden"
# description: >-
#   A child may be in the garden only if a parent or guardian is with them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "guardian-present"
#   standard: "operations.fairgarden.org/policies/children"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# guardian-present: whether a parent or guardian is with them; true or false
told_fact("guardian-present") := input.facts["guardian-present"] if is_boolean(input.facts["guardian-present"])

fact_pairs contains ["guardian-present", value] if value := told_fact("guardian-present")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["guardian-present"] if not "guardian-present" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) a parent or guardian is with them
met contains "with-a-grown-up" if facts["guardian-present"] == true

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
#     "with-a-grown-up": "All children are accompanied by a parent
#       or guardian at all times."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
