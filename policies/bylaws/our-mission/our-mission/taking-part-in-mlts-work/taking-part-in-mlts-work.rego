# METADATA
# title: "Taking part in MLT’s work"
# description: >-
#   The garden is one of the land trust’s, and helps it keep
#   and grow green space for everyone.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#taking-part-in-mlts-work"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "taking-part-in-mlts-work"
#     title: "Taking part in MLT’s work"
#     comments: "file://./comments.md#taking-part-in-mlts-work"
#     kind: "statement"
#     topic: "other"
#     standard: "procedure.fairgarden.org/policies/parent-work"
package handbook["11th.garden"].policies["taking-part-in-mlts-work"]

import rego.v1

# METADATA
# title: "Taking part in MLT’s work"
# description: >-
#   The garden takes an active part in what the Manhattan Land Trust does to
#   maintain, promote and acquire open green spaces for public use.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   standard: "procedure.fairgarden.org/policies/parent-work"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The garden takes an active part in what the Manhattan Land Trust does to
#   maintain, promote and acquire open green spaces for public use.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
