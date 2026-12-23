# METADATA
# title: "The dues"
# description: >-
#   Dues keep the garden’s lights on and its pests away; see the budget.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-dues"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-dues"
#     title: "The dues"
#     comments: "file://./comments.md#the-dues"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "dues"
#         label: "What a member pays a year"
#         type: "money"
#         value: 75
#       - id: "half-dues"
#         label: "What a member who joins in the off-season pays"
#         type: "money"
#         value: 37.5
#     standard: "membership.fairgarden.org/policies/dues"
package handbook["11th.garden"].policies["the-dues"]

import rego.v1

# METADATA
# title: "The dues"
# description: >-
#   Dues are $75 a year, and half that, $37.50, during the garden’s off-season,
#   from October to March.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "dues"
#     - "half-dues"
#   standard: "membership.fairgarden.org/policies/dues"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Dues are $75 a year, and half that, $37.50, during the garden’s off-season,
#   from October to March.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# What a member pays a year
	"dues": 75,
	# What a member who joins in the off-season pays
	"half-dues": 37.5,
}
