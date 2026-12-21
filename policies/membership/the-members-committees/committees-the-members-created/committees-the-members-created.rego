# METADATA
# title: "Committees the members created"
# description: >-
#   Everyone knows which committees there are, and
#   which of their heads sit on the Executive Body.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#committees-the-members-created"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "committees-the-members-created"
#     title: "Committees the members created"
#     comments: "file://./comments.md#committees-the-members-created"
#     kind: "statement"
#     topic: "meetings"
#     standard: "procedure.fairgarden.org/policies/additional-committees"
package handbook["11th.garden"].policies["committees-the-members-created"]

import rego.v1

# METADATA
# title: "Committees the members created"
# description: >-
#   Besides the four committees the by-laws name,
#   the members have created the Fundraising & Grants Committee
#   and the Beautification Committee, each by a majority vote.
#   Their heads are not members of the Executive Body.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   standard: "procedure.fairgarden.org/policies/additional-committees"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Besides the four committees the by-laws name,
#   the members have created the Fundraising & Grants Committee
#   and the Beautification Committee, each by a majority vote.
#   Their heads are not members of the Executive Body.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
