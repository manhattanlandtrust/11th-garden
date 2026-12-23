# METADATA
# title: "Head of the Operations and Maintenance Committee"
# custom:
#   position:
#     id: "operations-and-maintenance-head"
#     title: "Head of the Operations and Maintenance Committee"
#     duties: "Clears borrowing a tool."
#     chosen: "elected"
#     "on": ["committee:operations-and-maintenance", "executive"]
#     setIn: "bylaws/executive-body/committees"
package handbook["11th.garden"].positions["operations-and-maintenance-head"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
duties := record.duties
chosen := record.chosen
on := record.on
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"clears-borrowing-a-tool": {
		"says": "Clears borrowing a tool",
		"outcome": "operations-and-maintenance-head",
		"label": "the Head of the Operations and Maintenance Committee",
		"authority": "position:operations-and-maintenance-head",
	},
}
