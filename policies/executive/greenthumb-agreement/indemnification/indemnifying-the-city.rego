# METADATA
# title: "Indemnifying the City"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#indemnifying-the-city"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "indemnifying-the-city"
#     title: "Indemnifying the City"
#     comments: "file://./comments.md#indemnifying-the-city"
#     kind: "statement"
#     topic: "money"
package handbook["11th.garden"].policies["indemnifying-the-city"]

import rego.v1

# METADATA
# title: "Indemnifying the City"
# description: >-
#   The garden indemnifies, defends and holds the City and its officials
#   and employees harmless against any claim arising out of the garden’s
#   operations under the agreement, or its failing to keep the law
#   or the agreement, whether or not the garden was negligent,
#   as far as the law allows.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "indemnifying-the-city"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The garden indemnifies, defends and holds the City and its officials
#   and employees harmless against any claim arising out of the garden’s
#   operations under the agreement, or its failing to keep the law
#   or the agreement, whether or not the garden was negligent,
#   as far as the law allows.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
