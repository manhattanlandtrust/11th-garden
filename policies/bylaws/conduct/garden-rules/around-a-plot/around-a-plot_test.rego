# The examples of Around a plot, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook["11th.garden"].tests["around-a-plot_test"]

import data.handbook["11th.garden"].policies["around-a-plot"] as policy
import rego.v1

# Example: Pots stacked, and the path swept
# The area around their plot is neat and clean.
# The answer should be yes.

# METADATA
# title: "Pots stacked, and the path swept"
# custom:
#   example:
#     id: "all-well"
#     title: "Pots stacked, and the path swept"
#     facts: {"kept-neat": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"kept-neat": true}}
	answer.allow == true
}

# Example: Pots and a rake left on the path
# The area around their plot is untidy.
# The answer should be no.

# METADATA
# title: "Pots and a rake left on the path"
# custom:
#   example:
#     id: "not-kept-neat"
#     title: "Pots and a rake left on the path"
#     facts: {"kept-neat": false}
#     expect: {allow: false, because: ["kept-neat"]}
test_not_kept_neat if {
	answer := policy.decision with input as {"facts": {"kept-neat": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept-neat"}
}
