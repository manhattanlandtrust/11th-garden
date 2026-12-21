# METADATA
# title: "Becoming a Friend of the garden"
# description: >-
#   Friends support the garden, often in kind, without the duties of members.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#becoming-a-friend-of-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "becoming-a-friend"
#     title: "Becoming a Friend of the garden"
#     comments: "file://./comments.md#becoming-a-friend-of-the-garden"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone"
#     action: "become a Friend of the garden"
#     facts:
#       - id: "members-voted"
#         type: "yes-no"
#         label: "the members voted them in at a monthly meeting"
#         negative: "the members have not voted on them"
#     requirements:
#       - id: "voted"
#         condition: {match: "all", tests: [{fact: "members-voted", is: true}]}
#         reason: "Friends are voted in by the members at the monthly meeting."
#     standard: "membership.fairgarden.org/policies/friends"
package handbook["11th.garden"].policies["becoming-a-friend"]

import rego.v1

# METADATA
# title: "Becoming a Friend of the garden"
# description: >-
#   Someone may become a Friend of the garden only
#   if the members voted them in at a monthly meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "members-voted"
#   standard: "membership.fairgarden.org/policies/friends"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# members-voted: whether the members voted them in at a monthly meeting;
# true or false
told_fact("members-voted") := input.facts["members-voted"] if is_boolean(input.facts["members-voted"])

fact_pairs contains ["members-voted", value] if value := told_fact("members-voted")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["members-voted"] if not "members-voted" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the members voted them in at a monthly meeting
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
#     voted: "Friends are voted in by the members at the monthly meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
