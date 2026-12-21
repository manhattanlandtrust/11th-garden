# METADATA
# title: "Using the hydrant"
# description: "The garden waters from the hydrant only as its permit allows."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-the-hydrant"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-the-hydrant"
#     title: "Using the hydrant"
#     comments: "file://./comments.md#using-the-hydrant"
#     kind: "permission"
#     topic: "spaces"
#     subject: "The garden"
#     action: "use the fire hydrant"
#     terms:
#       - id: "season"
#         label: "When the permit runs"
#         type: "text"
#         value: "April 1 to October 31, 7 am to 9 pm"
#     facts:
#       - id: "permit-in-effect"
#         type: "yes-no"
#         label: "this year’s permit is in effect"
#         negative: "there is no permit this year"
#       - id: "in-season"
#         type: "yes-no"
#         label: "it is from April 1 to October 31"
#         negative: "it is from November to March"
#       - id: "hour"
#         type: "number"
#         label: "the hour, on a 24-hour clock"
#     requirements:
#       - id: "permit"
#         condition:
#           match: "all"
#           tests: [{fact: "permit-in-effect", is: true}]
#         reason: "Only with this year’s hydrant permit, renewed each March."
#       - id: "season"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "in-season", is: true}
#             - {fact: "hour", compare: "at-least", to: {number: 7}}
#             - {fact: "hour", compare: "less-than", to: {number: 21}}
#         reason: "From April 1 to October 31, between 7 am and 9 pm."
#     standard: "operations.fairgarden.org/policies/water-use"
package handbook["11th.garden"].policies["using-the-hydrant"]

import rego.v1

# METADATA
# title: "Using the hydrant"
# description: >-
#   The garden may use the fire hydrant only if all of these are true:
#
#   (a) this year’s permit is in effect;
#
#   (b) all of these are true:
#         (i) it is from April 1 to October 31;
#         (ii) the hour, on a 24-hour clock is at least 7;
#         (iii) the hour, on a 24-hour clock is less than 21.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "permit-in-effect"
#     - "in-season"
#     - "hour"
#   terms:
#     - "season"
#   standard: "operations.fairgarden.org/policies/water-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# When the permit runs
	"season": "April 1 to October 31, 7 am to 9 pm",
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# permit-in-effect: whether this year’s permit is in effect; true or false
# in-season: whether it is from April 1 to October 31; true or false
# hour: the hour, on a 24-hour clock; a number
told_fact("permit-in-effect") := input.facts["permit-in-effect"] if is_boolean(input.facts["permit-in-effect"])

told_fact("in-season") := input.facts["in-season"] if is_boolean(input.facts["in-season"])

told_fact("hour") := input.facts.hour if is_number(input.facts.hour)

fact_pairs contains [id, value] if {
	some id in ["permit-in-effect", "in-season", "hour"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["permit-in-effect", "in-season", "hour"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) this year’s permit is in effect
met contains "permit" if facts["permit-in-effect"] == true

# (b) all of these are true:
#       (i) it is from April 1 to October 31;
#       (ii) the hour, on a 24-hour clock is at least 7;
#       (iii) the hour, on a 24-hour clock is less than 21
met contains "season" if {
	facts["in-season"] == true
	facts.hour >= 7
	facts.hour < 21
}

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
#     permit: "Only with this year’s hydrant permit, renewed each March."
#     season: "From April 1 to October 31, between 7 am and 9 pm."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
