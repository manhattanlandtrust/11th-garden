# METADATA
# title: "Proposing a project"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "proposing-a-project"
#     title: "Proposing a project"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A member has an idea beyond the garden’s normal running"
#     outcome: "The project is approved, with a steward,
#       or the member knows what is missing"
#     steps:
#       - id: "write"
#         actor: "The member"
#         action: "writes a proposal on the Project Proposal template,
#           its title and date on each page, answering every section"
#         policies: [{policy: "a-complete-project-proposal"}]
#       - id: "decide"
#         actor: "The Special Projects Committee"
#         action: "decides, or the committee it belongs to"
#         policies:
#           - {policy: "taking-on-a-project", otherwise: "Say what is missing."}
#       - id: "steward"
#         actor: "The steward"
#         action: "leads the work, making only minor adjustments
#           that do not deviate from the original description,
#           on which a committee can vote"
#         policies: []
package handbook["11th.garden"].procedures["proposing-a-project"]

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
#   A project is thought through before anything is dug up,
#   paid for before it starts, and someone sees it through.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "proposing-a-project-write":
#       says: "Proposing a project: writes a proposal on the Project Proposal
#         template, its title and date on each page, answering every section"
#       outcome: "the-member"
#       label: "the member"
#     "proposing-a-project-decide":
#       says: "Proposing a project: decides, or the committee it belongs to"
#       outcome: "special-projects"
#       label: "the Special Projects Committee"
#       authority: "committee:special-projects"
#     "proposing-a-project-steward":
#       says: "Proposing a project: leads the work,
#         making only minor adjustments that do not deviate from the original
#         description, on which a committee can vote"
#       outcome: "the-steward"
#       label: "the steward"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
