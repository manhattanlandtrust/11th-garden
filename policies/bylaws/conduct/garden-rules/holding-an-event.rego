# METADATA
# title: "Holding an event"
# description: >-
#   The Events Committee knows of every gathering beyond the everyday.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#holding-an-event"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "holding-an-event"
#     title: "Holding an event"
#     comments: "file://./comments.md#holding-an-event"
#     kind: "permission"
#     topic: "events"
#     subject: "An event"
#     action: "be held in the garden"
#     facts:
#       - id: "regular-activity"
#         type: "yes-no"
#         label: "it is part of the normal running of the garden"
#         negative: "it is outside the normal running of the garden"
#       - id: "invited-guests"
#         type: "number"
#         label: "the number of guests invited, by everyone, to the gathering"
#       - id: "event-endorsed"
#         type: "yes-no"
#         label: "the Events Committee approved it"
#         negative: "the Events Committee has not approved it"
#     requirements:
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "event-endorsed", is: true}]}
#         unless:
#           match: "all"
#           tests:
#             - {fact: "regular-activity", is: true}
#             - {fact: "invited-guests", compare: "at-most", to: {number: 5}}
#         reason: "An event outside the normal running of the garden,
#           or of more than 5 invited guests in all,
#           is approved by the Events Committee first."
#     standard: "events.fairgarden.org/policies/event-approval"
package handbook["11th.garden"].policies["holding-an-event"]

import rego.v1

# METADATA
# title: "Holding an event"
# description: "An event may be held in the garden only
#   if the Events Committee approved it, unless all of these are true:\n  (i) it
#   is part of the normal running of the garden;\n  (ii) the number of guests
#   invited, by everyone, to the gathering is at most 5."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "regular-activity"
#     - "invited-guests"
#     - "event-endorsed"
#   standard: "events.fairgarden.org/policies/event-approval"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# regular-activity: whether it is part of the normal running of the garden;
# true or false
# invited-guests: the number of guests invited, by everyone, to the gathering;
# a number
# event-endorsed: whether the Events Committee approved it; true or false
told_fact("regular-activity") := input.facts["regular-activity"] if is_boolean(input.facts["regular-activity"])

told_fact("invited-guests") := input.facts["invited-guests"] if is_number(input.facts["invited-guests"])

told_fact("event-endorsed") := input.facts["event-endorsed"] if is_boolean(input.facts["event-endorsed"])

fact_pairs contains [id, value] if {
	some id in ["regular-activity", "invited-guests", "event-endorsed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["regular-activity", "invited-guests", "event-endorsed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Events Committee approved it, unless all of these are true:
#       (i) it is part of the normal running of the garden;
#       (ii) the number of guests invited, by everyone,
#            to the gathering is at most 5
met contains "approved" if facts["event-endorsed"] == true

# When (a) is not asked.
waived contains "approved" if {
	facts["regular-activity"] == true
	facts["invited-guests"] <= 5
}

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
#     approved: "An event outside the normal running of the garden,
#       or of more than 5 invited guests in all,
#       is approved by the Events Committee first."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
