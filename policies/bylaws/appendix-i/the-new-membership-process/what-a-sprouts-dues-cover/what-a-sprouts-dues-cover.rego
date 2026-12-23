# METADATA
# title: "What a Sprout’s dues cover"
# description: >-
#   Someone joining late in the season pays only for the part of the year
#   that is left.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-a-sprouts-dues-cover"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-a-sprouts-dues-cover"
#     title: "What a Sprout’s dues cover"
#     comments: "file://./comments.md#what-a-sprouts-dues-cover"
#     kind: "choice"
#     topic: "money"
#     lead: "A Sprout pays"
#     facts:
#       - id: "joined-in-season"
#         type: "yes-no"
#         label: "they signed up between March and September"
#         negative: "they signed up after September"
#     outcomes:
#       - id: "full"
#         label: "full dues, covering the membership year from March to March"
#       - id: "half"
#         label: "half price, covering them through the next March"
#     cases:
#       - id: "in-season"
#         condition:
#           match: "all"
#           tests: [{fact: "joined-in-season", is: true}]
#         outcome: "full"
#     otherwise: "half"
#     standard: "membership.fairgarden.org/policies/dues-proration"
package handbook["11th.garden"].policies["what-a-sprouts-dues-cover"]

import rego.v1

# METADATA
# title: "What a Sprout’s dues cover"
# description: >-
#   A Sprout pays the first of these that applies:
#
#   (a) full dues, covering the membership year from March to March,
#   if they signed up between March and September;
#
#   (b) half price, covering them through the next March, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "joined-in-season"
#   standard: "membership.fairgarden.org/policies/dues-proration"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# joined-in-season: whether they signed up between March and September;
# true or false
told_fact("joined-in-season") := input.facts["joined-in-season"] if is_boolean(input.facts["joined-in-season"])

fact_pairs contains ["joined-in-season", value] if value := told_fact("joined-in-season")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["joined-in-season"] if not "joined-in-season" in told

# (a) full dues, covering the membership year from March to March,
#     if they signed up between March and September
fits contains "in-season" if facts["joined-in-season"] == true

default first_fit := "half"

# The first case that fits is the answer, and otherwise the last.
first_fit := "full" if {
	"in-season" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"full": "full dues, covering the membership year from March to March",
	"half": "half price, covering them through the next March",
}
