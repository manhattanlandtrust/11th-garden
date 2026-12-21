# METADATA
# title: "Being in the garden"
# description: >-
#   The garden is open to all during posted hours;
#   after them, only with someone who holds a key.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#being-in-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "being-in-the-garden"
#     title: "Being in the garden"
#     comments: "file://./comments.md#being-in-the-garden"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Someone"
#     action: "be in the garden"
#     facts:
#       - id: "during-open-hours"
#         type: "yes-no"
#         label: "it is during posted hours"
#         negative: "it is outside posted hours"
#       - id: "has-a-key"
#         type: "yes-no"
#         label: "they hold a key"
#         negative: "they hold no key"
#       - id: "is-member"
#         type: "yes-no"
#         label: "a member with a key is with them"
#         negative: "no member with a key is with them"
#     requirements:
#       - id: "open-or-with-a-member"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "during-open-hours", is: true}
#             - {fact: "has-a-key", is: true}
#             - {fact: "is-member", is: true}
#         reason: "Outside posted hours, someone without a key is there only
#           with a member who has one."
#     standard: "membership.fairgarden.org/policies/access"
package handbook["11th.garden"].policies["being-in-the-garden"]

import rego.v1

# METADATA
# title: "Being in the garden"
# description: >-
#   Someone may be in the garden only if at least one of these is true:
#     (i) it is during posted hours;
#     (ii) they hold a key;
#     (iii) a member with a key is with them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "during-open-hours"
#     - "has-a-key"
#     - "is-member"
#   standard: "membership.fairgarden.org/policies/access"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# during-open-hours: whether it is during posted hours; true or false
# has-a-key: whether they hold a key; true or false
# is-member: whether a member with a key is with them; true or false
told_fact("during-open-hours") := input.facts["during-open-hours"] if is_boolean(input.facts["during-open-hours"])

told_fact("has-a-key") := input.facts["has-a-key"] if is_boolean(input.facts["has-a-key"])

told_fact("is-member") := input.facts["is-member"] if is_boolean(input.facts["is-member"])

fact_pairs contains [id, value] if {
	some id in ["during-open-hours", "has-a-key", "is-member"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["during-open-hours", "has-a-key", "is-member"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) it is during posted hours;
#       (ii) they hold a key;
#       (iii) a member with a key is with them
met contains "open-or-with-a-member" if facts["during-open-hours"] == true

met contains "open-or-with-a-member" if facts["has-a-key"] == true

met contains "open-or-with-a-member" if facts["is-member"] == true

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
#     "open-or-with-a-member": "Outside posted hours,
#       someone without a key is there only with a member who has one."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
