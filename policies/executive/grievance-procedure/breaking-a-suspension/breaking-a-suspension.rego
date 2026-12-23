# METADATA
# title: "Breaking a suspension"
# description: >-
#   A suspension is kept by everyone, not only the member suspended.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#breaking-a-suspension"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "breaking-a-suspension"
#     title: "Breaking a suspension"
#     comments: "file://./comments.md#breaking-a-suspension"
#     kind: "choice"
#     topic: "conduct"
#     lead: "A member found"
#     facts:
#       - id: "suspended"
#         type: "yes-no"
#         label: "they are the one suspended"
#         negative: "they let a suspended member break their suspension,
#           without reporting it"
#     outcomes:
#       - id: "extended"
#         label: "breaking their suspension has it extended by a week"
#       - id: "suspended"
#         label: "letting a suspended member break theirs, without reporting it,
#           is suspended for a week"
#     cases:
#       - id: "own"
#         condition: {match: "all", tests: [{fact: "suspended", is: true}]}
#         outcome: "extended"
#     otherwise: "suspended"
#     standard: "membership.fairgarden.org/policies/suspension-breach"
package handbook["11th.garden"].policies["breaking-a-suspension"]

import rego.v1

# METADATA
# title: "Breaking a suspension"
# description: >-
#   A member found the first of these that applies:
#
#   (a) breaking their suspension has it extended by a week,
#   if they are the one suspended;
#
#   (b) letting a suspended member break theirs, without reporting it,
#   is suspended for a week, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "conduct"
#   facts:
#     - "suspended"
#   standard: "membership.fairgarden.org/policies/suspension-breach"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# suspended: whether they are the one suspended; true or false
told_fact("suspended") := input.facts.suspended if is_boolean(input.facts.suspended)

fact_pairs contains ["suspended", value] if value := told_fact("suspended")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["suspended"] if not "suspended" in told

# (a) breaking their suspension has it extended by a week,
#     if they are the one suspended
fits contains "own" if facts.suspended == true

default first_fit := "suspended"

# The first case that fits is the answer, and otherwise the last.
first_fit := "extended" if {
	"own" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"extended": "breaking their suspension has it extended by a week",
	"suspended": "letting a suspended member break theirs, without reporting it, is suspended for a week",
}
