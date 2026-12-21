# METADATA
# title: "Joining a committee"
# description: >-
#   A member knows what a committee does before taking a part in it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#joining-a-committee"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "joining-a-committee"
#     title: "Joining a committee"
#     comments: "file://./comments.md#joining-a-committee"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A member"
#     action: "join a committee"
#     facts:
#       - id: "attended-a-committee-meeting"
#         type: "yes-no"
#         label: "they came to one of the committee’s meetings"
#         negative: "they have not come to one of its meetings"
#     requirements:
#       - id: "came"
#         condition:
#           match: "all"
#           tests: [{fact: "attended-a-committee-meeting", is: true}]
#         reason: "Joining a committee requires attending a committee meeting."
#     standard: "membership.fairgarden.org/policies/committee-membership"
package handbook["11th.garden"].policies["joining-a-committee"]

import rego.v1

# METADATA
# title: "Joining a committee"
# description: >-
#   A member may join a committee only if they came to one of the
#   committee’s meetings.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "attended-a-committee-meeting"
#   standard: "membership.fairgarden.org/policies/committee-membership"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# attended-a-committee-meeting: whether they came to one of the committee’s
# meetings; true or false
told_fact("attended-a-committee-meeting") := input.facts["attended-a-committee-meeting"] if {
	is_boolean(input.facts["attended-a-committee-meeting"])
}

fact_pairs contains ["attended-a-committee-meeting", value] if value := told_fact("attended-a-committee-meeting")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["attended-a-committee-meeting"] if not "attended-a-committee-meeting" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they came to one of the committee’s meetings
met contains "came" if facts["attended-a-committee-meeting"] == true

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
#     came: "Joining a committee requires attending a committee meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
