# The examples of Deciding without a full member, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["deciding-without-a-full-member_test"]

import data.handbook["11th.garden"].policies["deciding-without-a-full-member"] as policy
import rego.v1

# Example: Moving the chairs in before the rain, with nobody else there
# No full member is there and the decision is a limited one.
# The answer should be yes.

# METADATA
# title: "Moving the chairs in before the rain, with nobody else there"
# custom:
#   example:
#     id: "all-well"
#     title: "Moving the chairs in before the rain, with nobody else there"
#     facts: {"no-full-member-there": true, "is-a-limited-decision": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"no-full-member-there": true, "is-a-limited-decision": true}}
	answer.allow == true
}

# Example: Deciding it over a full member’s head
# A full member is there and the decision is a limited one.
# The answer should be no, because of (a).

# METADATA
# title: "Deciding it over a full member’s head"
# custom:
#   example:
#     id: "not-no-full-member-there"
#     title: "Deciding it over a full member’s head"
#     facts: {"no-full-member-there": false, "is-a-limited-decision": true}
#     expect: {allow: false, because: ["no-full-member-there"]}
test_not_no_full_member_there if {
	answer := policy.decision with input as {"facts": {"no-full-member-there": false, "is-a-limited-decision": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-full-member-there"}
}

# Example: Giving away a vacant plot
# No full member is there and the decision is more than a limited one.
# The answer should be no, because of (b).

# METADATA
# title: "Giving away a vacant plot"
# custom:
#   example:
#     id: "not-is-a-limited-decision"
#     title: "Giving away a vacant plot"
#     facts: {"no-full-member-there": true, "is-a-limited-decision": false}
#     expect: {allow: false, because: ["is-a-limited-decision"]}
test_not_is_a_limited_decision if {
	answer := policy.decision with input as {"facts": {"no-full-member-there": true, "is-a-limited-decision": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"is-a-limited-decision"}
}
