# The examples of Working in a community plot, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["working-in-a-community-plot_test"]

import data.handbook["11th.garden"].policies["working-in-a-community-plot"] as policy
import rego.v1

# Example: A member waiting for a plot of their own
# They are a member who wishes to work in the garden.
# The answer should be yes.

# METADATA
# title: "A member waiting for a plot of their own"
# custom:
#   example:
#     id: "all-well"
#     title: "A member waiting for a plot of their own"
#     facts: {"is-a-member": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"is-a-member": true}}
	answer.allow == true
}

# Example: A visitor pulling up carrots
# They are not a member.
# The answer should be no.

# METADATA
# title: "A visitor pulling up carrots"
# custom:
#   example:
#     id: "not-is-a-member"
#     title: "A visitor pulling up carrots"
#     facts: {"is-a-member": false}
#     expect: {allow: false, because: ["is-a-member"]}
test_not_is_a_member if {
	answer := policy.decision with input as {"facts": {"is-a-member": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"is-a-member"}
}
