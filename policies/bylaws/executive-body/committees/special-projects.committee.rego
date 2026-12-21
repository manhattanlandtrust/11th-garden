# METADATA
# title: "Special Projects Committee"
# custom:
#   committee:
#     id: "special-projects"
#     name: "Special Projects Committee"
#     purpose: "Stewards the projects that change the garden,
#       from a proposal to the last workday."
#     handles:
#       - "Approves projects outside the normal running of the garden"
#       - "Plans workdays for approved projects"
#       - "Collects ideas for new projects"
#     head: "special-projects-head"
#     setIn: "bylaws/executive-body/committees"
package handbook["11th.garden"].committees["special-projects"]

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
	"approves-projects-outside-the-normal-running-of-th": {
		"says": "Approves projects outside the normal running of the garden",
		"outcome": "special-projects",
		"label": "the Special Projects Committee",
		"authority": "committee:special-projects",
	},
	"plans-workdays-for-approved-projects": {
		"says": "Plans workdays for approved projects",
		"outcome": "special-projects",
		"label": "the Special Projects Committee",
		"authority": "committee:special-projects",
	},
	"collects-ideas-for-new-projects": {
		"says": "Collects ideas for new projects",
		"outcome": "special-projects",
		"label": "the Special Projects Committee",
		"authority": "committee:special-projects",
	},
	"special-projects-chair": {
		"says": "Chairs the meetings of the Special Projects Committee",
		"outcome": "special-projects-head",
		"label": "the Head of the Special Projects Committee",
		"authority": "position:special-projects-head",
	},
	"special-projects-minutes": {
		"says": "Keeps the minutes and records of the Special Projects Committee",
		"outcome": "special-projects-head",
		"label": "the Head of the Special Projects Committee",
		"authority": "position:special-projects-head",
	},
}
