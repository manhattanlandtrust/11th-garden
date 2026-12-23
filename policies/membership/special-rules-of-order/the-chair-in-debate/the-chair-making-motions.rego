# METADATA
# title: "The Chair making motions"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-chair-making-motions"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-chair-making-motions"
#     title: "The Chair making motions"
#     comments: "file://./comments.md#the-chair-making-motions"
#     kind: "statement"
#     topic: "meetings"
#     standard: "meetings.fairgarden.org/policies/chair-motions"
package handbook["11th.garden"].policies["the-chair-making-motions"]

import rego.v1

# METADATA
# title: "The Chair making motions"
# description: >-
#   The Chair may make and second motions, whatever is asked of the chair
#   in debate.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   standard: "meetings.fairgarden.org/policies/chair-motions"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Chair may make and second motions, whatever is asked of the chair
#   in debate.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
