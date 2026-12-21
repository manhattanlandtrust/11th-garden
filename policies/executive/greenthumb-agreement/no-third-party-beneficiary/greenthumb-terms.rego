# METADATA
# title: "What the GreenThumb agreement settles"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-the-greenthumb-agreement-settles"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "greenthumb-terms"
#     title: "What the GreenThumb agreement settles"
#     comments: "file://./comments.md#what-the-greenthumb-agreement-settles"
#     kind: "statement"
#     topic: "other"
package handbook["11th.garden"].policies["greenthumb-terms"]

import rego.v1

# METADATA
# title: "What the GreenThumb agreement settles"
# description: >-
#   The agreement is for Parks and the garden alone, and nobody else;
#   it is the whole of what they agreed on its subject;
#   it can be signed in copies and sent electronically;
#   and a provision held unenforceable leaves the rest in force.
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
#   The agreement is for Parks and the garden alone, and nobody else;
#   it is the whole of what they agreed on its subject;
#   it can be signed in copies and sent electronically;
#   and a provision held unenforceable leaves the rest in force.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
