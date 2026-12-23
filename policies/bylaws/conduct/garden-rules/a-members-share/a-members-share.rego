# METADATA
# title: "A member’s share of the work"
# description: >-
#   The garden stays open, and looked after, because every member does a part.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-members-share-of-the-work"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-members-share"
#     title: "A member’s share of the work"
#     comments: "file://./comments.md#a-members-share-of-the-work"
#     kind: "permission"
#     topic: "volunteers"
#     subject: "A member"
#     verb: "is"
#     action: "doing their share this year"
#     facts:
#       - id: "scheduled-hours"
#         type: "number"
#         label: "the scheduled open hours they have completed this year"
#         unit: "hours"
#       - id: "work-hours"
#         type: "number"
#         label: "the volunteer hours of work they have done this year,
#           besides opening"
#         unit: "hours"
#     requirements:
#       - id: "open-hours"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "scheduled-hours", compare: "at-least", to: {number: 25}}
#         reason: "Members complete 25 scheduled open hours a year,
#           the year beginning in March, when memberships are renewed."
#       - id: "work-hours"
#         condition:
#           match: "all"
#           tests: [{fact: "work-hours", compare: "at-least", to: {number: 15}}]
#         reason: "Members complete 15 unscheduled volunteer hours a year:
#           sweeping, watering, cleaning, building.
#           Opening the garden does not count."
#     standard: "membership.fairgarden.org/policies/contribution"
package handbook["11th.garden"].policies["a-members-share"]

import rego.v1

# METADATA
# title: "A member’s share of the work"
# description: >-
#   A member is doing their share this year only if all of these are true:
#
#   (a) the scheduled open hours they have completed this year is at least
#   25 hours;
#
#   (b) the volunteer hours of work they have done this year,
#   besides opening is at least 15 hours.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "volunteers"
#   facts:
#     - "scheduled-hours"
#     - "work-hours"
#   standard: "membership.fairgarden.org/policies/contribution"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# scheduled-hours: the scheduled open hours they have completed this year;
# a number of hours
# work-hours: the volunteer hours of work they have done this year,
# besides opening; a number of hours
told_fact("scheduled-hours") := input.facts["scheduled-hours"] if is_number(input.facts["scheduled-hours"])

told_fact("work-hours") := input.facts["work-hours"] if is_number(input.facts["work-hours"])

fact_pairs contains [id, value] if {
	some id in ["scheduled-hours", "work-hours"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["scheduled-hours", "work-hours"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the scheduled open hours they have completed this year is at least
#     25 hours
met contains "open-hours" if facts["scheduled-hours"] >= 25

# (b) the volunteer hours of work they have done this year,
#     besides opening is at least 15 hours
met contains "work-hours" if facts["work-hours"] >= 15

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
#     "open-hours": "Members complete 25 scheduled open hours a year,
#       the year beginning in March, when memberships are renewed."
#     "work-hours": "Members complete 15 unscheduled volunteer hours a year:
#       sweeping, watering, cleaning, building. Opening the garden does
#       not count."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
