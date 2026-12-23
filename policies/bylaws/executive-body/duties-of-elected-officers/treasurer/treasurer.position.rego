# METADATA
# title: "Treasurer"
# custom:
#   position:
#     id: "treasurer"
#     title: "Treasurer"
#     duties: "Collects and records all money and in-kind donations,
#       is the custodian of the garden’s funds, reports at meetings,
#       co-signs checks with two designated co-signers,
#       and prepares the quarterly report to MLT."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/executive-body/duties-of-elected-officers/treasurer"
package handbook["11th.garden"].positions.treasurer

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
	"collects-and-records-all-money-and-in-kind-donatio": {
		"says": "Collects and records all money and in-kind donations",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"is-the-custodian-of-the-gardens-funds": {
		"says": "Is the custodian of the garden’s funds",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"reports-at-meetings": {
		"says": "Reports at meetings",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"co-signs-checks-with-two-designated-co-signers": {
		"says": "Co-signs checks with two designated co-signers",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"prepares-the-quarterly-report-to-mlt": {
		"says": "Prepares the quarterly report to MLT",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
}
