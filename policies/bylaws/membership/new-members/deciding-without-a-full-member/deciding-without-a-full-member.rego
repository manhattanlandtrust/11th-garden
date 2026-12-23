# METADATA
# title: "Deciding without a full member"
# description: >-
#   A new member can keep things going when nobody else is there,
#   and leaves the rest to the members.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#deciding-without-a-full-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "deciding-without-a-full-member"
#     title: "Deciding without a full member"
#     comments: "file://./comments.md#deciding-without-a-full-member"
#     kind: "permission"
#     topic: "membership"
#     subject: "A new member"
#     action: "make a decision for the garden"
#     facts:
#       - id: "no-full-member-there"
#         type: "yes-no"
#         label: "no full member is there"
#         negative: "a full member is there"
#       - id: "is-a-limited-decision"
#         type: "yes-no"
#         label: "the decision is a limited one"
#         negative: "the decision is more than a limited one"
#     requirements:
#       - id: "no-full-member-there"
#         condition:
#           match: "all"
#           tests: [{fact: "no-full-member-there", is: true}]
#         reason: "They decide in the absence of a full member."
#       - id: "is-a-limited-decision"
#         condition:
#           match: "all"
#           tests: [{fact: "is-a-limited-decision", is: true}]
#         reason: "The decisions a new member makes are limited."
package handbook["11th.garden"].policies["deciding-without-a-full-member"]

import rego.v1

# METADATA
# title: "Deciding without a full member"
# description: >-
#   A new member may make a decision for the garden only
#   if all of these are true:
#
#   (a) no full member is there;
#
#   (b) the decision is a limited one.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "no-full-member-there"
#     - "is-a-limited-decision"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# no-full-member-there: whether no full member is there; true or false
# is-a-limited-decision: whether the decision is a limited one; true or false
told_fact("no-full-member-there") := input.facts["no-full-member-there"] if {
	is_boolean(input.facts["no-full-member-there"])
}

told_fact("is-a-limited-decision") := input.facts["is-a-limited-decision"] if {
	is_boolean(input.facts["is-a-limited-decision"])
}

fact_pairs contains [id, value] if {
	some id in ["no-full-member-there", "is-a-limited-decision"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["no-full-member-there", "is-a-limited-decision"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) no full member is there
met contains "no-full-member-there" if facts["no-full-member-there"] == true

# (b) the decision is a limited one
met contains "is-a-limited-decision" if facts["is-a-limited-decision"] == true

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
#     "no-full-member-there": "They decide in the absence of a full member."
#     "is-a-limited-decision": "The decisions a new member makes are limited."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
