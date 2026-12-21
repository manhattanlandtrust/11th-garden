# METADATA
# title: "Due process in an emergency"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#due-process-in-an-emergency"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "due-process-in-an-emergency"
#     title: "Due process in an emergency"
#     comments: "file://./comments.md#due-process-in-an-emergency"
#     kind: "statement"
#     topic: "grievances"
#     standard: "membership.fairgarden.org/policies/emergency-action"
#     setBy: ["the-next-step"]
package handbook["11th.garden"].policies["due-process-in-an-emergency"]

import rego.v1

# METADATA
# title: "Due process in an emergency"
# description: >-
#   In an emergency too, the Executive Body’s procedures for due process apply
#   before any disciplinary action: the Grievance Procedure’s suspensions,
#   and the appeal against them.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "grievances"
#   standard: "membership.fairgarden.org/policies/emergency-action"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   In an emergency too, the Executive Body’s procedures for due process apply
#   before any disciplinary action: the Grievance Procedure’s suspensions,
#   and the appeal against them.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
