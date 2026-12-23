# METADATA
# title: "Vice-Chair"
# custom:
#   position:
#     id: "vice-chair"
#     title: "Vice-Chair"
#     duties: "Assists the Chair, and replaces the Chair
#       when the Chair cannot meet their responsibilities."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/executive-body/duties-of-elected-officers/vice-chair"
package handbook["11th.garden"].positions["vice-chair"]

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
	"assists-the-chair": {
		"says": "Assists the Chair",
		"outcome": "vice-chair",
		"label": "the Vice-Chair",
		"authority": "position:vice-chair",
	},
	"replaces-the-chair-when-the-chair-cannot-meet-thei": {
		"says": "Replaces the Chair when the Chair cannot meet their responsibilities",
		"outcome": "vice-chair",
		"label": "the Vice-Chair",
		"authority": "position:vice-chair",
	},
}
