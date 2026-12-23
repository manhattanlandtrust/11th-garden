# METADATA
# title: "Who may lead, and have a plot"
# description: >-
#   Committees, officers and plots are for those
#   who have made the garden their own.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-may-lead-and-have-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-may-lead"
#     title: "Who may lead, and have a plot"
#     comments: "file://./comments.md#who-may-lead-and-have-a-plot"
#     kind: "permission"
#     topic: "membership"
#     subject: "A member"
#     action: "serve on or chair a committee, serve as an officer,
#       or have a plot"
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
#     requirements:
#       - id: "full"
#         condition: {match: "all", tests: [{fact: "kind", among: ["full"]}]}
#         reason: "Only full members are eligible."
#     standard: "membership.fairgarden.org/policies/leadership"
package handbook["11th.garden"].policies["who-may-lead"]

import rego.v1

# METADATA
# title: "Who may lead, and have a plot"
# description: >-
#   A member may serve on or chair a committee, serve as an officer,
#   or have a plot only if the kind of member they are is a full member.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "kind"
#   standard: "membership.fairgarden.org/policies/leadership"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kind: the kind of member they are; one of full, new, key, sprout,
# friend, visitor
told_fact("kind") := input.facts.kind if {
	is_string(input.facts.kind)
	input.facts.kind in {"full", "new", "key", "sprout", "friend", "visitor"}
}

fact_pairs contains ["kind", value] if value := told_fact("kind")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["kind"] if not "kind" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the kind of member they are is a full member
met contains "full" if facts.kind == "full"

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
#   reason_words: {full: "Only full members are eligible."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
