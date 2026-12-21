# METADATA
# title: "Reviewing the plots"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reviewing-the-plots"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "reviewing-the-plots"
#     title: "Reviewing the plots"
#     comments: "file://./comments.md#reviewing-the-plots"
#     kind: "statement"
#     topic: "spaces"
#     terms:
#       - id: "review"
#         label: "Reviewing the plots"
#         type: "schedule"
#         value: {every: 1, unit: "year"}
#     standard: "operations.fairgarden.org/policies/resource-review"
package handbook["11th.garden"].policies["reviewing-the-plots"]

import rego.v1

# METADATA
# title: "Reviewing the plots"
# description: >-
#   The plots are reviewed every year, and their assignments are final by April
#   15. Community plots are open to any member who wishes to work in the garden.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   terms:
#     - "review"
#   standard: "operations.fairgarden.org/policies/resource-review"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The plots are reviewed every year, and their assignments are final by April
#   15. Community plots are open to any member who wishes to work in the garden.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# Reviewing the plots
	"review": {"every": 1, "unit": "year"},
}
