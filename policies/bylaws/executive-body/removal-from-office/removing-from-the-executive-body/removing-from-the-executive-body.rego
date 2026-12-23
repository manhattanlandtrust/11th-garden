# METADATA
# title: "Removing someone from the Executive Body"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#removing-someone-from-the-executive-body"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "removing-from-the-executive-body"
#     title: "Removing someone from the Executive Body"
#     comments: "file://./comments.md#removing-someone-from-the-executive-body"
#     kind: "statement"
#     topic: "officers"
#     standard: "membership.fairgarden.org/policies/removal-procedures"
#     setBy: ["the-next-step"]
package handbook["11th.garden"].policies["removing-from-the-executive-body"]

import rego.v1

# METADATA
# title: "Removing someone from the Executive Body"
# description: >-
#   The Executive Body sets the procedures for removing anyone from it.
#   An officer who cannot come to a meeting tells the Chair.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "officers"
#   standard: "membership.fairgarden.org/policies/removal-procedures"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Executive Body sets the procedures for removing anyone from it.
#   An officer who cannot come to a meeting tells the Chair.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
