# The examples of Who decides what, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["who-decides-what_test"]

import data.handbook["11th.garden"].policies["who-decides-what"] as policy
import rego.v1

# Example: A new rule about pets
# What is being decided is a policy issue.
# The answer should be the members, by vote at a meeting.

# METADATA
# title: "A new rule about pets"
# custom:
#   example:
#     id: "a-new-rule"
#     title: "A new rule about pets"
#     facts: {"decision-kind": "policy"}
#     expect: {outcome: "membership"}
test_a_new_rule if {
	answer := policy.decision with input as {"facts": {"decision-kind": "policy"}}
	answer.outcome == "membership"
}

# Example: Who opens on which day
# What is being decided is the running of the garden, within its policies.
# The answer should be the Executive Body.

# METADATA
# title: "Who opens on which day"
# custom:
#   example:
#     id: "a-schedule"
#     title: "Who opens on which day"
#     facts: {"decision-kind": "administration"}
#     expect: {outcome: "executive"}
test_a_schedule if {
	answer := policy.decision with input as {"facts": {"decision-kind": "administration"}}
	answer.outcome == "executive"
}
