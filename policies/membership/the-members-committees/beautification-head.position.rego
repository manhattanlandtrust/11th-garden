# METADATA
# title: "Head of the Beautification Committee"
# custom:
#   position:
#     id: "beautification-head"
#     title: "Head of the Beautification Committee"
#     "on": ["committee:beautification"]
#     setIn: "pnp/the-members-committees"
package handbook["11th.garden"].positions["beautification-head"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
on := record.on
set_in := record.setIn
