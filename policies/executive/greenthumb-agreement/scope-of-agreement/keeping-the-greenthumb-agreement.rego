# METADATA
# title: "Keeping the GreenThumb agreement"
# description: >-
#   GreenThumb’s soil, lumber, tools and workshops come in exchange for a garden
#   that serves the public.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-the-greenthumb-agreement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-the-greenthumb-agreement"
#     title: "Keeping the GreenThumb agreement"
#     comments: "file://./comments.md#keeping-the-greenthumb-agreement"
#     kind: "permission"
#     topic: "other"
#     subject: "The garden"
#     verb: "is"
#     action: "keeping its side of the GreenThumb agreement this season"
#     facts:
#       - id: "free-events"
#         type: "number"
#         label: "the number of free community events it hosted this season"
#       - id: "greenthumb-events"
#         type: "number"
#         label: "the number of GreenThumb-sponsored events it sent someone to
#           this year"
#       - id: "greenthumb-sign"
#         type: "yes-no"
#         label: "GreenThumb’s sign is on the fence"
#         negative: "GreenThumb’s sign is not on the fence"
#       - id: "first-come"
#         type: "yes-no"
#         label: "plots and membership go first come, first served,
#           by a waiting list"
#         negative: "plots or membership go some other way"
#       - id: "weekend-hours"
#         type: "number"
#         label: "the hours it is open on Saturday and Sunday"
#         unit: "hours"
#       - id: "tried-for-weekends"
#         type: "yes-no"
#         label: "it made its best efforts to open five weekend hours"
#         negative: "it made no effort to open on weekends"
#       - id: "agreement-in-effect"
#         type: "yes-no"
#         label: "the GreenThumb agreement is in effect"
#         negative: "the GreenThumb agreement is not in effect"
#         policy: "the-greenthumb-agreement-in-effect"
#     requirements:
#       - id: "free-events"
#         condition:
#           match: "all"
#           tests: [{fact: "free-events", compare: "at-least", to: {number: 2}}]
#         unless:
#           match: "any"
#           tests: [{fact: "agreement-in-effect", is: false}]
#         reason: "The garden hosts at least two free community events
#           each season."
#       - id: "greenthumb-event"
#         condition:
#           match: "all"
#           tests:
#             - fact: "greenthumb-events"
#               compare: "at-least"
#               to: {number: 1}
#         unless:
#           match: "any"
#           tests: [{fact: "agreement-in-effect", is: false}]
#         reason: "It sends a representative to at least one
#           GreenThumb-sponsored event a year."
#       - id: "greenthumb-sign"
#         condition:
#           match: "all"
#           tests: [{fact: "greenthumb-sign", is: true}]
#         unless:
#           match: "any"
#           tests: [{fact: "agreement-in-effect", is: false}]
#         reason: "GreenThumb’s sign, saying it is a registered member garden,
#           is on the fence."
#       - id: "first-come"
#         condition: {match: "all", tests: [{fact: "first-come", is: true}]}
#         unless:
#           match: "any"
#           tests: [{fact: "agreement-in-effect", is: false}]
#         reason: "Plots and membership are open to the public first come,
#           first served, with a waiting list if need be."
#       - id: "weekends"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "weekend-hours", compare: "at-least", to: {number: 5}}
#             - {fact: "tried-for-weekends", is: true}
#         unless:
#           match: "any"
#           tests: [{fact: "agreement-in-effect", is: false}]
#         reason: "It makes its best efforts to be open five hours in all on
#           Saturday and Sunday."
package handbook["11th.garden"].policies["keeping-the-greenthumb-agreement"]

import data.handbook["11th.garden"].policies["the-greenthumb-agreement-in-effect"] as the_greenthumb_agreement_in_effect
import rego.v1

# METADATA
# title: "Keeping the GreenThumb agreement"
# description: >-
#   The garden is keeping its side of the GreenThumb agreement this season only
#   if all of these are true:
#
#   (a) the number of free community events it hosted this season is at least 2,
#   unless the GreenThumb agreement is not in effect;
#
#   (b) the number of GreenThumb-sponsored events it sent someone to this year
#   is at least 1, unless the GreenThumb agreement is not in effect;
#
#   (c) GreenThumb’s sign is on the fence, unless the GreenThumb agreement is
#   not in effect;
#
#   (d) plots and membership go first come, first served, by a waiting list,
#   unless the GreenThumb agreement is not in effect;
#
#   (e) at least one of these is true:
#         (i) the hours it is open on Saturday and Sunday is at least 5 hours;
#         (ii) it made its best efforts to open five weekend hours;
#       unless the GreenThumb agreement is not in effect.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "free-events"
#     - "greenthumb-events"
#     - "greenthumb-sign"
#     - "first-come"
#     - "weekend-hours"
#     - "tried-for-weekends"
#     - "agreement-in-effect"
#   answered_by:
#     agreement-in-effect: "the-greenthumb-agreement-in-effect"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "keeping-the-greenthumb-agreement"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# free-events: the number of free community events it hosted this season;
# a number
# greenthumb-events: the number of GreenThumb-sponsored events it sent someone
# to this year; a number
# greenthumb-sign: whether GreenThumb’s sign is on the fence; true or false
# first-come: whether plots and membership go first come, first served,
# by a waiting list; true or false
# weekend-hours: the hours it is open on Saturday and Sunday; a number of hours
# tried-for-weekends: whether it made its best efforts to open five weekend
# hours; true or false
# agreement-in-effect: whether the GreenThumb agreement is in effect;
# true or false
told_fact("free-events") := input.facts["free-events"] if is_number(input.facts["free-events"])

told_fact("greenthumb-events") := input.facts["greenthumb-events"] if is_number(input.facts["greenthumb-events"])

told_fact("greenthumb-sign") := input.facts["greenthumb-sign"] if is_boolean(input.facts["greenthumb-sign"])

told_fact("first-come") := input.facts["first-come"] if is_boolean(input.facts["first-come"])

told_fact("weekend-hours") := input.facts["weekend-hours"] if is_number(input.facts["weekend-hours"])

told_fact("tried-for-weekends") := input.facts["tried-for-weekends"] if is_boolean(input.facts["tried-for-weekends"])

told_fact("agreement-in-effect") := input.facts["agreement-in-effect"] if is_boolean(input.facts["agreement-in-effect"])

fact_pairs contains [id, value] if {
	some id in [
		"free-events",
		"greenthumb-events",
		"greenthumb-sign",
		"first-come",
		"weekend-hours",
		"tried-for-weekends",
		"agreement-in-effect",
	]
	value := told_fact(id)
}

# Not told: what the-greenthumb-agreement-in-effect answers,
# asked with the same facts, when it has every one it needs.
fact_pairs contains ["agreement-in-effect", the_greenthumb_agreement_in_effect.decision.allow] if {
	not told_yes_no("agreement-in-effect")
	count(the_greenthumb_agreement_in_effect.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"free-events",
		"greenthumb-events",
		"greenthumb-sign",
		"first-come",
		"weekend-hours",
		"tried-for-weekends",
		"agreement-in-effect",
	]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of free community events it hosted this season is at least 2,
#     unless the GreenThumb agreement is not in effect
met contains "free-events" if facts["free-events"] >= 2

# (b) the number of GreenThumb-sponsored events it sent someone to this year is
#     at least 1, unless the GreenThumb agreement is not in effect
met contains "greenthumb-event" if facts["greenthumb-events"] >= 1

# (c) GreenThumb’s sign is on the fence, unless the GreenThumb agreement is not
#     in effect
met contains "greenthumb-sign" if facts["greenthumb-sign"] == true

# (d) plots and membership go first come, first served, by a waiting list,
#     unless the GreenThumb agreement is not in effect
met contains "first-come" if facts["first-come"] == true

# (e) at least one of these is true:
#       (i) the hours it is open on Saturday and Sunday is at least 5 hours;
#       (ii) it made its best efforts to open five weekend hours;
#     unless the GreenThumb agreement is not in effect
met contains "weekends" if facts["weekend-hours"] >= 5

met contains "weekends" if facts["tried-for-weekends"] == true

# When (a) is not asked.
waived contains "free-events" if facts["agreement-in-effect"] == false

# When (b) is not asked.
waived contains "greenthumb-event" if facts["agreement-in-effect"] == false

# When (c) is not asked.
waived contains "greenthumb-sign" if facts["agreement-in-effect"] == false

# When (d) is not asked.
waived contains "first-come" if facts["agreement-in-effect"] == false

# When (e) is not asked.
waived contains "weekends" if facts["agreement-in-effect"] == false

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
#     "free-events": "The garden hosts at least two free community events
#       each season."
#     "greenthumb-event": "It sends a representative to at least one
#       GreenThumb-sponsored event a year."
#     "greenthumb-sign": "GreenThumb’s sign, saying it is a registered member
#       garden, is on the fence."
#     "first-come": "Plots and membership are open to the public first come,
#       first served, with a waiting list if need be."
#     weekends: "It makes its best efforts to be open five hours in all on
#       Saturday and Sunday."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
