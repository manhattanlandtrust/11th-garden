# METADATA
# title: "When dues are due"
# description: "A newcomer has a month to change their mind before paying."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#when-dues-are-due"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "when-dues-are-due"
#     title: "When dues are due"
#     comments: "file://./comments.md#when-dues-are-due"
#     kind: "permission"
#     topic: "money"
#     subject: "A new member"
#     verb: "is"
#     action: "owing their dues"
#     facts:
#       - id: "days-since-joining"
#         type: "number"
#         label: "the time since they filled out their application"
#         unit: "days"
#     requirements:
#       - id: "a-month-on"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-since-joining"
#               compare: "at-least"
#               to: {number: 30}
#         reason: "Dues are due a month after someone becomes a Sprout."
#     standard: "membership.fairgarden.org/policies/dues-timing"
package handbook["11th.garden"].policies["when-dues-are-due"]

import rego.v1

# METADATA
# title: "When dues are due"
# description: >-
#   A new member is owing their dues only if the time since they filled out
#   their application is at least 30 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "days-since-joining"
#   standard: "membership.fairgarden.org/policies/dues-timing"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# days-since-joining: the time since they filled out their application;
# a number of days
told_fact("days-since-joining") := input.facts["days-since-joining"] if is_number(input.facts["days-since-joining"])

fact_pairs contains ["days-since-joining", value] if value := told_fact("days-since-joining")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["days-since-joining"] if not "days-since-joining" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time since they filled out their application is at least 30 days
met contains "a-month-on" if facts["days-since-joining"] >= 30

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
#     "a-month-on": "Dues are due a month after someone becomes a Sprout."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
