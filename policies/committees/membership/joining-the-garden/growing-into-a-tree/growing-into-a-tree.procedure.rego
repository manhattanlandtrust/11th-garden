# METADATA
# title: "Growing a Sapling into a Tree"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "growing-into-a-tree"
#     title: "Growing a Sapling into a Tree"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A year has passed since they became a Sprout,
#       or the Executive Body speeds it up"
#     outcome: "They are a Tree, a full member"
#     steps:
#       - id: "ready"
#         actor: "The Membership Committee"
#         action: "ensures they have completed the New Member Checklist,
#           can access the Member Resources, and are familiar with the
#           Member Responsibilities"
#         policies: []
#       - id: "share"
#         actor: "The Membership Committee"
#         action: "checks they kept up their share:
#           2 open hours signed up for in advance each month of the garden
#           season, 25 over the entire year; 2 volunteer hours a month,
#           15 over the entire year; 4 of the 8 meetings;
#           and contributing to the committee they joined"
#         policies: [{policy: "a-members-share"}, {policy: "this-months-hours"}]
#       - id: "orientation"
#         actor: "The Membership Committee"
#         action: "holds the full membership orientation"
#         details: "Growing things in the garden:
#           the potting table and storing tools;
#           full sun, partial sun, partial shade
#           and full shade (measure how many hours of sun);
#           annuals and perennials; varying blooming seasons;
#           no trees, and large bushes must be approved;
#           the annual plant order, which comes in the spring (ordered at the
#           end of March, picked up at the end of April);
#           in NYC the estimated last frost is April 3rd,
#           when it is usually safe to plant things in the spring,
#           unless indicated on the seed packet;
#           plant bulbs in the fall, which we can usually get for free from the
#           city or other gardens; in NYC the estimated first frost is November
#           14th, when everything should be harvested
#           and sensitive perennials brought inside;
#           USDA Zone 7b, for perennials to survive the winter;
#           and don’t deadhead hydrangeas. Voting at meetings:
#           Robert’s Rules of Order; quorum; a majority vote and a ⅔ vote;
#           the by-laws, and amending them. The tool shed:
#           its organization system (color coded, labels, inventory);
#           tool safety and maintenance; keep the door closed,
#           even if it is not locked; and keep the garden tablet hidden.
#           Winterizing the garden: drain the hoses, dump all water out,
#           and never fill the rain barrels from November to March.
#           Member plots: full members are eligible to join a waitlist.
#           Leadership roles: the Chair and Vice-Chair, the Secretary,
#           the Treasurer, the committee heads, and the Executive Body;
#           nominations in September, and elections in October."
#         policies: []
#       - id: "vote"
#         actor: "The members"
#         action: "vote on them, by a simple majority"
#         policies:
#           - policy: "becoming-a-full-member"
#             otherwise: "Tell them what is still to do."
#           - policy: "room-for-a-full-member"
#             otherwise: "Wait for a place."
package handbook["11th.garden"].procedures["growing-into-a-tree"]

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
#   A year after becoming a Sprout, a Sapling who has kept up their share is
#   voted a Tree, a full, voting member.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "growing-into-a-tree-ready":
#       says: "Growing a Sapling into a Tree: ensures they have completed the
#         New Member Checklist, can access the Member Resources,
#         and are familiar with the Member Responsibilities"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
#     "growing-into-a-tree-share":
#       says: "Growing a Sapling into a Tree: checks they kept up their share:
#         2 open hours signed up for in advance each month of the garden season,
#         25 over the entire year; 2 volunteer hours a month,
#         15 over the entire year; 4 of the 8 meetings;
#         and contributing to the committee they joined"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
#     "growing-into-a-tree-orientation":
#       says: "Growing a Sapling into a Tree: holds the full
#         membership orientation"
#       outcome: "membership"
#       label: "the Membership Committee"
#       authority: "committee:membership"
#     "growing-into-a-tree-vote":
#       says: "Growing a Sapling into a Tree: vote on them,
#         by a simple majority"
#       outcome: "membership-2"
#       label: "the members"
#       authority: "membership"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
