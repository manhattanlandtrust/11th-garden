# METADATA
# title: "Approving an expense"
# description: >-
#   The members decide together what the garden’s money is spent on.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#approving-an-expense"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "approving-an-expense"
#     title: "Approving an expense"
#     comments: "file://./comments.md#approving-an-expense"
#     kind: "choice"
#     topic: "money"
#     lead: "A garden expense is approved by"
#     facts: []
#     outcomes:
#       - id: "members"
#         label: "the members, by a vote at a meeting"
#         authority: "membership"
#     cases: []
#     otherwise: "members"
#     standard: "finances.fairgarden.org/policies/spending-approval"
package handbook["11th.garden"].policies["approving-an-expense"]

import rego.v1

# METADATA
# title: "Approving an expense"
# description: >-
#   A garden expense is approved by the members, by a vote at a meeting.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts: []
#   standard: "finances.fairgarden.org/policies/spending-approval"
decision := {"outcome": outcome, "label": label, "missing": missing, "authority": authority}

# It reads no facts, so none can be missing.
missing := []

# The first case that fits is the answer, and otherwise the last.
first_fit := "members"

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"members": "the members, by a vote at a meeting"}

default authority := null

authority := authorities[outcome]

# The role that has the authority, for each that is one:
# the name it is assigned by. Or the policy that says.
authorities := {"members": "membership"}
