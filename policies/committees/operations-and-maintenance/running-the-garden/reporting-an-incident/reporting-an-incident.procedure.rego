# METADATA
# title: "Reporting an incident"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "reporting-an-incident"
#     title: "Reporting an incident"
#     purpose: "file://./comments.md#purpose"
#     trigger: "Something happens that someone thinks breaks the rules"
#     outcome: "The Chair or the Grievance Coordinator has the report"
#     steps:
#       - id: "report"
#         actor: "Whoever saw it"
#         action: "fills in an incident report, also at
#           https://11th.garden/incident, and deposits it in the
#           garden’s mailbox"
#         policies: [{policy: "a-complete-incident-report"}]
#       - id: "proof"
#         actor: "Whoever saw it"
#         action: "provides any recording, photo,
#           or other proof to the Chair or the Grievance Coordinator"
#         policies: []
#       - id: "next"
#         actor: "The Chair or the Grievance Coordinator"
#         action: "takes the next step of the Grievance Procedure"
#         policies: [{policy: "the-next-step"}]
package handbook["11th.garden"].procedures["reporting-an-incident"]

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
#   Anything that goes wrong in the garden is written down,
#   with what would put it right.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "reporting-an-incident-report":
#       says: "Reporting an incident: fills in an incident report,
#         also at https://11th.garden/incident, and deposits it in the
#         garden’s mailbox"
#       outcome: "whoever-saw-it"
#       label: "whoever saw it"
#     "reporting-an-incident-proof":
#       says: "Reporting an incident: provides any recording, photo,
#         or other proof to the Chair or the Grievance Coordinator"
#       outcome: "whoever-saw-it"
#       label: "whoever saw it"
#     "reporting-an-incident-next":
#       says: "Reporting an incident: takes the next step of the
#         Grievance Procedure"
#       outcome: "the-chair-or-the-grievance-coordinator"
#       label: "the Chair or the Grievance Coordinator"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
