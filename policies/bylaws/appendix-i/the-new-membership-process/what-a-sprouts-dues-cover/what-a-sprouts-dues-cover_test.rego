# The examples of What a Sprout’s dues cover, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["what-a-sprouts-dues-cover_test"]

import data.handbook["11th.garden"].policies["what-a-sprouts-dues-cover"] as policy
import rego.v1

# Example: Signed up in May
# They signed up between March and September.
# The answer should be full dues, covering the membership year from March
# to March.

# METADATA
# title: "Signed up in May"
# custom:
#   example:
#     id: "may"
#     title: "Signed up in May"
#     facts: {"joined-in-season": true}
#     expect: {outcome: "full"}
test_may if {
	answer := policy.decision with input as {"facts": {"joined-in-season": true}}
	answer.outcome == "full"
}

# Example: Signed up in November
# They signed up after September.
# The answer should be half price, covering them through the next March.

# METADATA
# title: "Signed up in November"
# custom:
#   example:
#     id: "november"
#     title: "Signed up in November"
#     facts: {"joined-in-season": false}
#     expect: {outcome: "half"}
test_november if {
	answer := policy.decision with input as {"facts": {"joined-in-season": false}}
	answer.outcome == "half"
}
