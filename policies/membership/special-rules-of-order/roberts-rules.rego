# METADATA
# title: "Robert’s Rules of Order"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#roberts-rules-of-order"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "roberts-rules"
#     title: "Robert’s Rules of Order"
#     comments: "file://./comments.md#roberts-rules-of-order"
#     kind: "statement"
#     topic: "meetings"
#     standard: "procedure.fairgarden.org/policies/parliamentary-authority"
package handbook["11th.garden"].policies["roberts-rules"]

import rego.v1

# METADATA
# title: "Robert’s Rules of Order"
# description: >-
#   The rules in the current edition of Robert’s Rules of Order Newly Revised
#   govern the garden wherever they apply and are not inconsistent with its
#   by-laws or its special rules of order.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   standard: "procedure.fairgarden.org/policies/parliamentary-authority"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The rules in the current edition of Robert’s Rules of Order Newly Revised
#   govern the garden wherever they apply and are not inconsistent with its
#   by-laws or its special rules of order.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
