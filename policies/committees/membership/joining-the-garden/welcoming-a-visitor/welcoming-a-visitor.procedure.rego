# METADATA
# title: "Planting a new Seedling"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "welcoming-a-visitor"
#     title: "Planting a new Seedling"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A visitor asks how to join"
#     outcome: "They know when the next meeting is, have the form,
#       and come to the meeting"
#     steps:
#       - id: "poster"
#         actor: "Whoever is opening"
#         action: "points them to the membership process poster by the shed’s
#           door, above which the time of the next monthly membership meeting
#           is posted"
#         policies: []
#       - id: "form"
#         actor: "Whoever is opening"
#         action: "hands them the contact form that hangs by the donation box,
#           or the garden tablet: they can sign up at
#           https://11th.garden/contact or by the QR code printed on the form,
#           and anyone interested in becoming a member fills in the online
#           version, which includes the membership application"
#         details: "The membership application asks their name, email,
#           phone and address (living near the garden is not a requirement of
#           membership); whether they are interested in becoming a member,
#           which requires a commitment to volunteer work
#           and attendance at a monthly meeting; whether someone referred them;
#           whether they have been involved in a garden before;
#           what “community” means to them; why they want to be a member;
#           whether they would consider themselves a gardener or a carpenter,
#           and whether they are interested in helping organize events
#           or helping the membership grow, and which of the four most;
#           any other skills, as office work, accounting or budgeting,
#           community outreach, grant writing, city coordination
#           or creative work; and whether they already know any members.
#           It helps match them with a sponsor and a committee,
#           and it is alright to say no to any of these.
#           They agree that attending the monthly meeting every second Monday
#           night, and scheduling time to open the garden,
#           are requirements of membership, and that personal events are
#           generally not allowed, and alcohol or late-night access never.
#           Anyone unable to commit to meetings and opening is always welcome as
#           a Friend of the Garden, helping during planting
#           and work days posted on the calendar,
#           and signing up for the newsletter: membership means stewardship,
#           which comes with responsibilities, and we all depend on each other
#           to maintain our space."
#         policies: []
#       - id: "two-weeks"
#         actor: "Whoever is opening"
#         action: "explains that to become a Sprout they fill out the membership
#           application at least two weeks before the meeting"
#         policies: [{policy: "becoming-a-sprout"}]
#       - id: "expect"
#         actor: "Whoever is opening"
#         action: "explains that after filling out the form they will receive
#           the welcome email from someone on the Membership Committee,
#           with the last monthly newsletter forwarded,
#           and that the newsletter comes near the end of each month"
#         policies: []
#       - id: "invite"
#         actor: "Whoever is opening"
#         action: "hands them a paper invitation to the next garden meeting,
#           “You are now a Seedling”"
#         policies: []
#       - id: "work"
#         actor: "Whoever is opening"
#         action: "starts a visitor who is particularly motivated on some
#           volunteer work, as sweeping or watering, and logs their hours"
#         policies: []
#       - id: "introduce"
#         actor: "The visitor"
#         action: "introduces themselves to the other members
#           when they come to the meeting"
#         policies: []
package handbook["11th.garden"].procedures["welcoming-a-visitor"]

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
#   Everyone who wants to join starts the same way:
#   by coming to the next monthly meeting, having filled in the form.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "welcoming-a-visitor-poster":
#       says: "Planting a new Seedling: points them to the membership process
#         poster by the shed’s door, above which the time of the next monthly
#         membership meeting is posted"
#       outcome: "whoever-is-opening"
#       label: "whoever is opening"
#     "welcoming-a-visitor-form":
#       says: "Planting a new Seedling: hands them the contact form
#         that hangs by the donation box, or the garden tablet:
#         they can sign up at https://11th.garden/contact
#         or by the QR code printed on the form,
#         and anyone interested in becoming a member fills in the online
#         version, which includes the membership application"
#       outcome: "whoever-is-opening"
#       label: "whoever is opening"
#     "welcoming-a-visitor-two-weeks":
#       says: "Planting a new Seedling: explains
#         that to become a Sprout they fill out the membership application at
#         least two weeks before the meeting"
#       outcome: "whoever-is-opening"
#       label: "whoever is opening"
#     "welcoming-a-visitor-expect":
#       says: "Planting a new Seedling: explains
#         that after filling out the form they will receive the welcome email
#         from someone on the Membership Committee,
#         with the last monthly newsletter forwarded,
#         and that the newsletter comes near the end of each month"
#       outcome: "whoever-is-opening"
#       label: "whoever is opening"
#     "welcoming-a-visitor-invite":
#       says: "Planting a new Seedling: hands them a paper invitation to the
#         next garden meeting, “You are now a Seedling”"
#       outcome: "whoever-is-opening"
#       label: "whoever is opening"
#     "welcoming-a-visitor-work":
#       says: "Planting a new Seedling: starts a visitor
#         who is particularly motivated on some volunteer work,
#         as sweeping or watering, and logs their hours"
#       outcome: "whoever-is-opening"
#       label: "whoever is opening"
#     "welcoming-a-visitor-introduce":
#       says: "Planting a new Seedling: introduces themselves to the other
#         members when they come to the meeting"
#       outcome: "the-visitor"
#       label: "the visitor"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
