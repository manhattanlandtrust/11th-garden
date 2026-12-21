# METADATA
# title: "Who holds a key"
# description: >-
#   Whoever holds a key opens the garden to the public
#   and is responsible for it, so keys go to those who have been sponsored
#   and trained.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-holds-a-key"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-holds-a-key"
#     title: "Who holds a key"
#     comments: "file://./comments.md#who-holds-a-key"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A member"
#     action: "hold a key"
#     facts:
#       - id: "kind"
#         type: "choice"
#         label: "the kind of member they are"
#         choices:
#           - {id: "full", label: "a full member"}
#           - {id: "new", label: "a new member, a Sapling"}
#           - {id: "key", label: "a key member"}
#           - {id: "sprout", label: "a Sprout, on probation"}
#           - {id: "friend", label: "a Friend of the garden"}
#           - {id: "visitor", label: "a visitor"}
#       - id: "sponsorship-done"
#         type: "yes-no"
#         label: "their sponsorship period is over"
#         negative: "they are still in their sponsorship period"
#     requirements:
#       - id: "kind"
#         condition:
#           match: "all"
#           tests: [{fact: "kind", among: ["full", "key", "new"]}]
#         reason: "Keys are for full members, key members,
#           and new members after their sponsorship."
#       - id: "sponsored"
#         condition:
#           match: "all"
#           tests: [{fact: "sponsorship-done", is: true}]
#         unless:
#           match: "all"
#           tests: [{fact: "kind", among: ["full", "key"]}]
#         reason: "A new member is given a key after a sponsorship period."
#     standard: "operations.fairgarden.org/policies/key-holding"
package handbook["11th.garden"].policies["who-holds-a-key"]

import rego.v1

# METADATA
# title: "Who holds a key"
# description: >-
#   A member may hold a key only if all of these are true:
#
#   (a) the kind of member they are is a full member, a key member,
#   or a new member, a Sapling;
#
#   (b) their sponsorship period is over, unless the kind of member they are is
#   a full member or a key member.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kind"
#     - "sponsorship-done"
#   standard: "operations.fairgarden.org/policies/key-holding"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kind: the kind of member they are; one of full, new, key, sprout,
# friend, visitor
# sponsorship-done: whether their sponsorship period is over; true or false
told_fact("kind") := input.facts.kind if {
	is_string(input.facts.kind)
	input.facts.kind in {"full", "new", "key", "sprout", "friend", "visitor"}
}

told_fact("sponsorship-done") := input.facts["sponsorship-done"] if is_boolean(input.facts["sponsorship-done"])

fact_pairs contains [id, value] if {
	some id in ["kind", "sponsorship-done"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["kind", "sponsorship-done"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the kind of member they are is a full member, a key member,
#     or a new member, a Sapling
met contains "kind" if facts.kind in {"full", "key", "new"}

# (b) their sponsorship period is over, unless the kind of member they are is a
#     full member or a key member
met contains "sponsored" if facts["sponsorship-done"] == true

# When (b) is not asked.
waived contains "sponsored" if facts.kind in {"full", "key"}

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     kind: "Keys are for full members, key members,
#       and new members after their sponsorship."
#     sponsored: "A new member is given a key after a sponsorship period."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
