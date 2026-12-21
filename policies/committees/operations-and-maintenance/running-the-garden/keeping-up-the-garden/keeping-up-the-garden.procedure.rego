# METADATA
# title: "Keeping up the garden"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "keeping-up-the-garden"
#     title: "Keeping up the garden"
#     purpose: "file://./comments.md#purpose"
#     trigger: "Each day, and each week, of the season"
#     outcome: "The day’s and the week’s checklists are done"
#     steps:
#       - id: "schedule"
#         actor: "The Operations and Maintenance Committee"
#         action: "keeps the watering schedule, and the daily
#           and weekly checklists"
#         policies: []
#       - id: "sign-up"
#         actor: "A member"
#         action: "writes the task on the calendar,
#           and is guaranteed at least an hour of work,
#           even if it finishes in 30 minutes"
#         policies: [{policy: "a-members-share"}]
package handbook["11th.garden"].procedures["keeping-up-the-garden"]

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
#   The garden is watered and kept up every day, and the work is shared fairly.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "keeping-up-the-garden-schedule":
#       says: "Keeping up the garden: keeps the watering schedule,
#         and the daily and weekly checklists"
#       outcome: "operations-and-maintenance"
#       label: "the Operations and Maintenance Committee"
#       authority: "committee:operations-and-maintenance"
#     "keeping-up-the-garden-sign-up":
#       says: "Keeping up the garden: writes the task on the calendar,
#         and is guaranteed at least an hour of work,
#         even if it finishes in 30 minutes"
#       outcome: "a-member"
#       label: "a member"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
