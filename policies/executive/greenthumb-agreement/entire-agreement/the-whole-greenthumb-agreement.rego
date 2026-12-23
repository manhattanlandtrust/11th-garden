# METADATA
# title: "The whole of the GreenThumb agreement"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-whole-of-the-greenthumb-agreement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-whole-greenthumb-agreement"
#     title: "The whole of the GreenThumb agreement"
#     comments: "file://./comments.md#the-whole-of-the-greenthumb-agreement"
#     kind: "statement"
#     topic: "other"
package handbook["11th.garden"].policies["the-whole-greenthumb-agreement"]

import rego.v1

# METADATA
# title: "The whole of the GreenThumb agreement"
# description: >-
#   The agreement is the whole of what Parks and the garden agreed on its
#   subject, and takes the place of everything they agreed on it before,
#   written or spoken.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "the-whole-greenthumb-agreement"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The agreement is the whole of what Parks and the garden agreed on its
#   subject, and takes the place of everything they agreed on it before,
#   written or spoken.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
