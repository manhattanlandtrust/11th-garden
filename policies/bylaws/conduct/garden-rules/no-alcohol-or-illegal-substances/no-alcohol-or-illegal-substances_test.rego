# The examples of No alcohol or illegal substances, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["no-alcohol-or-illegal-substances_test"]

import data.handbook["11th.garden"].policies["no-alcohol-or-illegal-substances"] as policy
import rego.v1

# Example: Reading on a bench
# It involves no alcohol and it involves no illegal substance.
# The answer should be yes.

# METADATA
# title: "Reading on a bench"
# custom:
#   example:
#     id: "all-well"
#     title: "Reading on a bench"
#     facts: {alcohol: false, "illicit-drugs": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"alcohol": false, "illicit-drugs": false}}
	answer.allow == true
}

# Example: A bottle of wine at a picnic
# It involves alcohol and it involves no illegal substance.
# The answer should be no, because of (a).

# METADATA
# title: "A bottle of wine at a picnic"
# custom:
#   example:
#     id: "not-alcohol"
#     title: "A bottle of wine at a picnic"
#     facts: {alcohol: true, "illicit-drugs": false}
#     expect: {allow: false, because: ["alcohol"]}
test_not_alcohol if {
	answer := policy.decision with input as {"facts": {"alcohol": true, "illicit-drugs": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"alcohol"}
}

# Example: An illegal substance behind the shed
# It involves no alcohol and it involves an illegal substance.
# The answer should be no, because of (b).

# METADATA
# title: "An illegal substance behind the shed"
# custom:
#   example:
#     id: "not-illicit-drugs"
#     title: "An illegal substance behind the shed"
#     facts: {alcohol: false, "illicit-drugs": true}
#     expect: {allow: false, because: ["illicit-drugs"]}
test_not_illicit_drugs if {
	answer := policy.decision with input as {"facts": {"alcohol": false, "illicit-drugs": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"illicit-drugs"}
}
