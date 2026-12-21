# METADATA
# title: "Grievance Coordinator"
# custom:
#   position:
#     id: "grievance-coordinator"
#     title: "Grievance Coordinator"
#     duties: "Gives warnings with the Chair, receives incident reports
#       and appeals, and can agree that a suspension waits for the
#       Executive Body."
#     "on": []
#     setIn: "pnp/grievance-procedure"
package handbook["11th.garden"].positions["grievance-coordinator"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
duties := record.duties
on := record.on
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"gives-warnings-with-the-chair": {
		"says": "Gives warnings with the Chair",
		"outcome": "grievance-coordinator",
		"label": "the Grievance Coordinator",
		"authority": "position:grievance-coordinator",
	},
	"receives-incident-reports-and-appeals": {
		"says": "Receives incident reports and appeals",
		"outcome": "grievance-coordinator",
		"label": "the Grievance Coordinator",
		"authority": "position:grievance-coordinator",
	},
	"can-agree-that-a-suspension-waits-for-the-executiv": {
		"says": "Can agree that a suspension waits for the Executive Body",
		"outcome": "grievance-coordinator",
		"label": "the Grievance Coordinator",
		"authority": "position:grievance-coordinator",
	},
}
