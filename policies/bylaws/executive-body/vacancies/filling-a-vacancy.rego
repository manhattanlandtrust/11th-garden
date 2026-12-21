# METADATA
# title: "Filling a vacancy"
# description: >-
#   An empty seat on the Executive Body is filled by the members, soon.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#filling-a-vacancy"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "filling-a-vacancy"
#     title: "Filling a vacancy"
#     comments: "file://./comments.md#filling-a-vacancy"
#     kind: "permission"
#     topic: "officers"
#     subject: "A vacancy on the Executive Body"
#     verb: "is"
#     action: "filled"
#     facts:
#       - id: "members-notified"
#         type: "yes-no"
#         label: "the members were told of it"
#         negative: "the members were not told"
#       - id: "elected-at-next-meeting"
#         type: "yes-no"
#         label: "someone was nominated and elected at the next general meeting"
#         negative: "nobody was elected at the next general meeting"
#     requirements:
#       - id: "told"
#         condition:
#           match: "all"
#           tests: [{fact: "members-notified", is: true}]
#         reason: "The membership is notified of the vacancy."
#       - id: "next-meeting"
#         condition:
#           match: "all"
#           tests: [{fact: "elected-at-next-meeting", is: true}]
#         reason: "Nominations and an election are held at the next
#           general meeting."
#     standard: "membership.fairgarden.org/policies/vacancy-elections"
package handbook["11th.garden"].policies["filling-a-vacancy"]

import rego.v1

# METADATA
# title: "Filling a vacancy"
# description: >-
#   A vacancy on the Executive Body is filled only if all of these are true:
#
#   (a) the members were told of it;
#
#   (b) someone was nominated and elected at the next general meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "members-notified"
#     - "elected-at-next-meeting"
#   standard: "membership.fairgarden.org/policies/vacancy-elections"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# members-notified: whether the members were told of it; true or false
# elected-at-next-meeting: whether someone was nominated
# and elected at the next general meeting; true or false
told_fact("members-notified") := input.facts["members-notified"] if is_boolean(input.facts["members-notified"])

told_fact("elected-at-next-meeting") := input.facts["elected-at-next-meeting"] if {
	is_boolean(input.facts["elected-at-next-meeting"])
}

fact_pairs contains [id, value] if {
	some id in ["members-notified", "elected-at-next-meeting"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["members-notified", "elected-at-next-meeting"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the members were told of it
met contains "told" if facts["members-notified"] == true

# (b) someone was nominated and elected at the next general meeting
met contains "next-meeting" if facts["elected-at-next-meeting"] == true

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
#     told: "The membership is notified of the vacancy."
#     "next-meeting": "Nominations and an election are held at the next
#       general meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
