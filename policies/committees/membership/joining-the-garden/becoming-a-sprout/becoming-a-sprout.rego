# METADATA
# title: "Becoming a Sprout"
# description: "Someone takes a member’s place only after showing they mean it."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#becoming-a-sprout"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "becoming-a-sprout"
#     title: "Becoming a Sprout"
#     comments: "file://./comments.md#becoming-a-sprout"
#     kind: "permission"
#     topic: "membership"
#     subject: "Someone"
#     action: "become a Sprout"
#     facts:
#       - id: "came-to-a-meeting"
#         type: "yes-no"
#         label: "they came to a monthly meeting"
#         negative: "they have not come to a meeting"
#       - id: "days-before-meeting"
#         type: "number"
#         label: "the time between applying and the meeting"
#         unit: "days"
#       - id: "commitments-agreed"
#         type: "yes-no"
#         label: "they agreed on the application to the meetings, the opening,
#           and the rules"
#         negative: "they did not agree to them"
#     requirements:
#       - id: "came"
#         condition:
#           match: "all"
#           tests: [{fact: "came-to-a-meeting", is: true}]
#         reason: "Come to a garden meeting first."
#       - id: "in-time"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-before-meeting"
#               compare: "at-least"
#               to: {number: 14}
#         reason: "Fill in the membership application at least two weeks before
#           the meeting."
#       - id: "agreed"
#         condition:
#           match: "all"
#           tests: [{fact: "commitments-agreed", is: true}]
#         reason: "The application asks them to agree that the monthly meetings
#           and opening the garden are required,
#           and that personal events are generally not allowed,
#           and alcohol or late-night access never."
#     standard: "membership.fairgarden.org/policies/joining"
package handbook["11th.garden"].policies["becoming-a-sprout"]

import rego.v1

# METADATA
# title: "Becoming a Sprout"
# description: >-
#   Someone may become a Sprout only if all of these are true:
#
#   (a) they came to a monthly meeting;
#
#   (b) the time between applying and the meeting is at least 14 days;
#
#   (c) they agreed on the application to the meetings, the opening,
#   and the rules.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "came-to-a-meeting"
#     - "days-before-meeting"
#     - "commitments-agreed"
#   standard: "membership.fairgarden.org/policies/joining"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# came-to-a-meeting: whether they came to a monthly meeting; true or false
# days-before-meeting: the time between applying and the meeting;
# a number of days
# commitments-agreed: whether they agreed on the application to the meetings,
# the opening, and the rules; true or false
told_fact("came-to-a-meeting") := input.facts["came-to-a-meeting"] if is_boolean(input.facts["came-to-a-meeting"])

told_fact("days-before-meeting") := input.facts["days-before-meeting"] if is_number(input.facts["days-before-meeting"])

told_fact("commitments-agreed") := input.facts["commitments-agreed"] if is_boolean(input.facts["commitments-agreed"])

fact_pairs contains [id, value] if {
	some id in ["came-to-a-meeting", "days-before-meeting", "commitments-agreed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["came-to-a-meeting", "days-before-meeting", "commitments-agreed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they came to a monthly meeting
met contains "came" if facts["came-to-a-meeting"] == true

# (b) the time between applying and the meeting is at least 14 days
met contains "in-time" if facts["days-before-meeting"] >= 14

# (c) they agreed on the application to the meetings, the opening, and the rules
met contains "agreed" if facts["commitments-agreed"] == true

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
#     came: "Come to a garden meeting first."
#     "in-time": "Fill in the membership application at least two weeks before
#       the meeting."
#     agreed: "The application asks them to agree that the monthly meetings
#       and opening the garden are required, and
#       that personal events are generally not allowed,
#       and alcohol or late-night access never."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
