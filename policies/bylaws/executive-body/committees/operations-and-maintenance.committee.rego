# METADATA
# title: "Operations and Maintenance Committee"
# custom:
#   committee:
#     id: "operations-and-maintenance"
#     name: "Operations and Maintenance Committee"
#     purpose: "Keeps the garden running day to day:
#       watering, sweeping, repairs, tools and trash."
#     handles:
#       - "Clears borrowing tools"
#       - "Plans volunteer days and maintenance work"
#       - "Fixes what is broken, and reminds members of the rules"
#       - "Assigns community plots"
#     head: "operations-and-maintenance-head"
#     setIn: "bylaws/executive-body/committees"
package handbook["11th.garden"].committees["operations-and-maintenance"]

import rego.v1

# The committee, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.committee
}

id := record.id
name := record.name
purpose := record.purpose
handles := record.handles
head := record.head
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"clears-borrowing-tools": {
		"says": "Clears borrowing tools",
		"outcome": "operations-and-maintenance",
		"label": "the Operations and Maintenance Committee",
		"authority": "committee:operations-and-maintenance",
	},
	"plans-volunteer-days-and-maintenance-work": {
		"says": "Plans volunteer days and maintenance work",
		"outcome": "operations-and-maintenance",
		"label": "the Operations and Maintenance Committee",
		"authority": "committee:operations-and-maintenance",
	},
	"fixes-what-is-broken": {
		"says": "Fixes what is broken",
		"outcome": "operations-and-maintenance",
		"label": "the Operations and Maintenance Committee",
		"authority": "committee:operations-and-maintenance",
	},
	"reminds-members-of-the-rules": {
		"says": "Reminds members of the rules",
		"outcome": "operations-and-maintenance",
		"label": "the Operations and Maintenance Committee",
		"authority": "committee:operations-and-maintenance",
	},
	"assigns-community-plots": {
		"says": "Assigns community plots",
		"outcome": "operations-and-maintenance",
		"label": "the Operations and Maintenance Committee",
		"authority": "committee:operations-and-maintenance",
	},
	"operations-and-maintenance-chair": {
		"says": "Chairs the meetings of the Operations and Maintenance Committee",
		"outcome": "operations-and-maintenance-head",
		"label": "the Head of the Operations and Maintenance Committee",
		"authority": "position:operations-and-maintenance-head",
	},
	"operations-and-maintenance-minutes": {
		"says": "Keeps the minutes and records of the Operations and Maintenance Committee",
		"outcome": "operations-and-maintenance-head",
		"label": "the Head of the Operations and Maintenance Committee",
		"authority": "position:operations-and-maintenance-head",
	},
}
