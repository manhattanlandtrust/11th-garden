# METADATA
# title: "Watering a Sprout into a Sapling"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "becoming-a-sapling"
#     title: "Watering a Sprout into a Sapling"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A Certified Sprout has logged 8 hours"
#     outcome: "They are a Sapling, with a key and the new member checklist"
#     steps:
#       - id: "hours"
#         actor: "The Certified Sprout"
#         action: "logs 8 volunteer hours over the next 3 months of membership"
#         policies: []
#       - id: "agenda"
#         actor: "The Membership Committee"
#         action: "puts their name on the agenda of the next general meeting"
#         policies: [{policy: "adding-to-the-agenda"}]
#       - id: "vote"
#         actor: "The members"
#         action: "vote on them, by a simple majority"
#         policies:
#           - policy: "finishing-probation"
#             otherwise: "Tell them what is still to do."
#       - id: "key"
#         actor: "The Membership Committee"
#         action: "gives them a key once their sponsorship period is over"
#         policies: [{policy: "who-holds-a-key"}]
#       - id: "checklist"
#         actor: "The Sapling"
#         action: "goes through the New Member Checklist,
#           which is only meant for Saplings voted into the garden"
#         details: "Adds the monthly meeting to their calendar (2nd Monday,
#           6:00 to 7:30 pm, March to October), and always notifies the Chair
#           or Secretary to be excused; requests access to the 11th Street
#           Community Garden shared drive; ensures their contact information is
#           listed on Garden Members; ensures they pay their dues ($75,
#           half off from October to March); joins the garden chat;
#           downloads the Google Drive, Google Docs
#           and Google Sheets mobile apps; reads the Member Responsibilities;
#           bookmarks the Member Resources; reads the Garden Rules,
#           the Icons Sign, the Closing Times, the Member Rules
#           and Closing the Garden; and completes their committee’s checklist:
#           the Membership, Special Projects, Events,
#           or Operations and Maintenance Committee’s.
#           Questions go to team@11th.garden."
#         policies: []
#       - id: "next"
#         actor: "The Membership Committee"
#         action: "starts Growing a Sapling into a Tree"
#         policies: []
package handbook["11th.garden"].procedures["becoming-a-sapling"]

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
#   A Certified Sprout has all the knowledge they need to open the garden;
#   logging 8 volunteer hours is the only thing holding them from growing into a
#   Sapling, who is given a key.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "becoming-a-sapling-hours":
#       says: "Watering a Sprout into a Sapling:
#         logs 8 volunteer hours over the next 3 months of membership"
#       outcome: "the-certified-sprout"
#       label: "the Certified Sprout"
#     "becoming-a-sapling-agenda":
#       says: "Watering a Sprout into a Sapling:
#         puts their name on the agenda of the next general meeting"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
#     "becoming-a-sapling-vote":
#       says: "Watering a Sprout into a Sapling:
#         vote on them, by a simple majority"
#       outcome: "membership-2"
#       label: "the members"
#       authority: "membership"
#     "becoming-a-sapling-key":
#       says: "Watering a Sprout into a Sapling:
#         gives them a key once their sponsorship period is over"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
#     "becoming-a-sapling-checklist":
#       says: "Watering a Sprout into a Sapling:
#         goes through the New Member Checklist,
#         which is only meant for Saplings voted into the garden"
#       outcome: "the-sapling"
#       label: "the Sapling"
#     "becoming-a-sapling-next":
#       says: "Watering a Sprout into a Sapling:
#         starts Growing a Sapling into a Tree"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
