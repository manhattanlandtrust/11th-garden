# METADATA
# title: "No loud music or noise"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-loud-music-or-noise"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-noise"
#     title: "No loud music or noise"
#     comments: "file://./comments.md#no-loud-music-or-noise"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "loud"
#         type: "yes-no"
#         label: "it is loud music or unnecessary noise"
#         negative: "it is quiet"
#     requirements:
#       - id: "loud"
#         condition: {match: "all", tests: [{fact: "loud", is: false}]}
#         reason: "No loud music or unnecessary noise is allowed in the garden."
package handbook["11th.garden"].policies["no-noise"]

import rego.v1

# METADATA
# title: "No loud music or noise"
# description: "Something done in the garden is allowed only if it is quiet."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "loud"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# loud: whether it is loud music or unnecessary noise; true or false
told_fact("loud") := input.facts.loud if is_boolean(input.facts.loud)

fact_pairs contains ["loud", value] if value := told_fact("loud")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["loud"] if not "loud" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is quiet
met contains "loud" if facts.loud == false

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
#     loud: "No loud music or unnecessary noise is allowed in the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
