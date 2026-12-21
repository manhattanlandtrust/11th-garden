# METADATA
# title: "The next step"
# description: >-
#   The same thing happens to everyone who breaks a rule:
#   warnings first, then a fine for something minor, or suspensions,
#   each longer, for something serious.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-next-step"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-next-step"
#     title: "The next step"
#     comments: "file://./comments.md#the-next-step"
#     kind: "choice"
#     topic: "conduct"
#     lead: "For a member who breaks a rule, the next step is"
#     facts:
#       - id: "severity"
#         type: "choice"
#         label: "how serious it is"
#         choices:
#           - {id: "minor", label: "a minor issue"}
#           - {id: "serious", label: "a serious issue"}
#       - id: "last-step"
#         type: "choice"
#         label: "the last step already taken"
#         choices:
#           - {id: "none", label: "none yet"}
#           - {id: "warned", label: "a verbal warning"}
#           - {id: "warned-in-writing", label: "a written warning"}
#           - {id: "fined", label: "a fine"}
#           - {id: "events-two-weeks", label: "two weeks without events"}
#           - {id: "events-a-month", label: "a month without events"}
#           - {id: "visits-two-weeks", label: "two weeks without visiting"}
#           - {id: "visits-a-month", label: "a month without visiting"}
#     outcomes:
#       - id: "verbal"
#         label: "a verbal warning, from the Chair or the Grievance Coordinator"
#       - id: "written"
#         label: "a written warning, from the Chair
#           or the Grievance Coordinator"
#       - id: "fine"
#         label: "a $20 fine"
#       - id: "events-two-weeks"
#         label: "suspension of event attendance for 2 weeks"
#       - id: "events-a-month"
#         label: "suspension of event attendance for another month"
#       - id: "visits-two-weeks"
#         label: "suspension of visiting privileges for 2 weeks"
#       - id: "visits-a-month"
#         label: "suspension of visiting privileges for another month"
#     cases:
#       - id: "first"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["none"]}]
#         outcome: "verbal"
#       - id: "second"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["warned"]}]
#         outcome: "written"
#       - id: "minor"
#         condition:
#           match: "all"
#           tests: [{fact: "severity", among: ["minor"]}]
#         outcome: "fine"
#       - id: "third"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["warned-in-writing", "fined"]}]
#         outcome: "events-two-weeks"
#       - id: "fourth"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["events-two-weeks"]}]
#         outcome: "events-a-month"
#       - id: "fifth"
#         condition:
#           match: "all"
#           tests: [{fact: "last-step", among: ["events-a-month"]}]
#         outcome: "visits-two-weeks"
#     otherwise: "visits-a-month"
#     standard: "membership.fairgarden.org/policies/discipline"
package handbook["11th.garden"].policies["the-next-step"]

import rego.v1

# METADATA
# title: "The next step"
# description: >-
#   For a member who breaks a rule, the next step is the first of these
#   that applies:
#
#   (a) a verbal warning, from the Chair or the Grievance Coordinator,
#   if the last step already taken is none yet;
#
#   (b) a written warning, from the Chair or the Grievance Coordinator,
#   if the last step already taken is a verbal warning;
#
#   (c) a $20 fine, if how serious it is is a minor issue;
#
#   (d) suspension of event attendance for 2 weeks,
#   if the last step already taken is a written warning or a fine;
#
#   (e) suspension of event attendance for another month,
#   if the last step already taken is two weeks without events;
#
#   (f) suspension of visiting privileges for 2 weeks,
#   if the last step already taken is a month without events;
#
#   (g) suspension of visiting privileges for another month, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "conduct"
#   facts:
#     - "severity"
#     - "last-step"
#   standard: "membership.fairgarden.org/policies/discipline"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# severity: how serious it is; one of minor, serious
# last-step: the last step already taken; one of none, warned,
# warned-in-writing, fined, events-two-weeks, events-a-month,
# visits-two-weeks, visits-a-month
told_fact("severity") := input.facts.severity if {
	is_string(input.facts.severity)
	input.facts.severity in {"minor", "serious"}
}

told_fact("last-step") := input.facts["last-step"] if {
	is_string(input.facts["last-step"])
	input.facts["last-step"] in {
		"none",
		"warned",
		"warned-in-writing",
		"fined",
		"events-two-weeks",
		"events-a-month",
		"visits-two-weeks",
		"visits-a-month",
	}
}

fact_pairs contains [id, value] if {
	some id in ["severity", "last-step"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["severity", "last-step"]; not id in told]

# (a) a verbal warning, from the Chair or the Grievance Coordinator,
#     if the last step already taken is none yet
fits contains "first" if facts["last-step"] == "none"

# (b) a written warning, from the Chair or the Grievance Coordinator,
#     if the last step already taken is a verbal warning
fits contains "second" if facts["last-step"] == "warned"

# (c) a $20 fine, if how serious it is is a minor issue
fits contains "minor" if facts.severity == "minor"

# (d) suspension of event attendance for 2 weeks,
#     if the last step already taken is a written warning or a fine
fits contains "third" if facts["last-step"] in {"warned-in-writing", "fined"}

# (e) suspension of event attendance for another month,
#     if the last step already taken is two weeks without events
fits contains "fourth" if facts["last-step"] == "events-two-weeks"

# (f) suspension of visiting privileges for 2 weeks,
#     if the last step already taken is a month without events
fits contains "fifth" if facts["last-step"] == "events-a-month"

default first_fit := "visits-a-month"

# The first case that fits is the answer, and otherwise the last.
first_fit := "verbal" if {
	"first" in fits
} else := "written" if {
	"second" in fits
} else := "fine" if {
	"minor" in fits
} else := "events-two-weeks" if {
	"third" in fits
} else := "events-a-month" if {
	"fourth" in fits
} else := "visits-two-weeks" if {
	"fifth" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"verbal": "a verbal warning, from the Chair or the Grievance Coordinator",
	"written": "a written warning, from the Chair or the Grievance Coordinator",
	"fine": "a $20 fine",
	"events-two-weeks": "suspension of event attendance for 2 weeks",
	"events-a-month": "suspension of event attendance for another month",
	"visits-two-weeks": "suspension of visiting privileges for 2 weeks",
	"visits-a-month": "suspension of visiting privileges for another month",
}
