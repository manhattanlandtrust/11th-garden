# METADATA
# title: "Adding to the agenda"
# description: >-
#   Members know beforehand what will be decided,
#   and something urgent can still be raised.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#adding-to-the-agenda"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "adding-to-the-agenda"
#     title: "Adding to the agenda"
#     comments: "file://./comments.md#adding-to-the-agenda"
#     kind: "permission"
#     topic: "meetings"
#     subject: "An item"
#     action: "go on a meeting’s agenda"
#     facts:
#       - id: "days-before-meeting"
#         type: "number"
#         label: "the time between telling the Chair and the meeting"
#         unit: "days"
#       - id: "urgent"
#         type: "yes-no"
#         label: "it is urgent, or last minute"
#         negative: "it can wait"
#       - id: "members-agreed"
#         type: "yes-no"
#         label: "the members voted to add it"
#         negative: "the members did not vote to add it"
#     requirements:
#       - id: "in-time"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-before-meeting"
#               compare: "at-least"
#               to: {number: 14}
#         unless:
#           match: "all"
#           tests:
#             - {fact: "urgent", is: true}
#             - {fact: "members-agreed", is: true}
#         reason: "Tell the Chair at least two weeks before the meeting.
#           Something urgent can be added at the meeting,
#           if the members vote to."
#     standard: "meetings.fairgarden.org/policies/agenda"
package handbook["11th.garden"].policies["adding-to-the-agenda"]

import rego.v1

# METADATA
# title: "Adding to the agenda"
# description: >-
#   An item may go on a meeting’s agenda only if the time between telling the
#   Chair and the meeting is at least 14 days, unless all of these are true:
#     (i) it is urgent, or last minute;
#     (ii) the members voted to add it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "days-before-meeting"
#     - "urgent"
#     - "members-agreed"
#   standard: "meetings.fairgarden.org/policies/agenda"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# days-before-meeting: the time between telling the Chair and the meeting;
# a number of days
# urgent: whether it is urgent, or last minute; true or false
# members-agreed: whether the members voted to add it; true or false
told_fact("days-before-meeting") := input.facts["days-before-meeting"] if is_number(input.facts["days-before-meeting"])

told_fact("urgent") := input.facts.urgent if is_boolean(input.facts.urgent)

told_fact("members-agreed") := input.facts["members-agreed"] if is_boolean(input.facts["members-agreed"])

fact_pairs contains [id, value] if {
	some id in ["days-before-meeting", "urgent", "members-agreed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["days-before-meeting", "urgent", "members-agreed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between telling the Chair and the meeting is at least 14 days,
#     unless all of these are true:
#       (i) it is urgent, or last minute;
#       (ii) the members voted to add it
met contains "in-time" if facts["days-before-meeting"] >= 14

# When (a) is not asked.
waived contains "in-time" if {
	facts.urgent == true
	facts["members-agreed"] == true
}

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
#     "in-time": "Tell the Chair at least two weeks before the meeting.
#       Something urgent can be added at the meeting, if the members vote to."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
