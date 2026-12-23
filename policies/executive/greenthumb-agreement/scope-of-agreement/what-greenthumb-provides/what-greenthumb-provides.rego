# METADATA
# title: "What GreenThumb provides"
# description: "The garden knows what it can ask GreenThumb for."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-greenthumb-provides"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-greenthumb-provides"
#     title: "What GreenThumb provides"
#     comments: "file://./comments.md#what-greenthumb-provides"
#     kind: "statement"
#     topic: "other"
package handbook["11th.garden"].policies["what-greenthumb-provides"]

import rego.v1

# METADATA
# title: "What GreenThumb provides"
# description: >-
#   Parks provides the garden with basic gardening materials and supplies, soil,
#   lumber and gardening tools among them, and with programming
#   and technical assistance: networking events, resource fairs,
#   and educational workshops. It does so each year of the agreement’s term,
#   as the garden keeps its side, and as materials and staff are available.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "what-greenthumb-provides"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Parks provides the garden with basic gardening materials and supplies, soil,
#   lumber and gardening tools among them, and with programming
#   and technical assistance: networking events, resource fairs,
#   and educational workshops. It does so each year of the agreement’s term,
#   as the garden keeps its side, and as materials and staff are available.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
