# METADATA
# title: "Disputes under the GreenThumb agreement"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#disputes-under-the-greenthumb-agreement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "greenthumb-disputes"
#     title: "Disputes under the GreenThumb agreement"
#     comments: "file://./comments.md#disputes-under-the-greenthumb-agreement"
#     kind: "statement"
#     topic: "other"
package handbook["11th.garden"].policies["greenthumb-disputes"]

import rego.v1

# METADATA
# title: "Disputes under the GreenThumb agreement"
# description: >-
#   Neither party may have a jury trial in a dispute about the agreement.
#   New York State law governs it, and claims by
#   or against the City are heard in the federal
#   or state courts in New York City.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "greenthumb-disputes"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Neither party may have a jury trial in a dispute about the agreement.
#   New York State law governs it, and claims by
#   or against the City are heard in the federal
#   or state courts in New York City.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
