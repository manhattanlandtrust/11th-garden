# METADATA
# title: "Head of the Membership Committee"
# custom:
#   position:
#     id: "membership-head"
#     title: "Head of the Membership Committee"
#     chosen: "elected"
#     "on": ["committee:membership", "executive"]
#     setIn: "bylaws/executive-body/committees"
package handbook["11th.garden"].positions["membership-head"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
chosen := record.chosen
on := record.on
set_in := record.setIn
