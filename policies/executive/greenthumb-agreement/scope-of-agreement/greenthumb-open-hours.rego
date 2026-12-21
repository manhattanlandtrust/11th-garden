# METADATA
# title: "Open hours under the GreenThumb agreement"
# description: "A garden GreenThumb supports is the public’s, much of the week."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#open-hours-under-the-greenthumb-agreement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "greenthumb-open-hours"
#     title: "Open hours under the GreenThumb agreement"
#     comments: "file://./comments.md#open-hours-under-the-greenthumb-agreement"
#     kind: "permission"
#     topic: "spaces"
#     subject: "The garden"
#     verb: "is"
#     action: "open enough to the public"
#     facts:
#       - id: "in-season"
#         type: "yes-no"
#         label: "it is from April 1 to October 31"
#         negative: "it is from November to March"
#       - id: "weekly-open-hours"
#         type: "number"
#         label: "the hours it is open to the public this week"
#         unit: "hours"
#       - id: "hours-posted"
#         type: "yes-no"
#         label: "a sign on the fence gives the group’s name, a contact,
#           that it is open to new members, and its open hours"
#         negative: "there is no such sign on the fence"
#       - id: "agreement-in-effect"
#         type: "yes-no"
#         label: "the GreenThumb agreement is in effect"
#         negative: "the GreenThumb agreement is not in effect"
#         policy: "the-greenthumb-agreement-in-effect"
#     requirements:
#       - id: "twenty-hours"
#         condition:
#           match: "all"
#           tests:
#             - fact: "weekly-open-hours"
#               compare: "at-least"
#               to: {number: 20}
#         unless:
#           match: "any"
#           tests:
#             - {fact: "in-season", is: false}
#             - {fact: "agreement-in-effect", is: false}
#         reason: "The garden is open to the public at least 20 hours a week
#           from April 1 to October 31."
#       - id: "posted"
#         condition: {match: "all", tests: [{fact: "hours-posted", is: true}]}
#         unless:
#           match: "any"
#           tests: [{fact: "agreement-in-effect", is: false}]
#         reason: "A sign on the fence says when the garden is open to the
#           public, and that it is open to new members."
#     standard: "operations.fairgarden.org/policies/public-hours"
package handbook["11th.garden"].policies["greenthumb-open-hours"]

import data.handbook["11th.garden"].policies["the-greenthumb-agreement-in-effect"] as the_greenthumb_agreement_in_effect
import rego.v1

# METADATA
# title: "Open hours under the GreenThumb agreement"
# description: >-
#   The garden is open enough to the public only if all of these are true:
#
#   (a) the hours it is open to the public this week is at least 20 hours,
#   unless at least one of these is true:
#         (i) it is from November to March;
#         (ii) the GreenThumb agreement is not in effect;
#   (b) a sign on the fence gives the group’s name, a contact,
#   that it is open to new members, and its open hours,
#   unless the GreenThumb agreement is not in effect.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "in-season"
#     - "weekly-open-hours"
#     - "hours-posted"
#     - "agreement-in-effect"
#   answered_by:
#     agreement-in-effect: "the-greenthumb-agreement-in-effect"
#   standard: "operations.fairgarden.org/policies/public-hours"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "operations.fairgarden.org/policies/public-hours"
#       - "greenthumb-open-hours"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-season: whether it is from April 1 to October 31; true or false
# weekly-open-hours: the hours it is open to the public this week;
# a number of hours
# hours-posted: whether a sign on the fence gives the group’s name, a contact,
# that it is open to new members, and its open hours; true or false
# agreement-in-effect: whether the GreenThumb agreement is in effect;
# true or false
told_fact("in-season") := input.facts["in-season"] if is_boolean(input.facts["in-season"])

told_fact("weekly-open-hours") := input.facts["weekly-open-hours"] if is_number(input.facts["weekly-open-hours"])

told_fact("hours-posted") := input.facts["hours-posted"] if is_boolean(input.facts["hours-posted"])

told_fact("agreement-in-effect") := input.facts["agreement-in-effect"] if is_boolean(input.facts["agreement-in-effect"])

fact_pairs contains [id, value] if {
	some id in ["in-season", "weekly-open-hours", "hours-posted", "agreement-in-effect"]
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
missing := [id | some id in ["in-season", "weekly-open-hours", "hours-posted", "agreement-in-effect"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the hours it is open to the public this week is at least 20 hours,
#     unless at least one of these is true:
#       (i) it is from November to March;
#       (ii) the GreenThumb agreement is not in effect
met contains "twenty-hours" if facts["weekly-open-hours"] >= 20

# (b) a sign on the fence gives the group’s name, a contact,
#     that it is open to new members, and its open hours,
#     unless the GreenThumb agreement is not in effect
met contains "posted" if facts["hours-posted"] == true

# When (a) is not asked.
waived contains "twenty-hours" if facts["in-season"] == false

waived contains "twenty-hours" if facts["agreement-in-effect"] == false

# When (b) is not asked.
waived contains "posted" if facts["agreement-in-effect"] == false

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
#     "twenty-hours": "The garden is open to the public at least 20 hours a week
#       from April 1 to October 31."
#     posted: "A sign on the fence says when the garden is open to the public,
#       and that it is open to new members."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
