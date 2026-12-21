# METADATA
# title: "Taking part in a meeting"
# description: >-
#   Anyone may come and be heard at the garden’s meetings;
#   only full members vote.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#taking-part-in-a-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "taking-part-in-a-meeting"
#     title: "Taking part in a meeting"
#     comments: "file://./comments.md#taking-part-in-a-meeting"
#     kind: "permission"
#     topic: "meetings"
#     subject: "Someone"
#     action: "take part in a garden meeting"
#     facts:
#       - id: "follows-posted-rules"
#         type: "yes-no"
#         label: "they keep to the posted garden rules"
#         negative: "they are breaking the posted garden rules"
#     requirements:
#       - id: "reads-the-rules"
#         condition:
#           match: "all"
#           tests: [{fact: "follows-posted-rules", is: true}]
#         reason: "Everyone keeps to the posted garden rules."
#     standard: "meetings.fairgarden.org/policies/participation"
package handbook["11th.garden"].policies["taking-part-in-a-meeting"]

import rego.v1

# METADATA
# title: "Taking part in a meeting"
# description: >-
#   Someone may take part in a garden meeting only
#   if they keep to the posted garden rules.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "follows-posted-rules"
#   standard: "meetings.fairgarden.org/policies/participation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# follows-posted-rules: whether they keep to the posted garden rules;
# true or false
told_fact("follows-posted-rules") := input.facts["follows-posted-rules"] if {
	is_boolean(input.facts["follows-posted-rules"])
}

fact_pairs contains ["follows-posted-rules", value] if value := told_fact("follows-posted-rules")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["follows-posted-rules"] if not "follows-posted-rules" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they keep to the posted garden rules
met contains "reads-the-rules" if facts["follows-posted-rules"] == true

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
#     "reads-the-rules": "Everyone keeps to the posted garden rules."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
