# METADATA
# title: "Room for another full member"
# description: "The garden is small, and its full members can only be so many."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#room-for-another-full-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "room-for-a-full-member"
#     title: "Room for another full member"
#     comments: "file://./comments.md#room-for-another-full-member"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone"
#     action: "become a full member"
#     terms:
#       - id: "most"
#         label: "The most full members there can be"
#         type: "number"
#         value: 36
#         unit: "full members"
#     facts:
#       - id: "members"
#         type: "number"
#         label: "the number of full members already"
#     requirements:
#       - id: "room"
#         condition:
#           match: "all"
#           tests: [{fact: "members", compare: "less-than", to: {number: 36}}]
#         reason: "There can be no more than 36 full members with
#           voting rights."
#     standard: "growth.fairgarden.org/policies/member-limit"
package handbook["11th.garden"].policies["room-for-a-full-member"]

import rego.v1

# METADATA
# title: "Room for another full member"
# description: >-
#   Someone may become a full member only if the number of full members already
#   is fewer than 36.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "members"
#   terms:
#     - "most"
#   standard: "growth.fairgarden.org/policies/member-limit"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# The most full members there can be
	"most": 36,
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# members: the number of full members already; a number
told_fact("members") := input.facts.members if is_number(input.facts.members)

fact_pairs contains ["members", value] if value := told_fact("members")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["members"] if not "members" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of full members already is fewer than 36
met contains "room" if facts.members < 36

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
#     room: "There can be no more than 36 full members with voting rights."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
