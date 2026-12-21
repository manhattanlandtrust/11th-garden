# METADATA
# title: "How serious an offense is"
# description: >-
#   Everyone knows which offenses lead to a fine, and which to a suspension.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#how-serious-an-offense-is"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "how-serious-it-is"
#     title: "How serious an offense is"
#     comments: "file://./comments.md#how-serious-an-offense-is"
#     kind: "choice"
#     topic: "conduct"
#     lead: "An offense is"
#     facts:
#       - id: "offense"
#         type: "choice"
#         label: "what they did"
#         choices:
#           - id: "littering"
#             label: "littering, or not cleaning correctly before closing"
#           - id: "alcohol"
#             label: "alcoholic beverages"
#           - id: "noise"
#             label: "loud music or unnecessary noise"
#           - id: "disrespect"
#             label: "yelling or disrespect"
#           - id: "borrowing-without-permission"
#             label: "borrowing from the garden without permission"
#           - id: "neglected-plot"
#             label: "a neglected plot"
#           - id: "unpaid-dues"
#             label: "unpaid dues"
#           - id: "refusing-a-fine"
#             label: "refusing to pay a fine"
#           - id: "stealing"
#             label: "stealing"
#           - id: "abuse"
#             label: "abusive behavior"
#           - id: "unapproved-project"
#             label: "an unapproved project"
#           - id: "unapproved-fundraising"
#             label: "unapproved fundraising"
#           - id: "unapproved-event"
#             label: "an unapproved event"
#           - id: "throwing-away-without-a-vote"
#             label: "throwing things away without voting"
#           - id: "gate-unlocked"
#             label: "a gate left unlocked"
#           - id: "giving-away-a-key"
#             label: "giving away the garden key"
#           - id: "after-ten"
#             label: "being in the garden open after 10 pm"
#           - id: "other"
#             label: "something else"
#     outcomes:
#       - {id: "minor", label: "a minor issue"}
#       - {id: "serious", label: "a serious issue"}
#       - {id: "unlisted", label: "neither: the procedure does not list it"}
#     cases:
#       - id: "minor"
#         condition:
#           match: "all"
#           tests:
#             - fact: "offense"
#               among:
#                 - "littering"
#                 - "alcohol"
#                 - "noise"
#                 - "disrespect"
#                 - "borrowing-without-permission"
#                 - "neglected-plot"
#                 - "unpaid-dues"
#         outcome: "minor"
#       - id: "serious"
#         condition:
#           match: "all"
#           tests:
#             - fact: "offense"
#               among:
#                 - "refusing-a-fine"
#                 - "stealing"
#                 - "abuse"
#                 - "unapproved-project"
#                 - "unapproved-fundraising"
#                 - "unapproved-event"
#                 - "throwing-away-without-a-vote"
#                 - "gate-unlocked"
#                 - "giving-away-a-key"
#                 - "after-ten"
#         outcome: "serious"
#     otherwise: "unlisted"
#     standard: "membership.fairgarden.org/policies/offense-severity"
package handbook["11th.garden"].policies["how-serious-it-is"]

import rego.v1

# METADATA
# title: "How serious an offense is"
# description: >-
#   An offense is the first of these that applies:
#
#   (a) a minor issue, if what they did is littering,
#   or not cleaning correctly before closing, alcoholic beverages,
#   loud music or unnecessary noise, yelling or disrespect,
#   borrowing from the garden without permission, a neglected plot,
#   or unpaid dues;
#
#   (b) a serious issue, if what they did is refusing to pay a fine, stealing,
#   abusive behavior, an unapproved project, unapproved fundraising,
#   an unapproved event, throwing things away without voting,
#   a gate left unlocked, giving away the garden key,
#   or being in the garden open after 10 pm;
#
#   (c) neither: the procedure does not list it, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "conduct"
#   facts:
#     - "offense"
#   standard: "membership.fairgarden.org/policies/offense-severity"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# offense: what they did; one of littering, alcohol, noise, disrespect,
# borrowing-without-permission, neglected-plot, unpaid-dues, refusing-a-fine,
# stealing, abuse, unapproved-project, unapproved-fundraising, unapproved-event,
# throwing-away-without-a-vote, gate-unlocked, giving-away-a-key,
# after-ten, other
told_fact("offense") := input.facts.offense if {
	is_string(input.facts.offense)
	input.facts.offense in {
		"littering",
		"alcohol",
		"noise",
		"disrespect",
		"borrowing-without-permission",
		"neglected-plot",
		"unpaid-dues",
		"refusing-a-fine",
		"stealing",
		"abuse",
		"unapproved-project",
		"unapproved-fundraising",
		"unapproved-event",
		"throwing-away-without-a-vote",
		"gate-unlocked",
		"giving-away-a-key",
		"after-ten",
		"other",
	}
}

fact_pairs contains ["offense", value] if value := told_fact("offense")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["offense"] if not "offense" in told

# (a) a minor issue, if what they did is littering,
#     or not cleaning correctly before closing, alcoholic beverages,
#     loud music or unnecessary noise, yelling or disrespect,
#     borrowing from the garden without permission, a neglected plot,
#     or unpaid dues
fits contains "minor" if {
	facts.offense in {
		"littering",
		"alcohol",
		"noise",
		"disrespect",
		"borrowing-without-permission",
		"neglected-plot",
		"unpaid-dues",
	}
}

# (b) a serious issue, if what they did is refusing to pay a fine, stealing,
#     abusive behavior, an unapproved project, unapproved fundraising,
#     an unapproved event, throwing things away without voting,
#     a gate left unlocked, giving away the garden key,
#     or being in the garden open after 10 pm
fits contains "serious" if {
	facts.offense in {
		"refusing-a-fine",
		"stealing",
		"abuse",
		"unapproved-project",
		"unapproved-fundraising",
		"unapproved-event",
		"throwing-away-without-a-vote",
		"gate-unlocked",
		"giving-away-a-key",
		"after-ten",
	}
}

default first_fit := "unlisted"

# The first case that fits is the answer, and otherwise the last.
first_fit := "minor" if {
	"minor" in fits
} else := "serious" if {
	"serious" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"minor": "a minor issue",
	"serious": "a serious issue",
	"unlisted": "neither: the procedure does not list it",
}
