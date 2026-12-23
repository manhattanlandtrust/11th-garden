# METADATA
# title: "Appealing a suspension"
# description: >-
#   A suspended member can always ask the Executive Body to look again.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#appealing-a-suspension"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "appealing-a-suspension"
#     title: "Appealing a suspension"
#     comments: "file://./comments.md#appealing-a-suspension"
#     kind: "permission"
#     topic: "grievances"
#     subject: "A suspension"
#     verb: "is"
#     action: "reversed"
#     facts:
#       - id: "appealed"
#         type: "yes-no"
#         label: "the member appealed to the Chair or the Grievance Coordinator"
#         negative: "the member has not appealed"
#       - id: "executive-voted-to-reverse"
#         type: "yes-no"
#         label: "the Executive Body voted to reverse it"
#         negative: "the Executive Body has not voted to reverse it"
#     requirements:
#       - id: "appealed"
#         condition: {match: "all", tests: [{fact: "appealed", is: true}]}
#         reason: "The member appeals to the Chair
#           or the Grievance Coordinator."
#       - id: "voted"
#         condition:
#           match: "all"
#           tests: [{fact: "executive-voted-to-reverse", is: true}]
#         reason: "The Executive Body reverses it by voting;
#           until then the member stays suspended."
#     standard: "membership.fairgarden.org/policies/appeals"
package handbook["11th.garden"].policies["appealing-a-suspension"]

import rego.v1

# METADATA
# title: "Appealing a suspension"
# description: >-
#   A suspension is reversed only if all of these are true:
#
#   (a) the member appealed to the Chair or the Grievance Coordinator;
#
#   (b) the Executive Body voted to reverse it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "appealed"
#     - "executive-voted-to-reverse"
#   standard: "membership.fairgarden.org/policies/appeals"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# appealed: whether the member appealed to the Chair
# or the Grievance Coordinator; true or false
# executive-voted-to-reverse: whether the Executive Body voted to reverse it;
# true or false
told_fact("appealed") := input.facts.appealed if is_boolean(input.facts.appealed)

told_fact("executive-voted-to-reverse") := input.facts["executive-voted-to-reverse"] if {
	is_boolean(input.facts["executive-voted-to-reverse"])
}

fact_pairs contains [id, value] if {
	some id in ["appealed", "executive-voted-to-reverse"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["appealed", "executive-voted-to-reverse"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the member appealed to the Chair or the Grievance Coordinator
met contains "appealed" if facts.appealed == true

# (b) the Executive Body voted to reverse it
met contains "voted" if facts["executive-voted-to-reverse"] == true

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
#     appealed: "The member appeals to the Chair or the Grievance Coordinator."
#     voted: "The Executive Body reverses it by voting;
#       until then the member stays suspended."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
