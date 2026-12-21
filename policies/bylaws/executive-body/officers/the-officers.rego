# METADATA
# title: "The officers"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-officers"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-officers"
#     title: "The officers"
#     comments: "file://./comments.md#the-officers"
#     kind: "statement"
#     topic: "officers"
#     terms:
#       - id: "offices"
#         label: "The officers"
#         type: "list"
#         value:
#           - {id: "chair", label: "the Chair"}
#           - {id: "vice-chair", label: "the Vice-Chair"}
#           - {id: "secretary", label: "the Secretary"}
#           - {id: "treasurer", label: "the Treasurer"}
#       - id: "term"
#         label: "How long an officer serves"
#         type: "number"
#         value: 1
#         unit: "years"
#     standard: "membership.fairgarden.org/policies/officers"
package handbook["11th.garden"].policies["the-officers"]

import rego.v1

# METADATA
# title: "The officers"
# description: >-
#   The officers are the Chair, the Vice-Chair, the Secretary,
#   and the Treasurer. The voting members elect them, for a term of 1 year.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "officers"
#   terms:
#     - "offices"
#     - "term"
#   standard: "membership.fairgarden.org/policies/officers"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The officers are the Chair, the Vice-Chair, the Secretary,
#   and the Treasurer. The voting members elect them, for a term of 1 year.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The officers
	"offices": ["chair", "vice-chair", "secretary", "treasurer"],
	# How long an officer serves
	"term": 1,
}
