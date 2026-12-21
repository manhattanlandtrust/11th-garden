# METADATA
# title: "The garden’s hours"
# description: >-
#   The neighbors get their quiet, and the garden is shut and empty at night.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-gardens-hours"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-gardens-hours"
#     title: "The garden’s hours"
#     comments: "file://./comments.md#the-gardens-hours"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Someone"
#     action: "be in the garden, as they are, at that hour"
#     facts:
#       - id: "making-noise"
#         type: "yes-no"
#         label: "music or a radio is on, or they are in the back half of
#           the garden"
#         negative: "it is quiet, and they are in the front half"
#       - id: "weekend-night"
#         type: "yes-no"
#         label: "it is a Friday or a Saturday"
#         negative: "it is Sunday to Thursday"
#       - id: "hour"
#         type: "number"
#         label: "the hour, on a 24-hour clock"
#         help: "19.5 is 7:30 pm"
#       - id: "is-member"
#         type: "yes-no"
#         label: "they are a member"
#         negative: "they are a member of the public"
#     requirements:
#       - id: "quiet"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "making-noise", is: false}
#             - {fact: "hour", compare: "less-than", to: {number: 19}}
#         unless: {match: "all", tests: [{fact: "weekend-night", is: true}]}
#         reason: "Music and the radio are off, and the back half of the garden
#           closed, by 7 pm, Sunday to Thursday."
#       - id: "quiet-weekend"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "making-noise", is: false}
#             - {fact: "hour", compare: "less-than", to: {number: 20}}
#         unless: {match: "all", tests: [{fact: "weekend-night", is: false}]}
#         reason: "Music and the radio are off, and the back half of the garden
#           closed, by 8 pm on Friday and Saturday."
#       - id: "public"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "is-member", is: true}
#             - {fact: "hour", compare: "less-than", to: {number: 20}}
#         unless: {match: "all", tests: [{fact: "weekend-night", is: true}]}
#         reason: "The garden is closed to the public by 8 pm,
#           Sunday to Thursday."
#       - id: "public-weekend"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "is-member", is: true}
#             - {fact: "hour", compare: "less-than", to: {number: 21}}
#         unless: {match: "all", tests: [{fact: "weekend-night", is: false}]}
#         reason: "The garden is closed to the public by 9 pm on Friday
#           and Saturday."
#       - id: "empty"
#         condition:
#           match: "all"
#           tests: [{fact: "hour", compare: "less-than", to: {number: 21}}]
#         unless: {match: "all", tests: [{fact: "weekend-night", is: true}]}
#         reason: "The garden is locked and empty by 9 pm, Sunday to Thursday."
#       - id: "empty-weekend"
#         condition:
#           match: "all"
#           tests: [{fact: "hour", compare: "less-than", to: {number: 22}}]
#         unless: {match: "all", tests: [{fact: "weekend-night", is: false}]}
#         reason: "The garden is locked and empty by 10 pm on Friday
#           and Saturday."
#       - id: "morning"
#         condition:
#           match: "all"
#           tests: [{fact: "hour", compare: "at-least", to: {number: 6}}]
#         reason: "It stays empty through the night, until 6 am."
#     standard: "operations.fairgarden.org/policies/hours-of-use"
package handbook["11th.garden"].policies["the-gardens-hours"]

import rego.v1

# METADATA
# title: "The garden’s hours"
# description: >-
#   Someone may be in the garden, as they are, at that hour only
#   if all of these are true:
#
#   (a) at least one of these is true:
#         (i) it is quiet, and they are in the front half;
#         (ii) the hour, on a 24-hour clock is less than 19;
#       unless it is a Friday or a Saturday;
#   (b) at least one of these is true:
#         (i) it is quiet, and they are in the front half;
#         (ii) the hour, on a 24-hour clock is less than 20;
#       unless it is Sunday to Thursday;
#   (c) at least one of these is true:
#         (i) they are a member;
#         (ii) the hour, on a 24-hour clock is less than 20;
#       unless it is a Friday or a Saturday;
#   (d) at least one of these is true:
#         (i) they are a member;
#         (ii) the hour, on a 24-hour clock is less than 21;
#       unless it is Sunday to Thursday;
#   (e) the hour, on a 24-hour clock is less than 21,
#   unless it is a Friday or a Saturday;
#
#   (f) the hour, on a 24-hour clock is less than 22,
#   unless it is Sunday to Thursday;
#
#   (g) the hour, on a 24-hour clock is at least 6.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "making-noise"
#     - "weekend-night"
#     - "hour"
#     - "is-member"
#   standard: "operations.fairgarden.org/policies/hours-of-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# making-noise: whether music or a radio is on, or they are in the back half of
# the garden; true or false
# weekend-night: whether it is a Friday or a Saturday; true or false
# hour: the hour, on a 24-hour clock; a number
# is-member: whether they are a member; true or false
told_fact("making-noise") := input.facts["making-noise"] if is_boolean(input.facts["making-noise"])

told_fact("weekend-night") := input.facts["weekend-night"] if is_boolean(input.facts["weekend-night"])

told_fact("hour") := input.facts.hour if is_number(input.facts.hour)

told_fact("is-member") := input.facts["is-member"] if is_boolean(input.facts["is-member"])

fact_pairs contains [id, value] if {
	some id in ["making-noise", "weekend-night", "hour", "is-member"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["making-noise", "weekend-night", "hour", "is-member"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) it is quiet, and they are in the front half;
#       (ii) the hour, on a 24-hour clock is less than 19;
#     unless it is a Friday or a Saturday
met contains "quiet" if facts["making-noise"] == false

met contains "quiet" if facts.hour < 19

# (b) at least one of these is true:
#       (i) it is quiet, and they are in the front half;
#       (ii) the hour, on a 24-hour clock is less than 20;
#     unless it is Sunday to Thursday
met contains "quiet-weekend" if facts["making-noise"] == false

met contains "quiet-weekend" if facts.hour < 20

# (c) at least one of these is true:
#       (i) they are a member;
#       (ii) the hour, on a 24-hour clock is less than 20;
#     unless it is a Friday or a Saturday
met contains "public" if facts["is-member"] == true

met contains "public" if facts.hour < 20

# (d) at least one of these is true:
#       (i) they are a member;
#       (ii) the hour, on a 24-hour clock is less than 21;
#     unless it is Sunday to Thursday
met contains "public-weekend" if facts["is-member"] == true

met contains "public-weekend" if facts.hour < 21

# (e) the hour, on a 24-hour clock is less than 21,
#     unless it is a Friday or a Saturday
met contains "empty" if facts.hour < 21

# (f) the hour, on a 24-hour clock is less than 22,
#     unless it is Sunday to Thursday
met contains "empty-weekend" if facts.hour < 22

# (g) the hour, on a 24-hour clock is at least 6
met contains "morning" if facts.hour >= 6

# When (a) is not asked.
waived contains "quiet" if facts["weekend-night"] == true

# When (b) is not asked.
waived contains "quiet-weekend" if facts["weekend-night"] == false

# When (c) is not asked.
waived contains "public" if facts["weekend-night"] == true

# When (d) is not asked.
waived contains "public-weekend" if facts["weekend-night"] == false

# When (e) is not asked.
waived contains "empty" if facts["weekend-night"] == true

# When (f) is not asked.
waived contains "empty-weekend" if facts["weekend-night"] == false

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
#     quiet: "Music and the radio are off, and the back half of the garden
#       closed, by 7 pm, Sunday to Thursday."
#     "quiet-weekend": "Music and the radio are off,
#       and the back half of the garden closed, by 8 pm on Friday and Saturday."
#     public: "The garden is closed to the public by 8 pm, Sunday to Thursday."
#     "public-weekend": "The garden is closed to the public by 9 pm on Friday
#       and Saturday."
#     empty: "The garden is locked and empty by 9 pm, Sunday to Thursday."
#     "empty-weekend": "The garden is locked and empty by 10 pm on Friday
#       and Saturday."
#     morning: "It stays empty through the night, until 6 am."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
