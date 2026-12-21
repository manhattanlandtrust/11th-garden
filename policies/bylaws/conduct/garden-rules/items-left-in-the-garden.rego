# METADATA
# title: "Items left in the garden"
# description: >-
#   Whatever is brought in belongs to the garden, and clutter goes,
#   after fair warning.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#items-left-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "items-left-in-the-garden"
#     title: "Items left in the garden"
#     comments: "file://./comments.md#items-left-in-the-garden"
#     kind: "permission"
#     topic: "spaces"
#     subject: "The members"
#     action: "remove something left in the garden"
#     facts:
#       - id: "left-overnight"
#         type: "yes-no"
#         label: "it was left overnight"
#         negative: "it was not left overnight"
#       - id: "warnings"
#         type: "number"
#         label: "the number of warnings given to whoever brought it"
#       - id: "members-voted"
#         type: "yes-no"
#         label: "the members voted to remove it"
#         negative: "the members have not voted on it"
#     requirements:
#       - id: "overnight"
#         condition: {match: "all", tests: [{fact: "left-overnight", is: true}]}
#         reason: "Only what was left overnight."
#       - id: "warned"
#         condition:
#           match: "all"
#           tests: [{fact: "warnings", compare: "at-least", to: {number: 3}}]
#         reason: "Whoever brought it in gets three warnings to take it
#           away first."
#       - id: "voted"
#         condition: {match: "all", tests: [{fact: "members-voted", is: true}]}
#         reason: "The membership votes on removing it."
#     standard: "operations.fairgarden.org/policies/abandoned-items"
package handbook["11th.garden"].policies["items-left-in-the-garden"]

import rego.v1

# METADATA
# title: "Items left in the garden"
# description: >-
#   The members may remove something left in the garden only
#   if all of these are true:
#
#   (a) it was left overnight;
#
#   (b) the number of warnings given to whoever brought it is at least 3;
#
#   (c) the members voted to remove it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "left-overnight"
#     - "warnings"
#     - "members-voted"
#   standard: "operations.fairgarden.org/policies/abandoned-items"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# left-overnight: whether it was left overnight; true or false
# warnings: the number of warnings given to whoever brought it; a number
# members-voted: whether the members voted to remove it; true or false
told_fact("left-overnight") := input.facts["left-overnight"] if is_boolean(input.facts["left-overnight"])

told_fact("warnings") := input.facts.warnings if is_number(input.facts.warnings)

told_fact("members-voted") := input.facts["members-voted"] if is_boolean(input.facts["members-voted"])

fact_pairs contains [id, value] if {
	some id in ["left-overnight", "warnings", "members-voted"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["left-overnight", "warnings", "members-voted"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was left overnight
met contains "overnight" if facts["left-overnight"] == true

# (b) the number of warnings given to whoever brought it is at least 3
met contains "warned" if facts.warnings >= 3

# (c) the members voted to remove it
met contains "voted" if facts["members-voted"] == true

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
#     overnight: "Only what was left overnight."
#     warned: "Whoever brought it in gets three warnings to take it away first."
#     voted: "The membership votes on removing it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"items-left-in-the-garden": {
		"says": "Remove something left in the garden",
		"outcome": "membership-2",
		"label": "the members",
		"authority": "membership",
	},
}
