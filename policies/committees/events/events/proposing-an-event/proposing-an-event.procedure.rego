# METADATA
# title: "Proposing an event"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "proposing-an-event"
#     title: "Proposing an event"
#     purpose: "file://./comments.md#purpose"
#     trigger: "Someone wants to hold an event in the garden"
#     outcome: "The event is approved, with a member supervising,
#       or they know why not"
#     steps:
#       - id: "propose"
#         actor: "Whoever proposes it"
#         action: "fills in the event proposal, and confirms
#           that alcohol is never allowed and nothing is sold"
#         details: "Fills in the Event Proposal Form: their name and email;
#           how much they are able to donate; how many attendees they expect;
#           who would lead the event, themselves or another;
#           whether a member is already involved, and who;
#           the date, and the times it starts and ends;
#           whether it will have food, food cooked in the garden,
#           acoustic music, amplified music (which needs a permit from the city
#           after approval), something interactive (crafts, etc.),
#           teaching the community, a gallery, or a projector (movies,
#           visual aid), none of which is required;
#           a title for the event, as “Spring Painting Class”;
#           the event’s details; and whether and where they will advertise it.
#           They confirm they understand that alcohol is never allowed in the
#           garden, and that ticket or merchandise sales are not allowed:
#           any donations must go to the garden."
#         policies: [{policy: "an-event-proposal"}]
#       - id: "decide"
#         actor: "The Events Committee"
#         action: "decides"
#         policies:
#           - policy: "holding-an-event"
#             otherwise: "Say why, and what would change it."
#       - id: "supervisor"
#         actor: "The Events Committee"
#         action: "assigns a garden volunteer to supervise it,
#           if no member is involved"
#         policies: []
#       - id: "permit"
#         actor: "Whoever proposes it"
#         action: "gets a sound permit from the city once it is approved,
#           for amplified music"
#         policies: [{policy: "amplified-music"}]
package handbook["11th.garden"].procedures["proposing-an-event"]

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
#   The Events Committee hears of every event before it happens,
#   and nobody is surprised on the day.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "proposing-an-event-propose":
#       says: "Proposing an event: fills in the event proposal,
#         and confirms that alcohol is never allowed and nothing is sold"
#       outcome: "whoever-proposes-it"
#       label: "whoever proposes it"
#     "proposing-an-event-decide":
#       says: "Proposing an event: decides"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "proposing-an-event-supervisor":
#       says: "Proposing an event: assigns a garden volunteer to supervise it,
#         if no member is involved"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "proposing-an-event-permit":
#       says: "Proposing an event: gets a sound permit from the city once it is
#         approved, for amplified music"
#       outcome: "whoever-proposes-it"
#       label: "whoever proposes it"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
