# The examples of Keeping the seal, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["keeping-the-seal_test"]

import data.handbook["11th.garden"].policies["keeping-the-seal"] as policy
import rego.v1

# Example: Most of the time
# The Secretary holds it.
# The answer should be the Secretary.

# METADATA
# title: "Most of the time"
# custom:
#   example:
#     id: "usually"
#     title: "Most of the time"
#     facts: {"secretary-holds-it": true}
#     expect: {outcome: "secretary"}
test_usually if {
	answer := policy.decision with input as {"facts": {"secretary-holds-it": true}}
	answer.outcome == "secretary"
}

# Example: While the Secretary is away
# The Secretary does not hold it.
# The answer should be the Chair, or the Vice-Chair.

# METADATA
# title: "While the Secretary is away"
# custom:
#   example:
#     id: "away"
#     title: "While the Secretary is away"
#     facts: {"secretary-holds-it": false}
#     expect: {outcome: "chair"}
test_away if {
	answer := policy.decision with input as {"facts": {"secretary-holds-it": false}}
	answer.outcome == "chair"
}
