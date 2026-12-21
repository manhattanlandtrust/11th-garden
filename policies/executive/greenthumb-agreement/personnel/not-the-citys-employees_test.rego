# The examples of Not the City’s employees, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["not-the-citys-employees_test"]

import data.handbook["11th.garden"].policies["not-the-citys-employees"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: A Parks employee, in their own job
# They are a City officer or employee in their own right.
# The answer should be yes.

# METADATA
# title: "A Parks employee, in their own job"
# custom:
#   example:
#     id: "staff"
#     title: "A Parks employee, in their own job"
#     facts: {"city-officer": true}
#     expect: {allow: true}
test_staff if {
	answer := policy.decision with input as {"facts": {"city-officer": true}}
	answer.allow == true
}

# Example: A volunteer telling a neighbor they work for Parks
# They are a volunteer of the garden.
# The answer should be no.

# METADATA
# title: "A volunteer telling a neighbor they work for Parks"
# custom:
#   example:
#     id: "volunteer"
#     title: "A volunteer telling a neighbor they work for Parks"
#     facts: {"city-officer": false}
#     expect: {allow: false, because: ["never"]}
test_volunteer if {
	answer := policy.decision with input as {"facts": {"city-officer": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"never"}
}

# What it refuses in "A volunteer telling a neighbor they work for Parks",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_volunteer_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"city-officer": false,
		"clause": "not-the-citys-employees",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
