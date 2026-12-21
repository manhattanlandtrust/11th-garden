# METADATA
# title: "The Secretary on time"
# description: >-
#   Members hear of a meeting a week ahead, and read what happened within a
#   week after.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-secretary-on-time"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-secretary-on-time"
#     title: "The Secretary on time"
#     comments: "file://./comments.md#the-secretary-on-time"
#     kind: "permission"
#     topic: "records"
#     subject: "The Secretary"
#     verb: "is"
#     action: "on time with a meeting"
#     facts:
#       - id: "notice-days"
#         type: "number"
#         label: "the time between the notice and the meeting"
#         unit: "days"
#       - id: "days-to-minutes"
#         type: "number"
#         label: "the time between the meeting and sending the draft minutes"
#         unit: "days"
#     requirements:
#       - id: "notice"
#         condition:
#           match: "all"
#           tests: [{fact: "notice-days", compare: "at-least", to: {number: 7}}]
#         reason: "The meeting notice goes out one week before the meeting."
#       - id: "minutes"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "days-to-minutes", compare: "less-than", to: {number: 7}}
#         reason: "The draft minutes go out less than a week after the meeting."
#     standard: "documents.fairgarden.org/policies/minutes-timing"
package handbook["11th.garden"].policies["the-secretary-on-time"]

import rego.v1

# METADATA
# title: "The Secretary on time"
# description: >-
#   The Secretary is on time with a meeting only if all of these are true:
#
#   (a) the time between the notice and the meeting is at least 7 days;
#
#   (b) the time between the meeting and sending the draft minutes is less than
#   7 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "records"
#   facts:
#     - "notice-days"
#     - "days-to-minutes"
#   standard: "documents.fairgarden.org/policies/minutes-timing"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# notice-days: the time between the notice and the meeting; a number of days
# days-to-minutes: the time between the meeting and sending the draft minutes;
# a number of days
told_fact("notice-days") := input.facts["notice-days"] if is_number(input.facts["notice-days"])

told_fact("days-to-minutes") := input.facts["days-to-minutes"] if is_number(input.facts["days-to-minutes"])

fact_pairs contains [id, value] if {
	some id in ["notice-days", "days-to-minutes"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["notice-days", "days-to-minutes"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between the notice and the meeting is at least 7 days
met contains "notice" if facts["notice-days"] >= 7

# (b) the time between the meeting and sending the draft minutes is less than
#     7 days
met contains "minutes" if facts["days-to-minutes"] < 7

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
#     notice: "The meeting notice goes out one week before the meeting."
#     minutes: "The draft minutes go out less than a week after the meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
