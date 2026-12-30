# METADATA
# title: "The general meetings"
# description: "Members know when to come, and are reminded."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-general-meetings"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-general-meetings"
#     title: "The general meetings"
#     comments: "file://./comments.md#the-general-meetings"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A general meeting"
#     action: "be held"
#     terms:
#       - id: "week"
#         label: "In which week of the month"
#         type: "choice"
#         value: "second"
#         choices: [{id: "second", label: "second"}]
#       - id: "day"
#         label: "On which day of the week"
#         type: "choice"
#         value: "monday"
#         choices: [{id: "monday", label: "Monday"}]
#       - id: "starts"
#         label: "When it starts"
#         type: "time"
#         value: "18:30"
#       - id: "ends"
#         label: "When it ends"
#         type: "time"
#         value: "19:30"
#       - id: "reminder-days"
#         label: "How long before a meeting members are called"
#         type: "number"
#         value: 2
#         unit: "days"
#       - id: "months"
#         label: "In which months"
#         type: "months"
#         value:
#           - "march"
#           - "april"
#           - "may"
#           - "june"
#           - "july"
#           - "august"
#           - "september"
#           - "october"
#     facts:
#       - id: "in-season"
#         type: "yes-no"
#         label: "it is from March through October"
#         negative: "it is from November through February"
#       - id: "on-the-set-day"
#         type: "yes-no"
#         label: "it is the second Monday of the month"
#         negative: "it is not the second Monday"
#       - id: "on-the-fallback-day"
#         type: "yes-no"
#         label: "it is the Sunday after an inconvenient second Monday"
#         negative: "it is not the Sunday after one"
#       - id: "notice-posted"
#         type: "yes-no"
#         label: "notice was posted on the bulletin board"
#         negative: "no notice was posted"
#     requirements:
#       - id: "in-season"
#         condition: {match: "all", tests: [{fact: "in-season", is: true}]}
#         reason: "General meetings are held from March through October."
#       - id: "on-the-set-day"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "on-the-set-day", is: true}
#             - {fact: "on-the-fallback-day", is: true}
#         reason: "They are on the second Monday of the month,
#           or the Sunday after when that day does not suit."
#       - id: "posted"
#         condition: {match: "all", tests: [{fact: "notice-posted", is: true}]}
#         reason: "Notice is posted on the garden bulletin board,
#           and members are called two days before."
#     standard: "meetings.fairgarden.org/policies/regular-meetings"
package handbook["11th.garden"].policies["the-general-meetings"]

import rego.v1

# METADATA
# title: "The general meetings"
# description: >-
#   A general meeting may be held only if all of these are true:
#
#   (a) it is from March through October;
#
#   (b) at least one of these is true:
#         (i) it is the second Monday of the month;
#         (ii) it is the Sunday after an inconvenient second Monday;
#   (c) notice was posted on the bulletin board.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "in-season"
#     - "on-the-set-day"
#     - "on-the-fallback-day"
#     - "notice-posted"
#   terms:
#     - "week"
#     - "day"
#     - "starts"
#     - "ends"
#     - "reminder-days"
#     - "months"
#   standard: "meetings.fairgarden.org/policies/regular-meetings"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# In which week of the month
	"week": "second",
	# On which day of the week
	"day": "monday",
	# When it starts
	"starts": "18:30",
	# When it ends
	"ends": "19:30",
	# How long before a meeting members are called
	"reminder-days": 2,
	# In which months
	"months": ["march", "april", "may", "june", "july", "august", "september", "october"],
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-season: whether it is from March through October; true or false
# on-the-set-day: whether it is the second Monday of the month; true or false
# on-the-fallback-day: whether it is the Sunday after an inconvenient second
# Monday; true or false
# notice-posted: whether notice was posted on the bulletin board; true or false
told_fact("in-season") := input.facts["in-season"] if is_boolean(input.facts["in-season"])

told_fact("on-the-set-day") := input.facts["on-the-set-day"] if is_boolean(input.facts["on-the-set-day"])

told_fact("on-the-fallback-day") := input.facts["on-the-fallback-day"] if is_boolean(input.facts["on-the-fallback-day"])

told_fact("notice-posted") := input.facts["notice-posted"] if is_boolean(input.facts["notice-posted"])

fact_pairs contains [id, value] if {
	some id in ["in-season", "on-the-set-day", "on-the-fallback-day", "notice-posted"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-season", "on-the-set-day", "on-the-fallback-day", "notice-posted"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is from March through October
met contains "in-season" if facts["in-season"] == true

# (b) at least one of these is true:
#       (i) it is the second Monday of the month;
#       (ii) it is the Sunday after an inconvenient second Monday
met contains "on-the-set-day" if facts["on-the-set-day"] == true

met contains "on-the-set-day" if facts["on-the-fallback-day"] == true

# (c) notice was posted on the bulletin board
met contains "posted" if facts["notice-posted"] == true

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
#     "in-season": "General meetings are held from March through October."
#     "on-the-set-day": "They are on the second Monday of the month,
#       or the Sunday after when that day does not suit."
#     posted: "Notice is posted on the garden bulletin board,
#       and members are called two days before."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
