# METADATA
# title: "The kinds of member"
# description: >-
#   Each kind of member has rights and responsibilities of its own,
#   from a visitor up to a full member.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-kinds-of-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-kinds-of-member"
#     title: "The kinds of member"
#     comments: "file://./comments.md#the-kinds-of-member"
#     kind: "choice"
#     topic: "membership"
#     lead: "Someone at the garden is"
#     facts:
#       - id: "voted-full"
#         type: "yes-no"
#         label: "the members voted them a full member"
#         negative: "they were never voted a full member"
#       - id: "reduced"
#         type: "yes-no"
#         label: "they were reduced to a key member"
#         negative: "they were never reduced to a key member"
#       - id: "voted-new"
#         type: "yes-no"
#         label: "the members voted them a new member"
#         negative: "they were never voted a new member"
#       - id: "on-probation"
#         type: "yes-no"
#         label: "they began the new membership process"
#         negative: "they never began the new membership process"
#       - id: "voted-friend"
#         type: "yes-no"
#         label: "the members voted them a Friend of the garden"
#         negative: "they were never voted a Friend"
#     outcomes:
#       - {id: "key", label: "a key member"}
#       - {id: "full", label: "a full member"}
#       - {id: "new", label: "a new member, a Sapling"}
#       - {id: "sprout", label: "a Sprout, on probation"}
#       - {id: "friend", label: "a Friend of the garden"}
#       - {id: "visitor", label: "a visitor"}
#     cases:
#       - id: "reduced"
#         condition: {match: "all", tests: [{fact: "reduced", is: true}]}
#         outcome: "key"
#       - id: "full"
#         condition: {match: "all", tests: [{fact: "voted-full", is: true}]}
#         outcome: "full"
#       - id: "new"
#         condition: {match: "all", tests: [{fact: "voted-new", is: true}]}
#         outcome: "new"
#       - id: "sprout"
#         condition: {match: "all", tests: [{fact: "on-probation", is: true}]}
#         outcome: "sprout"
#       - id: "friend"
#         condition: {match: "all", tests: [{fact: "voted-friend", is: true}]}
#         outcome: "friend"
#     otherwise: "visitor"
#     standard: "membership.fairgarden.org/policies/tier"
package handbook["11th.garden"].policies["the-kinds-of-member"]

import rego.v1

# METADATA
# title: "The kinds of member"
# description: >-
#   Someone at the garden is the first of these that applies:
#
#   (a) a key member, if they were reduced to a key member;
#
#   (b) a full member, if the members voted them a full member;
#
#   (c) a new member, a Sapling, if the members voted them a new member;
#
#   (d) a Sprout, on probation, if they began the new membership process;
#
#   (e) a Friend of the garden, if the members voted them a Friend of
#   the garden;
#
#   (f) a visitor, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "membership"
#   facts:
#     - "voted-full"
#     - "reduced"
#     - "voted-new"
#     - "on-probation"
#     - "voted-friend"
#   standard: "membership.fairgarden.org/policies/tier"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# voted-full: whether the members voted them a full member; true or false
# reduced: whether they were reduced to a key member; true or false
# voted-new: whether the members voted them a new member; true or false
# on-probation: whether they began the new membership process; true or false
# voted-friend: whether the members voted them a Friend of the garden;
# true or false
told_fact("voted-full") := input.facts["voted-full"] if is_boolean(input.facts["voted-full"])

told_fact("reduced") := input.facts.reduced if is_boolean(input.facts.reduced)

told_fact("voted-new") := input.facts["voted-new"] if is_boolean(input.facts["voted-new"])

told_fact("on-probation") := input.facts["on-probation"] if is_boolean(input.facts["on-probation"])

told_fact("voted-friend") := input.facts["voted-friend"] if is_boolean(input.facts["voted-friend"])

fact_pairs contains [id, value] if {
	some id in ["voted-full", "reduced", "voted-new", "on-probation", "voted-friend"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["voted-full", "reduced", "voted-new", "on-probation", "voted-friend"]; not id in told]

# (a) a key member, if they were reduced to a key member
fits contains "reduced" if facts.reduced == true

# (b) a full member, if the members voted them a full member
fits contains "full" if facts["voted-full"] == true

# (c) a new member, a Sapling, if the members voted them a new member
fits contains "new" if facts["voted-new"] == true

# (d) a Sprout, on probation, if they began the new membership process
fits contains "sprout" if facts["on-probation"] == true

# (e) a Friend of the garden, if the members voted them a Friend of the garden
fits contains "friend" if facts["voted-friend"] == true

default first_fit := "visitor"

# The first case that fits is the answer, and otherwise the last.
first_fit := "key" if {
	"reduced" in fits
} else := "full" if {
	"full" in fits
} else := "new" if {
	"new" in fits
} else := "sprout" if {
	"sprout" in fits
} else := "friend" if {
	"friend" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"key": "a key member",
	"full": "a full member",
	"new": "a new member, a Sapling",
	"sprout": "a Sprout, on probation",
	"friend": "a Friend of the garden",
	"visitor": "a visitor",
}
