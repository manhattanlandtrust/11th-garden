# METADATA
# title: "Putting out the trash"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "putting-out-the-trash"
#     title: "Putting out the trash"
#     purpose: "file://./comments.md#purpose"
#     trigger: "There is trash, recycling, bulk or broken glass to throw out"
#     outcome: "It is out on the curb for collection"
#     steps:
#       - id: "when"
#         actor: "Whoever takes it out"
#         action: "puts it out on a collection night, Tuesday,
#           Thursday or Sunday after 8 pm (DSNY prefers Thursday),
#           and recycling on Tuesday night; on holidays,
#           checks https://x.com/NYCSanitation to know
#           if collection is rescheduled"
#         policies: [{policy: "when-trash-goes-out"}]
#       - id: "bulk"
#         actor: "Whoever takes it out"
#         action: "puts out bulk items and home repair debris as the Department
#           of Sanitation asks"
#         details: "“If you have a large number of items,
#           consider placing them out over several collection days.”
#           “You can put out up to six items (bags,
#           bundles) curbside for home repair debris.”
#           Bulk items, for example: bundles of processed wood (nails removed,
#           tied in bundles no more than 2 feet high and 4 feet long),
#           and lumber (no larger than 2 feet high and 4 feet long bales).
#           “Large items that are all metal, mostly metal
#           or rigid plastic are recyclable as bulk items”:
#           aluminum lawn furniture with plastic webbing, barbecue grills,
#           buckets, crates, and pipes no longer than 4 feet."
#         policies: []
#       - id: "glass"
#         actor: "Whoever takes it out"
#         action: "packs broken glass as the Department of Sanitation asks"
#         details: "“When throwing out broken glass,
#           it should be placed in a cardboard box labeled ‘broken glass’ to
#           avoid bag punctures. The box should be sealed with tape
#           and placed in a trash can or securely closed trash bag.
#           Small containers of broken glass may be placed directly into a trash
#           can or bag. Larger cardboard boxes with broken glass inside
#           that are properly sealed and labeled can be placed out for
#           collection next to regular trash containers and bags.
#           The broken ends of smaller single pieces of broken glass can
#           sometimes be protected with several pages of newspaper taped around
#           the broken end before being placed into a trash can or bag.”"
#         policies: []
package handbook["11th.garden"].procedures["putting-out-the-trash"]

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
#   The garden’s trash goes out when the city collects it, safely packed.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "putting-out-the-trash-when":
#       says: "Putting out the trash: puts it out on a collection night,
#         Tuesday, Thursday or Sunday after 8 pm (DSNY prefers Thursday),
#         and recycling on Tuesday night; on holidays,
#         checks https://x.com/NYCSanitation to know
#         if collection is rescheduled"
#       outcome: "whoever-takes-it-out"
#       label: "whoever takes it out"
#     "putting-out-the-trash-bulk":
#       says: "Putting out the trash: puts out bulk items
#         and home repair debris as the Department of Sanitation asks"
#       outcome: "whoever-takes-it-out"
#       label: "whoever takes it out"
#     "putting-out-the-trash-glass":
#       says: "Putting out the trash: packs broken glass as the Department of
#         Sanitation asks"
#       outcome: "whoever-takes-it-out"
#       label: "whoever takes it out"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
