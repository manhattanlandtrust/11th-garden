# The examples of Approving an expense, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["approving-an-expense_test"]

import data.handbook["11th.garden"].policies["approving-an-expense"] as policy
import rego.v1

# Example: Soil for the spring
# The answer should be the members, by a vote at a meeting.

# METADATA
# title: "Soil for the spring"
# custom:
#   example:
#     id: "soil"
#     title: "Soil for the spring"
#     facts: {}
#     expect: {outcome: "members"}
test_soil if {
	answer := policy.decision with input as {"facts": {}}
	answer.outcome == "members"
}
