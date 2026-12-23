# The examples of Taking part in the garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["taking-part-in-the-garden_test"]

import data.handbook["11th.garden"].policies["taking-part-in-the-garden"] as policy
import rego.v1

# Example: A tidy plot, and at the spring planting
# They maintain their assigned area or plot, if they have one
# and they participate in garden activities.
# The answer should be yes.

# METADATA
# title: "A tidy plot, and at the spring planting"
# custom:
#   example:
#     id: "all-well"
#     title: "A tidy plot, and at the spring planting"
#     facts: {"area-maintained": true, "takes-part-in-activities": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"area-maintained": true, "takes-part-in-activities": true}}
	answer.allow == true
}

# Example: A plot left to weeds
# They neglect their assigned area or plot and they participate in
# garden activities.
# The answer should be no, because of (a).

# METADATA
# title: "A plot left to weeds"
# custom:
#   example:
#     id: "not-area-maintained"
#     title: "A plot left to weeds"
#     facts: {"area-maintained": false, "takes-part-in-activities": true}
#     expect: {allow: false, because: ["area-maintained"]}
test_not_area_maintained if {
	answer := policy.decision with input as {"facts": {"area-maintained": false, "takes-part-in-activities": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"area-maintained"}
}

# Example: Never at a work day or an event
# They maintain their assigned area or plot, if they have one
# and they take part in nothing.
# The answer should be no, because of (b).

# METADATA
# title: "Never at a work day or an event"
# custom:
#   example:
#     id: "not-takes-part-in-activities"
#     title: "Never at a work day or an event"
#     facts: {"area-maintained": true, "takes-part-in-activities": false}
#     expect: {allow: false, because: ["takes-part-in-activities"]}
test_not_takes_part_in_activities if {
	answer := policy.decision with input as {"facts": {"area-maintained": true, "takes-part-in-activities": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"takes-part-in-activities"}
}
