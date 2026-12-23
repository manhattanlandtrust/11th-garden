# The examples of No loud music or noise, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["no-noise_test"]

import data.handbook["11th.garden"].policies["no-noise"] as policy
import rego.v1

# Example: Reading on a bench
# It is quiet.
# The answer should be yes.

# METADATA
# title: "Reading on a bench"
# custom:
#   example:
#     id: "all-well"
#     title: "Reading on a bench"
#     facts: {loud: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"loud": false}}
	answer.allow == true
}

# Example: A speaker turned up
# It is loud music or unnecessary noise.
# The answer should be no.

# METADATA
# title: "A speaker turned up"
# custom:
#   example:
#     id: "not-loud"
#     title: "A speaker turned up"
#     facts: {loud: true}
#     expect: {allow: false, because: ["loud"]}
test_not_loud if {
	answer := policy.decision with input as {"facts": {"loud": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"loud"}
}
