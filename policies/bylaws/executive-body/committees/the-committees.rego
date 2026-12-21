# METADATA
# title: "The committees"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-committees"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-committees"
#     title: "The committees"
#     comments: "file://./comments.md#the-committees"
#     kind: "statement"
#     topic: "officers"
#     terms:
#       - id: "committees"
#         label: "The committees"
#         type: "list"
#         value:
#           - id: "membership"
#             label: "Membership"
#           - id: "special-projects"
#             label: "Special Projects"
#           - id: "operations-and-maintenance"
#             label: "Operations and Maintenance"
#           - id: "events"
#             label: "Events"
#     standard: "procedure.fairgarden.org/policies/committees"
package handbook["11th.garden"].policies["the-committees"]

import rego.v1

# METADATA
# title: "The committees"
# description: >-
#   The garden’s committees are Membership, Special Projects,
#   Operations and Maintenance, and Events. Each has a head,
#   who sits on the Executive Body.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "officers"
#   terms:
#     - "committees"
#   standard: "procedure.fairgarden.org/policies/committees"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The garden’s committees are Membership, Special Projects,
#   Operations and Maintenance, and Events. Each has a head,
#   who sits on the Executive Body.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The committees
	"committees": ["membership", "special-projects", "operations-and-maintenance", "events"],
}
