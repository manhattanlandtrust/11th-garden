# METADATA
# title: "Head of the Fundraising & Grants Committee"
# custom:
#   position:
#     id: "fundraising-and-grants-head"
#     title: "Head of the Fundraising & Grants Committee"
#     "on": ["committee:fundraising-and-grants"]
#     setIn: "pnp/the-members-committees"
package handbook["11th.garden"].positions["fundraising-and-grants-head"]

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
