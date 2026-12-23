# The examples of Being cordial and respectful, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["being-respectful_test"]

import data.handbook["11th.garden"].policies["being-respectful"] as policy
import rego.v1

# Example: Reading on a bench
# It is cordial and respectful to people and all other life forms.
# The answer should be yes.

# METADATA
# title: "Reading on a bench"
# custom:
#   example:
#     id: "all-well"
#     title: "Reading on a bench"
#     facts: {respectful: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"respectful": true}}
	answer.allow == true
}

# Example: Yelling at a neighbor
# It is rude or harmful.
# The answer should be no.

# METADATA
# title: "Yelling at a neighbor"
# custom:
#   example:
#     id: "not-respectful"
#     title: "Yelling at a neighbor"
#     facts: {respectful: false}
#     expect: {allow: false, because: ["respectful"]}
test_not_respectful if {
	answer := policy.decision with input as {"facts": {"respectful": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"respectful"}
}
