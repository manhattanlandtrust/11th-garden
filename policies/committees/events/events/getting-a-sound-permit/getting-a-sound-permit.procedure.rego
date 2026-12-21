# METADATA
# title: "Getting a sound permit"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "getting-a-sound-permit"
#     title: "Getting a sound permit"
#     purpose: "file://./comments.md#purpose"
#     trigger: "An event with amplified music is approved"
#     outcome: "A laminated permit, for the right date and place,
#       is on the front gate"
#     steps:
#       - id: "letter"
#         actor: "The Events Committee"
#         action: "gets an official letter saying the garden has permission for
#           the event, ideally from MLT, or else from the Chair"
#         policies: []
#       - id: "money-order"
#         actor: "Whoever has a garden debit card"
#         action: "takes $45 from the garden’s funds for a certified check
#           or money order payable to “Police Department, City of New York”,
#           written in pen, most easily at the post office on 14th Street,
#           and leaves it in the garden"
#         policies: []
#       - id: "hours"
#         actor: "The Events Committee"
#         action: "chooses a 4-hour period before 7 pm,
#           a limit the police department has, when amplified music will be
#           allowed, usually 3 to 7 pm on Saturday,
#           and confirms it with the head of the Events Committee"
#         policies: [{policy: "amplified-music"}]
#       - id: "form"
#         actor: "The applicant"
#         action: "fills in a Sound Device Permit"
#         details: "Its answers: the 9th Precinct;
#           their own name, address and phone; that the applicant is an
#           organization, the garden (11th Street Community Garden,
#           422 E 11th St, New York, NY 10009, (917) 773-8440);
#           the event’s location, 11th Street Community Garden, 422 E 11th St,
#           which is within 500 feet of a school, church,
#           hospital or similar institution; 77 db at 50 ft; about 25 people;
#           no funds to be solicited; and no permit from the Department of
#           Social Services, leaving its explanation blank."
#         policies: []
#       - id: "precinct"
#         actor: "The applicant"
#         action: "takes it to the 9th Precinct, 321 E 5th St,
#           at least five days before the event,
#           though the precinct has asked for a couple of days,
#           and picks the permit up when the precinct says, often at once"
#         policies: []
#       - id: "check"
#         actor: "The applicant"
#         action: "checks the permit has the right date
#           and place before leaving the station"
#         policies: []
#       - id: "post"
#         actor: "The applicant"
#         action: "ensures a laminated copy of the permit is posted on the front
#           gate as soon as they receive it: they can give it to the Chair as
#           soon as they receive it, who posts it"
#         policies: []
package handbook["11th.garden"].procedures["getting-a-sound-permit"]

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
#   Amplified music is legal in the garden only with the police precinct’s
#   permit, posted on the gate.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "getting-a-sound-permit-letter":
#       says: "Getting a sound permit: gets an official letter saying the garden
#         has permission for the event, ideally from MLT,
#         or else from the Chair"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "getting-a-sound-permit-money-order":
#       says: "Getting a sound permit: takes $45 from the garden’s funds for a
#         certified check or money order payable to “Police Department,
#         City of New York”, written in pen, most easily at the post office on
#         14th Street, and leaves it in the garden"
#       outcome: "whoever-has-a-garden-debit-card"
#       label: "whoever has a garden debit card"
#     "getting-a-sound-permit-hours":
#       says: "Getting a sound permit: chooses a 4-hour period before 7 pm,
#         a limit the police department has, when amplified music will be
#         allowed, usually 3 to 7 pm on Saturday,
#         and confirms it with the head of the Events Committee"
#       outcome: "events"
#       label: "the Events Committee"
#       authority: "committee:events"
#     "getting-a-sound-permit-form":
#       says: "Getting a sound permit: fills in a Sound Device Permit"
#       outcome: "the-applicant"
#       label: "the applicant"
#     "getting-a-sound-permit-precinct":
#       says: "Getting a sound permit: takes it to the 9th Precinct,
#         321 E 5th St, at least five days before the event,
#         though the precinct has asked for a couple of days,
#         and picks the permit up when the precinct says, often at once"
#       outcome: "the-applicant"
#       label: "the applicant"
#     "getting-a-sound-permit-check":
#       says: "Getting a sound permit: checks the permit has the right date
#         and place before leaving the station"
#       outcome: "the-applicant"
#       label: "the applicant"
#     "getting-a-sound-permit-post":
#       says: "Getting a sound permit: ensures a laminated copy of the permit is
#         posted on the front gate as soon as they receive it:
#         they can give it to the Chair as soon as they receive it,
#         who posts it"
#       outcome: "the-applicant"
#       label: "the applicant"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
