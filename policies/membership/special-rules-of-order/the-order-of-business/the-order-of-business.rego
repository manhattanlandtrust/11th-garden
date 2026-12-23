# METADATA
# title: "The order of business"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-order-of-business"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-order-of-business"
#     title: "The order of business"
#     comments: "file://./comments.md#the-order-of-business"
#     kind: "statement"
#     topic: "meetings"
#     terms:
#       - id: "order"
#         label: "The order of business"
#         type: "list"
#         value:
#           - id: "introductions"
#             label: "introduction of new potential members"
#           - id: "minutes"
#             label: "reading and approval of minutes"
#           - id: "agenda"
#             label: "approval of the current agenda"
#           - id: "reports"
#             label: "reports of officers and standing committees"
#           - id: "special-orders"
#             label: "special orders"
#           - id: "unfinished-business"
#             label: "unfinished business and general orders"
#           - id: "probationary-members"
#             label: "approval of probationary members"
#           - id: "new-business"
#             label: "new business"
#     standard: "meetings.fairgarden.org/policies/order-of-business"
package handbook["11th.garden"].policies["the-order-of-business"]

import rego.v1

# METADATA
# title: "The order of business"
# description: >-
#   A meeting goes in this order: introduction of new potential members,
#   reading and approval of minutes, approval of the current agenda,
#   reports of officers and standing committees, special orders,
#   unfinished business and general orders, approval of probationary members,
#   and new business.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   terms:
#     - "order"
#   standard: "meetings.fairgarden.org/policies/order-of-business"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   A meeting goes in this order: introduction of new potential members,
#   reading and approval of minutes, approval of the current agenda,
#   reports of officers and standing committees, special orders,
#   unfinished business and general orders, approval of probationary members,
#   and new business.
statement := said.description if said := rego.metadata.rule()

# What it settles.
# METADATA
# custom:
#   terms:
#     order:
#       - "introductions"
#       - "minutes"
#       - "agenda"
#       - "reports"
#       - "special-orders"
#       - "unfinished-business"
#       - "probationary-members"
#       - "new-business"
terms := said.custom.terms if said := rego.metadata.rule()
