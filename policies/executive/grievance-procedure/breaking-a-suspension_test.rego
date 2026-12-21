# The examples of Breaking a suspension, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["breaking-a-suspension_test"]

import data.handbook["11th.garden"].policies["breaking-a-suspension"] as policy
import rego.v1

# Example: Came to an event while suspended
# They are the one suspended.
# The answer should be breaking their suspension has it extended by a week.

# METADATA
# title: "Came to an event while suspended"
# custom:
#   example:
#     id: "came-anyway"
#     title: "Came to an event while suspended"
#     facts: {suspended: true}
#     expect: {outcome: "extended"}
test_came_anyway if {
	answer := policy.decision with input as {"facts": {"suspended": true}}
	answer.outcome == "extended"
}

# Example: Let a suspended member in, and said nothing
# They let a suspended member break their suspension, without reporting it.
# The answer should be letting a suspended member break theirs,
# without reporting it, is suspended for a week.

# METADATA
# title: "Let a suspended member in, and said nothing"
# custom:
#   example:
#     id: "let-them-in"
#     title: "Let a suspended member in, and said nothing"
#     facts: {suspended: false}
#     expect: {outcome: "suspended"}
test_let_them_in if {
	answer := policy.decision with input as {"facts": {"suspended": false}}
	answer.outcome == "suspended"
}
