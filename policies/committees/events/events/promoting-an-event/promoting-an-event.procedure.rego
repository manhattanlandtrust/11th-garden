# METADATA
# title: "Promoting an event"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "promoting-an-event"
#     title: "Promoting an event"
#     purpose: "file://./comments.md#purpose"
#     trigger: "An event is approved"
#     outcome: "The event is promoted, and its photos posted"
#     steps:
#       - id: "newsletter"
#         actor: "The Events Committee"
#         action: "submits it to the monthly newsletter as soon as it
#           is approved"
#         policies: []
#       - id: "four-weeks"
#         actor: "The Events Committee"
#         action: "four weeks before, posts the Live Music Series flyer without
#           the lineup, pinned to the top, and adds a Facebook event"
#         policies: [{policy: "a-flyer"}]
#       - id: "two-weeks"
#         actor: "The Events Committee"
#         action: "two weeks before, posts the Live Music Series with the
#           lineup, pinned to the top, and archives the post without it,
#           on Instagram and Facebook"
#         policies: []
#       - id: "six-days"
#         actor: "The Events Committee"
#         action: "six days before, at noon, reposts it on the story with a
#           label, as “This Saturday” on a Sunday:
#           not ambiguous, as the flyer has the date and time"
#         policies: []
#       - id: "two-days"
#         actor: "The Events Committee"
#         action: "two days before, at 6 pm, posts the same story as six days
#           before: posted on a Thursday night, it is there until Friday night"
#         policies: []
#       - id: "the-day"
#         actor: "The Events Committee"
#         action: "on the day, at 9 am, reposts it as “Today 3 - 7”,
#           in a different color and larger letters than six
#           and two days before"
#         policies: []
#       - id: "after"
#         actor: "The Events Committee"
#         action: "the day after, archives the main post;
#           a few days after, posts images from the event,
#           tagging the participants and bragging about its achievements,
#           a post that is permanent, and submits the images for the
#           monthly newsletter"
#         policies: [{policy: "a-photo-to-post"}]
#       - id: "tips"
#         actor: "The Events Committee"
#         action: "keeps to the posting tips throughout"
#         details: "Only one post per event, pinned to the top.
#           Post on the story by “sharing” the regular post
#           that has the save the date. Always archive old flyers:
#           only actual pictures should be permanent.
#           Always add a “save the date” to the post,
#           which lets the reader ask Instagram to remind them.
#           Always add a background to text, cover no words, try to center it,
#           and try not to cover any meaningful part of the artwork.
#           Be creative with the main post’s caption,
#           but keep story posts simple. Pick meaningful hashtags,
#           reusing the same ones for repeating events,
#           as #livemusic and #livemusicseries."
#         policies: []
package handbook["11th.garden"].procedures["promoting-an-event"]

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
#   People hear of an event early, are reminded, and see it afterward;
#   one post an event, pinned, and only real photos kept.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "promoting-an-event-newsletter":
#       says: "Promoting an event: submits it to the monthly newsletter as soon
#         as it is approved"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "promoting-an-event-four-weeks":
#       says: "Promoting an event: four weeks before,
#         posts the Live Music Series flyer without the lineup,
#         pinned to the top, and adds a Facebook event"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "promoting-an-event-two-weeks":
#       says: "Promoting an event: two weeks before,
#         posts the Live Music Series with the lineup, pinned to the top,
#         and archives the post without it, on Instagram and Facebook"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "promoting-an-event-six-days":
#       says: "Promoting an event: six days before, at noon,
#         reposts it on the story with a label, as “This Saturday” on a Sunday:
#         not ambiguous, as the flyer has the date and time"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "promoting-an-event-two-days":
#       says: "Promoting an event: two days before, at 6 pm,
#         posts the same story as six days before:
#         posted on a Thursday night, it is there until Friday night"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "promoting-an-event-the-day":
#       says: "Promoting an event: on the day, at 9 am,
#         reposts it as “Today 3 - 7”, in a different color
#         and larger letters than six and two days before"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "promoting-an-event-after":
#       says: "Promoting an event: the day after, archives the main post;
#         a few days after, posts images from the event,
#         tagging the participants and bragging about its achievements,
#         a post that is permanent, and submits the images for the
#         monthly newsletter"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "promoting-an-event-tips":
#       says: "Promoting an event: keeps to the posting tips throughout"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
