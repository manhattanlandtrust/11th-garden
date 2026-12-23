# METADATA
# title: "Chair"
# custom:
#   position:
#     id: "chair"
#     title: "Chair"
#     duties: "Presides at general body meetings and at executive body meetings,
#       delegates responsibilities to the Vice-Chair,
#       and votes only to break a tie."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/executive-body/duties-of-elected-officers/chair"
package handbook["11th.garden"].positions.chair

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
	"presides-at-general-body-meetings-and-at-executive": {
		"says": "Presides at general body meetings and at executive body meetings",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"delegates-responsibilities-to-the-vice-chair": {
		"says": "Delegates responsibilities to the Vice-Chair",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
	"votes-only-to-break-a-tie": {
		"says": "Votes only to break a tie",
		"outcome": "chair",
		"label": "the Chair",
		"authority": "position:chair",
	},
}
