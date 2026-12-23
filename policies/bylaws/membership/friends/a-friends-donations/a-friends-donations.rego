# METADATA
# title: "A Friend’s donations"
# description: "Friends help the garden in the way they can."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-friends-donations"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-friends-donations"
#     title: "A Friend’s donations"
#     comments: "file://./comments.md#a-friends-donations"
#     kind: "statement"
#     topic: "membership"
package handbook["11th.garden"].policies["a-friends-donations"]

import rego.v1

# METADATA
# title: "A Friend’s donations"
# description: >-
#   Friends of the garden make donations; in-kind donations,
#   of materials or services, are preferred.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Friends of the garden make donations; in-kind donations,
#   of materials or services, are preferred.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
