# METADATA
# title: "From Sprout to Sapling"
# description: >-
#   A Sapling is someone the garden has trained, seen give their time,
#   and a sponsor vouches for.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#from-sprout-to-sapling"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "finishing-probation"
#     title: "From Sprout to Sapling"
#     comments: "file://./comments.md#from-sprout-to-sapling"
#     kind: "permission"
#     topic: "membership"
#     subject: "A Sprout"
#     action: "become a Sapling, a new member"
#     facts:
#       - id: "months-on-trial"
#         type: "number"
#         label: "the time since they became a Sprout"
#         unit: "months"
#       - id: "trained"
#         type: "yes-no"
#         label: "they attended membership training"
#         negative: "they have not attended membership training"
#       - id: "hours-volunteered"
#         type: "number"
#         label: "the hours they have volunteered"
#         unit: "hours"
#       - id: "sponsor-reported"
#         type: "yes-no"
#         label: "their sponsor reported to the Membership Committee"
#         negative: "their sponsor has not reported"
#       - id: "members-approved"
#         type: "yes-no"
#         label: "the members approved them by a simple majority"
#         negative: "the members did not approve them"
#     requirements:
#       - id: "a-month"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "months-on-trial", compare: "at-least", to: {number: 1}}
#         reason: "Probation lasts between one and three months."
#       - id: "trained"
#         condition: {match: "all", tests: [{fact: "trained", is: true}]}
#         reason: "They attend membership training, and are a Certified Sprout."
#       - id: "eight-hours"
#         condition:
#           match: "all"
#           tests:
#             - fact: "hours-volunteered"
#               compare: "at-least"
#               to: {number: 8}
#         reason: "A Sprout volunteers at least 8 hours before becoming a
#           new member."
#       - id: "sponsor"
#         condition:
#           match: "all"
#           tests: [{fact: "sponsor-reported", is: true}]
#         reason: "Their sponsor reports to the Membership Committee
#           that they have the character and commitment."
#       - id: "voted"
#         condition:
#           match: "all"
#           tests: [{fact: "members-approved", is: true}]
#         reason: "The members approve them by a simple majority at the next
#           general meeting."
#     standard: "membership.fairgarden.org/policies/trial-membership"
package handbook["11th.garden"].policies["finishing-probation"]

import rego.v1

# METADATA
# title: "From Sprout to Sapling"
# description: >-
#   A Sprout may become a Sapling, a new member only if all of these are true:
#
#   (a) the time since they became a Sprout is at least 1 month;
#
#   (b) they attended membership training;
#
#   (c) the hours they have volunteered is at least 8 hours;
#
#   (d) their sponsor reported to the Membership Committee;
#
#   (e) the members approved them by a simple majority.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "months-on-trial"
#     - "trained"
#     - "hours-volunteered"
#     - "sponsor-reported"
#     - "members-approved"
#   standard: "membership.fairgarden.org/policies/trial-membership"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# months-on-trial: the time since they became a Sprout; a number of months
# trained: whether they attended membership training; true or false
# hours-volunteered: the hours they have volunteered; a number of hours
# sponsor-reported: whether their sponsor reported to the Membership Committee;
# true or false
# members-approved: whether the members approved them by a simple majority;
# true or false
told_fact("months-on-trial") := input.facts["months-on-trial"] if is_number(input.facts["months-on-trial"])

told_fact("trained") := input.facts.trained if is_boolean(input.facts.trained)

told_fact("hours-volunteered") := input.facts["hours-volunteered"] if is_number(input.facts["hours-volunteered"])

told_fact("sponsor-reported") := input.facts["sponsor-reported"] if is_boolean(input.facts["sponsor-reported"])

told_fact("members-approved") := input.facts["members-approved"] if is_boolean(input.facts["members-approved"])

fact_pairs contains [id, value] if {
	some id in ["months-on-trial", "trained", "hours-volunteered", "sponsor-reported", "members-approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["months-on-trial", "trained", "hours-volunteered", "sponsor-reported", "members-approved"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time since they became a Sprout is at least 1 month
met contains "a-month" if facts["months-on-trial"] >= 1

# (b) they attended membership training
met contains "trained" if facts.trained == true

# (c) the hours they have volunteered is at least 8 hours
met contains "eight-hours" if facts["hours-volunteered"] >= 8

# (d) their sponsor reported to the Membership Committee
met contains "sponsor" if facts["sponsor-reported"] == true

# (e) the members approved them by a simple majority
met contains "voted" if facts["members-approved"] == true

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
#     "a-month": "Probation lasts between one and three months."
#     trained: "They attend membership training, and are a Certified Sprout."
#     "eight-hours": "A Sprout volunteers at least 8 hours before becoming a
#       new member."
#     sponsor: "Their sponsor reports to the Membership Committee
#       that they have the character and commitment."
#     voted: "The members approve them by a simple majority at the next
#       general meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
