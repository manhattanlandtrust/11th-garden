# The examples of What a newcomer is at first, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["what-a-newcomer-is_test"]

import data.handbook["11th.garden"].policies["what-a-newcomer-is"] as policy
import rego.v1

# Example: Anybody who asks to join
# The answer should be a Sprout, on probation.

# METADATA
# title: "Anybody who asks to join"
# custom:
#   example:
#     id: "anybody"
#     title: "Anybody who asks to join"
#     facts: {}
#     expect: {outcome: "probationary"}
test_anybody if {
	answer := policy.decision with input as {"facts": {}}
	answer.outcome == "probationary"
}
