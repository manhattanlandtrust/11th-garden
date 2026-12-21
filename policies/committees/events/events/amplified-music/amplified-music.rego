# METADATA
# title: "Amplified music"
# description: >-
#   Amplified music in the garden is legal, and over before the
#   neighbors’ evening.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#amplified-music"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "amplified-music"
#     title: "Amplified music"
#     comments: "file://./comments.md#amplified-music"
#     kind: "permission"
#     topic: "events"
#     subject: "Amplified music"
#     action: "play in the garden"
#     terms:
#       - id: "permit-fee"
#         label: "What a sound permit costs"
#         type: "money"
#         value: 45
#     facts:
#       - id: "sound-permit"
#         type: "yes-no"
#         label: "there is a sound permit for it, posted on the gate"
#         negative: "there is no sound permit"
#       - id: "hours-of-music"
#         type: "number"
#         label: "how long the music plays"
#         unit: "hours"
#       - id: "ends-at"
#         type: "number"
#         label: "the hour it ends, on a 24-hour clock"
#     requirements:
#       - id: "permit"
#         condition: {match: "all", tests: [{fact: "sound-permit", is: true}]}
#         reason: "Amplified music needs a sound permit from the police
#           precinct, posted on the gate."
#       - id: "four-hours"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "hours-of-music", compare: "at-most", to: {number: 4}}
#         reason: "For 4 hours at most."
#       - id: "by-seven"
#         condition:
#           match: "all"
#           tests: [{fact: "ends-at", compare: "at-most", to: {number: 19}}]
#         reason: "Ending by 7 pm."
#     standard: "events.fairgarden.org/policies/amplified-sound"
package handbook["11th.garden"].policies["amplified-music"]

import rego.v1

# METADATA
# title: "Amplified music"
# description: >-
#   Amplified music may play in the garden only if all of these are true:
#
#   (a) there is a sound permit for it, posted on the gate;
#
#   (b) how long the music plays is at most 4 hours;
#
#   (c) the hour it ends, on a 24-hour clock is at most 19.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "sound-permit"
#     - "hours-of-music"
#     - "ends-at"
#   terms:
#     - "permit-fee"
#   standard: "events.fairgarden.org/policies/amplified-sound"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# What a sound permit costs
	"permit-fee": 45,
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# sound-permit: whether there is a sound permit for it, posted on the gate;
# true or false
# hours-of-music: how long the music plays; a number of hours
# ends-at: the hour it ends, on a 24-hour clock; a number
told_fact("sound-permit") := input.facts["sound-permit"] if is_boolean(input.facts["sound-permit"])

told_fact("hours-of-music") := input.facts["hours-of-music"] if is_number(input.facts["hours-of-music"])

told_fact("ends-at") := input.facts["ends-at"] if is_number(input.facts["ends-at"])

fact_pairs contains [id, value] if {
	some id in ["sound-permit", "hours-of-music", "ends-at"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["sound-permit", "hours-of-music", "ends-at"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) there is a sound permit for it, posted on the gate
met contains "permit" if facts["sound-permit"] == true

# (b) how long the music plays is at most 4 hours
met contains "four-hours" if facts["hours-of-music"] <= 4

# (c) the hour it ends, on a 24-hour clock is at most 19
met contains "by-seven" if facts["ends-at"] <= 19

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
#     permit: "Amplified music needs a sound permit from the police precinct,
#       posted on the gate."
#     "four-hours": "For 4 hours at most."
#     "by-seven": "Ending by 7 pm."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
