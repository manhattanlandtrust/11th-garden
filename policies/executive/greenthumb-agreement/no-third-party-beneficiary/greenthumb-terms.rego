# METADATA
# title: "Who the GreenThumb agreement is for"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-the-greenthumb-agreement-is-for"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "greenthumb-terms"
#     title: "Who the GreenThumb agreement is for"
#     comments: "file://./comments.md#who-the-greenthumb-agreement-is-for"
#     kind: "statement"
#     topic: "other"
package handbook["11th.garden"].policies["greenthumb-terms"]

import rego.v1

# METADATA
# title: "Who the GreenThumb agreement is for"
# description: >-
#   The agreement is for the benefit of Parks and the garden alone,
#   and gives nobody else anything.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "greenthumb-terms"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The agreement is for the benefit of Parks and the garden alone,
#   and gives nobody else anything.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
