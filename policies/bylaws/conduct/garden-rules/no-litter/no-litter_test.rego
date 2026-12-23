# The examples of No litter, as tests: opa test shows whether the rules give the
# answers the organization says they should.
package handbook["11th.garden"].tests["no-litter_test"]

import data.handbook["11th.garden"].policies["no-litter"] as policy
import rego.v1

# Example: Reading on a bench
# It leaves no trash behind.
# The answer should be yes.

# METADATA
# title: "Reading on a bench"
# custom:
#   example:
#     id: "all-well"
#     title: "Reading on a bench"
#     facts: {litter: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"litter": false}}
	answer.allow == true
}

# Example: Cups left on the benches
# It leaves refuse or litter.
# The answer should be no.

# METADATA
# title: "Cups left on the benches"
# custom:
#   example:
#     id: "not-litter"
#     title: "Cups left on the benches"
#     facts: {litter: true}
#     expect: {allow: false, because: ["litter"]}
test_not_litter if {
	answer := policy.decision with input as {"facts": {"litter": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"litter"}
}
