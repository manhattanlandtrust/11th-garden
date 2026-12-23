# The examples of Welcoming someone interested, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["welcoming-someone-interested_test"]

import data.handbook["11th.garden"].policies["welcoming-someone-interested"] as policy
import rego.v1

# Example: An email back, and the date of the next meeting
# The Membership Committee contacted them and they were invited to the next
# general meeting.
# The answer should be yes.

# METADATA
# title: "An email back, and the date of the next meeting"
# custom:
#   example:
#     id: "all-well"
#     title: "An email back, and the date of the next meeting"
#     facts: {"was-contacted": true, "was-invited": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"was-contacted": true, "was-invited": true}}
	answer.allow == true
}

# Example: No answer to their email
# Nobody contacted them and they were invited to the next general meeting.
# The answer should be no, because of (a).

# METADATA
# title: "No answer to their email"
# custom:
#   example:
#     id: "not-was-contacted"
#     title: "No answer to their email"
#     facts: {"was-contacted": false, "was-invited": true}
#     expect: {allow: false, because: ["was-contacted"]}
test_not_was_contacted if {
	answer := policy.decision with input as {"facts": {"was-contacted": false, "was-invited": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"was-contacted"}
}

# Example: An answer, and no invitation
# The Membership Committee contacted them and they were not invited to the next
# general meeting.
# The answer should be no, because of (b).

# METADATA
# title: "An answer, and no invitation"
# custom:
#   example:
#     id: "not-was-invited"
#     title: "An answer, and no invitation"
#     facts: {"was-contacted": true, "was-invited": false}
#     expect: {allow: false, because: ["was-invited"]}
test_not_was_invited if {
	answer := policy.decision with input as {"facts": {"was-contacted": true, "was-invited": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"was-invited"}
}
