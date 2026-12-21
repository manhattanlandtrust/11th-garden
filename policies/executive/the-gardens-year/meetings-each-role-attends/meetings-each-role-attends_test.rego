# The examples of The meetings each role attends, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["meetings-each-role-attends_test"]

import data.handbook["11th.garden"].policies["meetings-each-role-attends"] as policy
import rego.v1

# Example: The Chair
# Their role is the Chair.
# The answer should be 5 meetings: the General Meeting,
# the Executive Committee Meeting, and half of the committee meetings (about 3).

# METADATA
# title: "The Chair"
# custom:
#   example:
#     id: "chair"
#     title: "The Chair"
#     facts: {role: "chair"}
#     expect: {outcome: "five"}
test_chair if {
	answer := policy.decision with input as {"facts": {"role": "chair"}}
	answer.outcome == "five"
}

# Example: The head of Events
# Their role is a committee head.
# The answer should be 3 meetings: the General Meeting,
# the Executive Committee Meeting, and their committee meeting.

# METADATA
# title: "The head of Events"
# custom:
#   example:
#     id: "events-head"
#     title: "The head of Events"
#     facts: {role: "head"}
#     expect: {outcome: "three"}
test_events_head if {
	answer := policy.decision with input as {"facts": {"role": "head"}}
	answer.outcome == "three"
}

# Example: The Treasurer
# Their role is the Secretary or the Treasurer, of the Executive Body.
# The answer should be 2 meetings: the General Meeting
# and the Executive Committee Meeting.

# METADATA
# title: "The Treasurer"
# custom:
#   example:
#     id: "treasurer"
#     title: "The Treasurer"
#     facts: {role: "officer"}
#     expect: {outcome: "two-executive"}
test_treasurer if {
	answer := policy.decision with input as {"facts": {"role": "officer"}}
	answer.outcome == "two-executive"
}

# Example: A full member
# Their role is a full member.
# The answer should be 2 meetings: the General Meeting
# and one committee meeting.

# METADATA
# title: "A full member"
# custom:
#   example:
#     id: "full"
#     title: "A full member"
#     facts: {role: "full"}
#     expect: {outcome: "two"}
test_full if {
	answer := policy.decision with input as {"facts": {"role": "full"}}
	answer.outcome == "two"
}

# Example: A new member
# Their role is a new member.
# The answer should be 1 meeting: the General Meeting.

# METADATA
# title: "A new member"
# custom:
#   example:
#     id: "new"
#     title: "A new member"
#     facts: {role: "new"}
#     expect: {outcome: "one"}
test_new if {
	answer := policy.decision with input as {"facts": {"role": "new"}}
	answer.outcome == "one"
}

# Example: A Friend of the garden
# Their role is a key member, a Friend or a visitor.
# The answer should be whatever meetings they choose,
# as the meeting load does not say.

# METADATA
# title: "A Friend of the garden"
# custom:
#   example:
#     id: "friend"
#     title: "A Friend of the garden"
#     facts: {role: "other"}
#     expect: {outcome: "unsaid"}
test_friend if {
	answer := policy.decision with input as {"facts": {"role": "other"}}
	answer.outcome == "unsaid"
}
