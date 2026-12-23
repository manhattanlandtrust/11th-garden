# METADATA
# title: "Welcoming someone interested"
# description: >-
#   Nobody who asks about the garden is left waiting to hear from it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#welcoming-someone-interested"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "welcoming-someone-interested"
#     title: "Welcoming someone interested"
#     comments: "file://./comments.md#welcoming-someone-interested"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone who expressed an interest in joining"
#     verb: "is"
#     action: "welcomed as they should be"
#     facts:
#       - id: "was-contacted"
#         type: "yes-no"
#         label: "the Membership Committee contacted them"
#         negative: "nobody contacted them"
#       - id: "was-invited"
#         type: "yes-no"
#         label: "they were invited to the next general meeting"
#         negative: "they were not invited to the next general meeting"
#     requirements:
#       - id: "was-contacted"
#         condition: {match: "all", tests: [{fact: "was-contacted", is: true}]}
#         reason: "The Membership Committee contacts them."
#       - id: "was-invited"
#         condition: {match: "all", tests: [{fact: "was-invited", is: true}]}
#         reason: "They are invited to the next general meeting."
package handbook["11th.garden"].policies["welcoming-someone-interested"]

import rego.v1

# METADATA
# title: "Welcoming someone interested"
# description: >-
#   Someone who expressed an interest in joining is welcomed as they should be
#   only if all of these are true:
#
#   (a) the Membership Committee contacted them;
#
#   (b) they were invited to the next general meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "was-contacted"
#     - "was-invited"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# was-contacted: whether the Membership Committee contacted them; true or false
# was-invited: whether they were invited to the next general meeting;
# true or false
told_fact("was-contacted") := input.facts["was-contacted"] if is_boolean(input.facts["was-contacted"])

told_fact("was-invited") := input.facts["was-invited"] if is_boolean(input.facts["was-invited"])

fact_pairs contains [id, value] if {
	some id in ["was-contacted", "was-invited"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["was-contacted", "was-invited"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Membership Committee contacted them
met contains "was-contacted" if facts["was-contacted"] == true

# (b) they were invited to the next general meeting
met contains "was-invited" if facts["was-invited"] == true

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
#     "was-contacted": "The Membership Committee contacts them."
#     "was-invited": "They are invited to the next general meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
