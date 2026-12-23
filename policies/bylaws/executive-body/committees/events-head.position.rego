# METADATA
# title: "Head of the Events Committee"
# custom:
#   position:
#     id: "events-head"
#     title: "Head of the Events Committee"
#     chosen: "elected"
#     "on": ["committee:events", "executive"]
#     setIn: "bylaws/executive-body/committees"
package handbook["11th.garden"].positions["events-head"]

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
