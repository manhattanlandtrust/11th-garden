# The examples of No claims against the City’s people, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["no-claims-against-the-citys-people_test"]

import data.handbook["11th.garden"].policies["no-claims-against-the-citys-people"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: A claim about something else entirely
# It has nothing to do with the agreement.
# The answer should be yes.

# METADATA
# title: "A claim about something else entirely"
# custom:
#   example:
#     id: "unrelated"
#     title: "A claim about something else entirely"
#     facts: {"about-this-agreement": false}
#     expect: {allow: true}
test_unrelated if {
	answer := policy.decision with input as {"facts": {"about-this-agreement": false}}
	answer.allow == true
}

# Example: Suing a GreenThumb worker over late soil
# It is about something done or not done under the agreement.
# The answer should be no.

# METADATA
# title: "Suing a GreenThumb worker over late soil"
# custom:
#   example:
#     id: "late-soil"
#     title: "Suing a GreenThumb worker over late soil"
#     facts: {"about-this-agreement": true}
#     expect: {allow: false, because: ["never"]}
test_late_soil if {
	answer := policy.decision with input as {"facts": {"about-this-agreement": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"never"}
}

# What it refuses in "Suing a GreenThumb worker over late soil",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_late_soil_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"about-this-agreement": true,
		"clause": "no-claims-against-the-citys-people",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
