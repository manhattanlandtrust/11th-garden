# METADATA
# title: "If a part of the GreenThumb agreement does not hold"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#if-a-part-of-the-greenthumb-agreement-does-not-hold"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "if-a-part-does-not-hold"
#     title: "If a part of the GreenThumb agreement does not hold"
#     comments: "file://./comments.md#if-a-part-of-the-greenthumb-agreement-does-not-hold"
#     kind: "statement"
#     topic: "other"
package handbook["11th.garden"].policies["if-a-part-does-not-hold"]

import rego.v1

# METADATA
# title: "If a part of the GreenThumb agreement does not hold"
# description: >-
#   If a provision of the agreement is held unenforceable,
#   every other provision stays in force.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "if-a-part-does-not-hold"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   If a provision of the agreement is held unenforceable,
#   every other provision stays in force.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
