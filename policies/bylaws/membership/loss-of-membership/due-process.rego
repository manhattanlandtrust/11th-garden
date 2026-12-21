# METADATA
# title: "Due process"
# description: >-
#   Nobody is disciplined without knowing what for, and a way to appeal.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#due-process"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "due-process"
#     title: "Due process"
#     comments: "file://./comments.md#due-process"
#     kind: "statement"
#     topic: "grievances"
#     standard: "membership.fairgarden.org/policies/due-process"
#     setBy: ["the-next-step"]
package handbook["11th.garden"].policies["due-process"]

import rego.v1

# METADATA
# title: "Due process"
# description: >-
#   The Executive Body sets the procedures for due process before any
#   disciplinary action, and before removing anyone from the Executive Body;
#   they are in the Grievance Procedure.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "grievances"
#   standard: "membership.fairgarden.org/policies/due-process"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Executive Body sets the procedures for due process before any
#   disciplinary action, and before removing anyone from the Executive Body;
#   they are in the Grievance Procedure.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
