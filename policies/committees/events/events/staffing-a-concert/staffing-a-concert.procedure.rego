# METADATA
# title: "Staffing a concert"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "staffing-a-concert"
#     title: "Staffing a concert"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A music event is approved"
#     outcome: "Every job has someone"
#     steps:
#       - id: "roles"
#         actor: "The Events Committee"
#         action: "finds a volunteer for each job:
#           seating, sound, sweeping, supplies, the permit, and the musicians"
#         policies: []
package handbook["11th.garden"].procedures["staffing-a-concert"]

import rego.v1

# The procedure, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.procedure
}

id := record.id
title := record.title

# METADATA
# description: "A music event runs on its volunteers, each with a job."
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "staffing-a-concert-roles":
#       says: "Staffing a concert: finds a volunteer for each job:
#         seating, sound, sweeping, supplies, the permit, and the musicians"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
