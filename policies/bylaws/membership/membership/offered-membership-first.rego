# METADATA
# title: "Who is offered membership first"
# description: >-
#   The garden is small, so it is for neighbors who have no other garden first.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-is-offered-membership-first"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "offered-membership-first"
#     title: "Who is offered membership first"
#     comments: "file://./comments.md#who-is-offered-membership-first"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone who asks to join"
#     verb: "is"
#     action: "offered membership ahead of others"
#     facts:
#       - id: "member-elsewhere"
#         type: "yes-no"
#         label: "they are a member of another garden"
#         negative: "they belong to no other garden"
#     requirements:
#       - id: "no-other-garden"
#         condition:
#           match: "all"
#           tests: [{fact: "member-elsewhere", is: false}]
#         reason: "Membership goes first to those
#           who hold no membership in another garden."
#     standard: "growth.fairgarden.org/policies/membership-priority"
package handbook["11th.garden"].policies["offered-membership-first"]

import rego.v1

# METADATA
# title: "Who is offered membership first"
# description: >-
#   Someone who asks to join is offered membership ahead of others only
#   if they belong to no other garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "member-elsewhere"
#   standard: "growth.fairgarden.org/policies/membership-priority"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# member-elsewhere: whether they are a member of another garden; true or false
told_fact("member-elsewhere") := input.facts["member-elsewhere"] if is_boolean(input.facts["member-elsewhere"])

fact_pairs contains ["member-elsewhere", value] if value := told_fact("member-elsewhere")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["member-elsewhere"] if not "member-elsewhere" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they belong to no other garden
met contains "no-other-garden" if facts["member-elsewhere"] == false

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
#     "no-other-garden": "Membership goes first to those
#       who hold no membership in another garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
