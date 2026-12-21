# METADATA
# title: "The open hours"
# description: >-
#   Neighbors know when they will find the gate open,
#   and members know when to open it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-open-hours"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-open-hours"
#     title: "The open hours"
#     comments: "file://./comments.md#the-open-hours"
#     kind: "statement"
#     topic: "spaces"
#     standard: "operations.fairgarden.org/policies/open-hours"
package handbook["11th.garden"].policies["the-open-hours"]

import rego.v1

# METADATA
# title: "The open hours"
# description: >-
#   The garden is open to the public on Tuesday and Thursday from 5:30 to 8 pm,
#   and on Sunday from 12 to 6 pm. It could be open an additional time
#   if a member commits to opening during that time every week.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   standard: "operations.fairgarden.org/policies/open-hours"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The garden is open to the public on Tuesday and Thursday from 5:30 to 8 pm,
#   and on Sunday from 12 to 6 pm. It could be open an additional time
#   if a member commits to opening during that time every week.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
