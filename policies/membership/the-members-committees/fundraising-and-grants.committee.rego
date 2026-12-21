# METADATA
# title: "Fundraising & Grants Committee"
# custom:
#   committee:
#     id: "fundraising-and-grants"
#     name: "Fundraising & Grants Committee"
#     head: "fundraising-and-grants-head"
#     setIn: "pnp/the-members-committees"
package handbook["11th.garden"].committees["fundraising-and-grants"]

import rego.v1

# The committee, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.committee
}

id := record.id
name := record.name
head := record.head
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"fundraising-and-grants-chair": {
		"says": "Chairs the meetings of the Fundraising & Grants Committee",
		"outcome": "fundraising-and-grants-head",
		"label": "the Head of the Fundraising & Grants Committee",
		"authority": "position:fundraising-and-grants-head",
	},
	"fundraising-and-grants-minutes": {
		"says": "Keeps the minutes and records of the Fundraising & Grants Committee",
		"outcome": "fundraising-and-grants-head",
		"label": "the Head of the Fundraising & Grants Committee",
		"authority": "position:fundraising-and-grants-head",
	},
}
