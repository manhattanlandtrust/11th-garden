# METADATA
# title: "A Sprouting Seedling"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "joining-as-a-sprout"
#     title: "A Sprouting Seedling"
#     purpose: "file://./comments.md#purpose"
#     trigger: "Someone who came to a meeting wants to join"
#     outcome: "They are a Sprout, with a sponsor and hours to give,
#       or on the waiting list"
#     steps:
#       - id: "apply"
#         actor: "The applicant"
#         action: "fills in the membership application at least two weeks before
#           the meeting"
#         policies: [{policy: "becoming-a-sprout"}]
#       - id: "room"
#         actor: "The Membership Committee"
#         action: "checks there is room: while the garden has its 36 full
#           members, new friends are added to a waitlist
#           and cannot become Sprouts"
#         policies:
#           - policy: "room-for-a-full-member"
#             otherwise: "Put them on the waiting list."
#       - id: "sign-up"
#         actor: "The applicant"
#         action: "signs up to volunteer at the end of a membership meeting,
#           ideally writing down one of the work days set at the beginning of
#           their first meeting, and plans to volunteer 8 hours within the next
#           3 months; more times to volunteer are on the garden’s calendar"
#         policies: []
#       - id: "chat"
#         actor: "The applicant"
#         action: "looks into joining the garden chat, if possible"
#         policies: []
#       - id: "list"
#         actor: "The Membership Committee"
#         action: "adds their contact information to the membership list,
#           Garden Members, noting the first month and year of their membership;
#           from that moment on they are a Sprout"
#         policies: [{policy: "what-a-sprouts-dues-cover"}]
#       - id: "sponsor"
#         actor: "The Membership Committee"
#         action: "assigns them a Sponsor, a member
#           who mentors them through the probationary period"
#         policies: []
#       - id: "meetings"
#         actor: "The Sprout"
#         action: "keeps coming to the monthly meetings:
#           at least 50% of the membership meetings,
#           which occur from March through October"
#         policies: []
#       - id: "training"
#         actor: "The Membership Committee"
#         action: "reaches out within the next 3 months to invite them to
#           membership training"
#         policies: []
package handbook["11th.garden"].procedures["joining-as-a-sprout"]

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
#   Becoming a Sprout reserves a place as a voting member after a year-long
#   process, so a friend shows the minimum level of commitment,
#   coming to a garden meeting first, before taking a membership spot for up to
#   3 months.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "joining-as-a-sprout-apply":
#       says: "A Sprouting Seedling: fills in the membership application at
#         least two weeks before the meeting"
#       outcome: "the-applicant"
#       label: "the applicant"
#     "joining-as-a-sprout-room":
#       says: "A Sprouting Seedling: checks there is room:
#         while the garden has its 36 full members,
#         new friends are added to a waitlist and cannot become Sprouts"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
#     "joining-as-a-sprout-sign-up":
#       says: "A Sprouting Seedling: signs up to volunteer at the end of a
#         membership meeting, ideally writing down one of the work days set at
#         the beginning of their first meeting, and plans to volunteer 8 hours
#         within the next 3 months; more times to volunteer are on the
#         garden’s calendar"
#       outcome: "the-applicant"
#       label: "the applicant"
#     "joining-as-a-sprout-chat":
#       says: "A Sprouting Seedling: looks into joining the garden chat,
#         if possible"
#       outcome: "the-applicant"
#       label: "the applicant"
#     "joining-as-a-sprout-list":
#       says: "A Sprouting Seedling: adds their contact information to the
#         membership list, Garden Members, noting the first month
#         and year of their membership; from that moment on they are a Sprout"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
#     "joining-as-a-sprout-sponsor":
#       says: "A Sprouting Seedling: assigns them a Sponsor,
#         a member who mentors them through the probationary period"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
#     "joining-as-a-sprout-meetings":
#       says: "A Sprouting Seedling: keeps coming to the monthly meetings:
#         at least 50% of the membership meetings,
#         which occur from March through October"
#       outcome: "the-sprout"
#       label: "the Sprout"
#     "joining-as-a-sprout-training":
#       says: "A Sprouting Seedling: reaches out within the next 3 months to
#         invite them to membership training"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
