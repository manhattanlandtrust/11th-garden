# METADATA
# title: "This month’s hours"
# description: >-
#   The hours are spread over the season, so the garden is open every week.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#this-months-hours"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "this-months-hours"
#     title: "This month’s hours"
#     comments: "file://./comments.md#this-months-hours"
#     kind: "permission"
#     topic: "volunteers"
#     subject: "A member"
#     verb: "is"
#     action: "keeping up this month"
#     facts:
#       - id: "in-season"
#         type: "yes-no"
#         label: "it is the garden season, April to October"
#         negative: "it is the off-season"
#       - id: "scheduled-this-month"
#         type: "number"
#         label: "the open hours they have scheduled this month"
#         unit: "hours"
#       - id: "worked-this-month"
#         type: "number"
#         label: "the hours of work they have done this month"
#         unit: "hours"
#     requirements:
#       - id: "open"
#         condition:
#           match: "all"
#           tests:
#             - fact: "scheduled-this-month"
#               compare: "at-least"
#               to: {number: 2}
#         unless: {match: "all", tests: [{fact: "in-season", is: false}]}
#         reason: "Members commit to 2 scheduled open hours a month during the
#           garden season, April to October."
#       - id: "work"
#         condition:
#           match: "all"
#           tests:
#             - fact: "worked-this-month"
#               compare: "at-least"
#               to: {number: 2}
#         unless: {match: "all", tests: [{fact: "in-season", is: false}]}
#         reason: "Members volunteer 2 hours of unscheduled work a month during
#           the garden season."
#     standard: "membership.fairgarden.org/policies/monthly-contribution"
package handbook["11th.garden"].policies["this-months-hours"]

import rego.v1

# METADATA
# title: "This month’s hours"
# description: >-
#   A member is keeping up this month only if all of these are true:
#
#   (a) the open hours they have scheduled this month is at least 2 hours,
#   unless it is the off-season;
#
#   (b) the hours of work they have done this month is at least 2 hours,
#   unless it is the off-season.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "volunteers"
#   facts:
#     - "in-season"
#     - "scheduled-this-month"
#     - "worked-this-month"
#   standard: "membership.fairgarden.org/policies/monthly-contribution"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-season: whether it is the garden season, April to October; true or false
# scheduled-this-month: the open hours they have scheduled this month;
# a number of hours
# worked-this-month: the hours of work they have done this month;
# a number of hours
told_fact("in-season") := input.facts["in-season"] if is_boolean(input.facts["in-season"])

told_fact("scheduled-this-month") := input.facts["scheduled-this-month"] if {
	is_number(input.facts["scheduled-this-month"])
}

told_fact("worked-this-month") := input.facts["worked-this-month"] if is_number(input.facts["worked-this-month"])

fact_pairs contains [id, value] if {
	some id in ["in-season", "scheduled-this-month", "worked-this-month"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-season", "scheduled-this-month", "worked-this-month"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the open hours they have scheduled this month is at least 2 hours,
#     unless it is the off-season
met contains "open" if facts["scheduled-this-month"] >= 2

# (b) the hours of work they have done this month is at least 2 hours,
#     unless it is the off-season
met contains "work" if facts["worked-this-month"] >= 2

# When (a) is not asked.
waived contains "open" if facts["in-season"] == false

# When (b) is not asked.
waived contains "work" if facts["in-season"] == false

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
#     open: "Members commit to 2 scheduled open hours a month during the garden
#       season, April to October."
#     work: "Members volunteer 2 hours of unscheduled work a month during the
#       garden season."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
