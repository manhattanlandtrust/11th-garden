# METADATA
# title: "During a suspension"
# description: "A suspension means something, for its whole length."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#during-a-suspension"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "during-a-suspension"
#     title: "During a suspension"
#     comments: "file://./comments.md#during-a-suspension"
#     kind: "permission"
#     topic: "conduct"
#     subject: "A suspended member"
#     verb: "is"
#     action: "keeping to their suspension"
#     facts:
#       - id: "suspension"
#         type: "choice"
#         label: "what they are suspended from"
#         choices:
#           - {id: "events", label: "event attendance"}
#           - {id: "visits", label: "visiting privileges"}
#       - id: "at-an-event"
#         type: "yes-no"
#         label: "they are at a garden event"
#         negative: "they are at no garden event"
#       - id: "on-the-property"
#         type: "yes-no"
#         label: "they are on the garden property"
#         negative: "they are off the garden property"
#       - id: "has-key"
#         type: "yes-no"
#         label: "they still have their key"
#         negative: "they have handed in their key"
#     requirements:
#       - id: "no-events"
#         condition: {match: "all", tests: [{fact: "at-an-event", is: false}]}
#         reason: "During a suspension, the member cannot attend any
#           garden events."
#       - id: "off-the-property"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "on-the-property", is: false}
#             - {fact: "has-key", is: false}
#         unless:
#           match: "all"
#           tests: [{fact: "suspension", among: ["events"]}]
#         reason: "During a visiting suspension,
#           the member forfeits their key and cannot be on the garden property."
#     standard: "membership.fairgarden.org/policies/suspension"
package handbook["11th.garden"].policies["during-a-suspension"]

import rego.v1

# METADATA
# title: "During a suspension"
# description: >-
#   A suspended member is keeping to their suspension only
#   if all of these are true:
#
#   (a) they are at no garden event;
#
#   (b) all of these are true:
#         (i) they are off the garden property;
#         (ii) they have handed in their key;
#       unless what they are suspended from is event attendance.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "suspension"
#     - "at-an-event"
#     - "on-the-property"
#     - "has-key"
#   standard: "membership.fairgarden.org/policies/suspension"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# suspension: what they are suspended from; one of events, visits
# at-an-event: whether they are at a garden event; true or false
# on-the-property: whether they are on the garden property; true or false
# has-key: whether they still have their key; true or false
told_fact("suspension") := input.facts.suspension if {
	is_string(input.facts.suspension)
	input.facts.suspension in {"events", "visits"}
}

told_fact("at-an-event") := input.facts["at-an-event"] if is_boolean(input.facts["at-an-event"])

told_fact("on-the-property") := input.facts["on-the-property"] if is_boolean(input.facts["on-the-property"])

told_fact("has-key") := input.facts["has-key"] if is_boolean(input.facts["has-key"])

fact_pairs contains [id, value] if {
	some id in ["suspension", "at-an-event", "on-the-property", "has-key"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["suspension", "at-an-event", "on-the-property", "has-key"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are at no garden event
met contains "no-events" if facts["at-an-event"] == false

# (b) all of these are true:
#       (i) they are off the garden property;
#       (ii) they have handed in their key;
#     unless what they are suspended from is event attendance
met contains "off-the-property" if {
	facts["on-the-property"] == false
	facts["has-key"] == false
}

# When (b) is not asked.
waived contains "off-the-property" if facts.suspension == "events"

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
#     "no-events": "During a suspension, the member cannot attend any
#       garden events."
#     "off-the-property": "During a visiting suspension,
#       the member forfeits their key and cannot be on the garden property."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
