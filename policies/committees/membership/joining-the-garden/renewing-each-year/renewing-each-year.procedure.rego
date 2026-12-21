# METADATA
# title: "Maintaining a Tree"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "renewing-each-year"
#     title: "Maintaining a Tree"
#     purpose: "file://./comments.md#purpose"
#     trigger: "March, when memberships are renewed"
#     outcome: "Their membership is renewed for another year"
#     steps:
#       - id: "dues"
#         actor: "The member"
#         action: "pays their dues in March"
#         policies: [{policy: "collecting-dues"}]
#       - id: "standing"
#         actor: "The Membership Committee"
#         action: "checks they kept to the by-laws and their responsibilities,
#           which renews their membership by itself"
#         policies:
#           - {policy: "renewing-a-membership"}
#           - {policy: "staying-a-full-member"}
#     carriesOut: {policy: "the-gardens-year", term: "renewals"}
package handbook["11th.garden"].procedures["renewing-each-year"]

import rego.v1

# The procedure, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.procedure
}

id := record.id
title := record.title

# METADATA
# description: >-
#   A full member stays one by keeping a good membership status,
#   renewing their membership year after year.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
carries_out := record.carriesOut

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "renewing-each-year-dues":
#       says: "Maintaining a Tree: pays their dues in March"
#       outcome: "the-member"
#       label: "the member"
#     "renewing-each-year-standing":
#       says: "Maintaining a Tree: checks they kept to the by-laws
#         and their responsibilities, which renews their membership by itself"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
