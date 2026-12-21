# METADATA
# title: "An event the garden can hold"
# description: >-
#   Events in the garden are free, sober, supervised, and for the garden.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-event-the-garden-can-hold"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-event-proposal"
#     title: "An event the garden can hold"
#     comments: "file://./comments.md#an-event-the-garden-can-hold"
#     kind: "permission"
#     topic: "events"
#     subject: "A proposed event"
#     action: "be approved"
#     facts:
#       - id: "charges-entry"
#         type: "yes-no"
#         label: "guests pay to take part, or tickets or merchandise are sold"
#         negative: "it is free, and nothing is sold"
#       - id: "donations-to-group"
#         type: "yes-no"
#         label: "any donations go to the garden"
#         negative: "donations go elsewhere"
#       - id: "alcohol"
#         type: "yes-no"
#         label: "there will be alcohol"
#         negative: "there will be no alcohol"
#       - id: "member-supervising"
#         type: "yes-no"
#         label: "a garden volunteer supervises it"
#         negative: "nobody from the garden supervises it"
#     requirements:
#       - id: "free"
#         condition: {match: "all", tests: [{fact: "charges-entry", is: false}]}
#         reason: "No event can require its guests to pay,
#           and nothing can be sold."
#       - id: "for-the-garden"
#         condition:
#           match: "all"
#           tests: [{fact: "donations-to-group", is: true}]
#         reason: "Any donations collected at it are for the garden itself."
#       - id: "sober"
#         condition: {match: "all", tests: [{fact: "alcohol", is: false}]}
#         reason: "Alcohol is never allowed in the garden."
#       - id: "supervised"
#         condition:
#           match: "all"
#           tests: [{fact: "member-supervising", is: true}]
#         reason: "A garden volunteer supervises it;
#           the Events Committee assigns one if need be."
#     standard: "events.fairgarden.org/policies/event-proposals"
package handbook["11th.garden"].policies["an-event-proposal"]

import rego.v1

# METADATA
# title: "An event the garden can hold"
# description: >-
#   A proposed event may be approved only if all of these are true:
#
#   (a) it is free, and nothing is sold;
#
#   (b) any donations go to the garden;
#
#   (c) there will be no alcohol;
#
#   (d) a garden volunteer supervises it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "charges-entry"
#     - "donations-to-group"
#     - "alcohol"
#     - "member-supervising"
#   standard: "events.fairgarden.org/policies/event-proposals"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# charges-entry: whether guests pay to take part,
# or tickets or merchandise are sold; true or false
# donations-to-group: whether any donations go to the garden; true or false
# alcohol: whether there will be alcohol; true or false
# member-supervising: whether a garden volunteer supervises it; true or false
told_fact("charges-entry") := input.facts["charges-entry"] if is_boolean(input.facts["charges-entry"])

told_fact("donations-to-group") := input.facts["donations-to-group"] if is_boolean(input.facts["donations-to-group"])

told_fact("alcohol") := input.facts.alcohol if is_boolean(input.facts.alcohol)

told_fact("member-supervising") := input.facts["member-supervising"] if is_boolean(input.facts["member-supervising"])

fact_pairs contains [id, value] if {
	some id in ["charges-entry", "donations-to-group", "alcohol", "member-supervising"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["charges-entry", "donations-to-group", "alcohol", "member-supervising"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is free, and nothing is sold
met contains "free" if facts["charges-entry"] == false

# (b) any donations go to the garden
met contains "for-the-garden" if facts["donations-to-group"] == true

# (c) there will be no alcohol
met contains "sober" if facts.alcohol == false

# (d) a garden volunteer supervises it
met contains "supervised" if facts["member-supervising"] == true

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
#     free: "No event can require its guests to pay, and nothing can be sold."
#     "for-the-garden": "Any donations collected at it are for the
#       garden itself."
#     sober: "Alcohol is never allowed in the garden."
#     supervised: "A garden volunteer supervises it;
#       the Events Committee assigns one if need be."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
