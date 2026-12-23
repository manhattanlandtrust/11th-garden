# The examples of Where claims under the GreenThumb agreement are heard,
# as tests: opa test shows whether the rules give the answers the organization
# says they should.
package handbook["11th.garden"].tests["where-greenthumb-claims-are-heard_test"]

import data.handbook["11th.garden"].policies["where-greenthumb-claims-are-heard"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: A claim in the State’s court in Manhattan
# The court is a court of the State of New York in the City
# and County of New York.
# The answer should be yes.

# METADATA
# title: "A claim in the State’s court in Manhattan"
# custom:
#   example:
#     id: "state-court"
#     title: "A claim in the State’s court in Manhattan"
#     facts: {court: "state-new-york-county"}
#     expect: {allow: true}
test_state_court if {
	answer := policy.decision with input as {"facts": {"court": "state-new-york-county"}}
	answer.allow == true
}

# Example: A claim in a New Jersey court
# The court is a court anywhere else.
# The answer should be no.

# METADATA
# title: "A claim in a New Jersey court"
# custom:
#   example:
#     id: "new-jersey"
#     title: "A claim in a New Jersey court"
#     facts: {court: "elsewhere"}
#     expect: {allow: false, because: ["in-new-york"]}
test_new_jersey if {
	answer := policy.decision with input as {"facts": {"court": "elsewhere"}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-new-york"}
}

# What it refuses in "A claim in a New Jersey court",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_new_jersey_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"court": "elsewhere",
		"clause": "where-greenthumb-claims-are-heard",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
