# The examples of No stealing, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook["11th.garden"].tests["no-stealing_test"]

import data.handbook["11th.garden"].policies["no-stealing"] as policy
import rego.v1

# Example: Reading on a bench
# It takes nothing that is not theirs.
# The answer should be yes.

# METADATA
# title: "Reading on a bench"
# custom:
#   example:
#     id: "all-well"
#     title: "Reading on a bench"
#     facts: {stealing: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"stealing": false}}
	answer.allow == true
}

# Example: Cutting flowers from someone else’s plot
# It takes what is not theirs.
# The answer should be no.

# METADATA
# title: "Cutting flowers from someone else’s plot"
# custom:
#   example:
#     id: "not-stealing"
#     title: "Cutting flowers from someone else’s plot"
#     facts: {stealing: true}
#     expect: {allow: false, because: ["stealing"]}
test_not_stealing if {
	answer := policy.decision with input as {"facts": {"stealing": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"stealing"}
}
