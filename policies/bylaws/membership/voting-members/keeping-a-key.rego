# METADATA
# title: "Keeping a key"
# description: >-
#   A key opens the garden for everyone; it is never copied or handed on,
#   and a lost one is paid for.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-a-key"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-a-key"
#     title: "Keeping a key"
#     comments: "file://./comments.md#keeping-a-key"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member with a key"
#     action: "keep it"
#     facts:
#       - id: "copied-or-handed-on"
#         type: "yes-no"
#         label: "they copied it, or gave it to someone"
#         negative: "they have kept it to themselves"
#       - id: "lost-one"
#         type: "yes-no"
#         label: "they lost a key"
#         negative: "they never lost a key"
#       - id: "paid-for-lost"
#         type: "yes-no"
#         label: "they paid for the lost key"
#         negative: "they have not paid for the lost key"
#     requirements:
#       - id: "not-copied"
#         condition:
#           match: "all"
#           tests: [{fact: "copied-or-handed-on", is: false}]
#         reason: "Keys are never copied or handed to anyone."
#       - id: "lost-paid-for"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "lost-one", is: false}
#             - {fact: "paid-for-lost", is: true}
#         reason: "Whoever lost a key pays for it."
#     standard: "operations.fairgarden.org/policies/key-care"
package handbook["11th.garden"].policies["keeping-a-key"]

import rego.v1

# METADATA
# title: "Keeping a key"
# description: >-
#   A member with a key may keep it only if all of these are true:
#
#   (a) they have kept it to themselves;
#
#   (b) at least one of these is true:
#         (i) they never lost a key;
#         (ii) they paid for the lost key.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "copied-or-handed-on"
#     - "lost-one"
#     - "paid-for-lost"
#   standard: "operations.fairgarden.org/policies/key-care"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# copied-or-handed-on: whether they copied it, or gave it to someone;
# true or false
# lost-one: whether they lost a key; true or false
# paid-for-lost: whether they paid for the lost key; true or false
told_fact("copied-or-handed-on") := input.facts["copied-or-handed-on"] if is_boolean(input.facts["copied-or-handed-on"])

told_fact("lost-one") := input.facts["lost-one"] if is_boolean(input.facts["lost-one"])

told_fact("paid-for-lost") := input.facts["paid-for-lost"] if is_boolean(input.facts["paid-for-lost"])

fact_pairs contains [id, value] if {
	some id in ["copied-or-handed-on", "lost-one", "paid-for-lost"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["copied-or-handed-on", "lost-one", "paid-for-lost"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they have kept it to themselves
met contains "not-copied" if facts["copied-or-handed-on"] == false

# (b) at least one of these is true:
#       (i) they never lost a key;
#       (ii) they paid for the lost key
met contains "lost-paid-for" if facts["lost-one"] == false

met contains "lost-paid-for" if facts["paid-for-lost"] == true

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
#     "not-copied": "Keys are never copied or handed to anyone."
#     "lost-paid-for": "Whoever lost a key pays for it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
