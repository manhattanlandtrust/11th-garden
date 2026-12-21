# METADATA
# title: "Everyone’s garden"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#everyones-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "every-members-garden"
#     title: "Everyone’s garden"
#     comments: "file://./comments.md#everyones-garden"
#     kind: "statement"
#     topic: "spaces"
#     standard: "operations.fairgarden.org/policies/looking-after"
package handbook["11th.garden"].policies["every-members-garden"]

import rego.v1

# METADATA
# title: "Everyone’s garden"
# description: >-
#   Members are responsible for the upkeep and maintenance of the entire garden,
#   and for seeing that every garden rule is kept.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "spaces"
#   standard: "operations.fairgarden.org/policies/looking-after"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Members are responsible for the upkeep and maintenance of the entire garden,
#   and for seeing that every garden rule is kept.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
