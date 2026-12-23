# METADATA
# title: "When the Chair votes"
# description: >-
#   The Chair runs the meeting, and decides only what the members cannot.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#when-the-chair-votes"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "when-the-chair-votes"
#     title: "When the Chair votes"
#     comments: "file://./comments.md#when-the-chair-votes"
#     kind: "permission"
#     topic: "voting"
#     subject: "The Chair"
#     action: "vote"
#     facts:
#       - id: "tied"
#         type: "yes-no"
#         label: "the vote is tied"
#         negative: "the vote is not tied"
#     requirements:
#       - id: "tie"
#         condition: {match: "all", tests: [{fact: "tied", is: true}]}
#         reason: "The Chair only votes to break a tie."
#     standard: "meetings.fairgarden.org/policies/chair-votes"
package handbook["11th.garden"].policies["when-the-chair-votes"]

import rego.v1

# METADATA
# title: "When the Chair votes"
# description: "The Chair may vote only if the vote is tied."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "tied"
#   standard: "meetings.fairgarden.org/policies/chair-votes"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# tied: whether the vote is tied; true or false
told_fact("tied") := input.facts.tied if is_boolean(input.facts.tied)

fact_pairs contains ["tied", value] if value := told_fact("tied")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["tied"] if not "tied" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the vote is tied
met contains "tie" if facts.tied == true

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
#   reason_words: {tie: "The Chair only votes to break a tie."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"when-the-chair-votes": {"says": "Vote", "outcome": "chair", "label": "the Chair", "authority": "position:chair"},
}
