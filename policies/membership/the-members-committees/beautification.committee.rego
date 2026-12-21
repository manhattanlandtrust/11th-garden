# METADATA
# title: "Beautification Committee"
# custom:
#   committee:
#     id: "beautification"
#     name: "Beautification Committee"
#     head: "beautification-head"
#     setIn: "pnp/the-members-committees"
package handbook["11th.garden"].committees.beautification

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
	"beautification-chair": {
		"says": "Chairs the meetings of the Beautification Committee",
		"outcome": "beautification-head",
		"label": "the Head of the Beautification Committee",
		"authority": "position:beautification-head",
	},
	"beautification-minutes": {
		"says": "Keeps the minutes and records of the Beautification Committee",
		"outcome": "beautification-head",
		"label": "the Head of the Beautification Committee",
		"authority": "position:beautification-head",
	},
}
