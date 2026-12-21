# The examples of Calling a special meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["calling-a-special-meeting_test"]

import data.handbook["11th.garden"].policies["calling-a-special-meeting"] as policy
import data.org.fairgarden.meetings.policies["special-meetings"] as standard
import rego.v1

# Example: The Chair calls one about a broken water line
# An officer or a committee head calls it, or the Chair for an unsettled
# grievance, the number of members asking for it is 0 (0%),
# and the number of members is 20.
# The answer should be yes.

# METADATA
# title: "The Chair calls one about a broken water line"
# custom:
#   example:
#     id: "the-chair"
#     title: "The Chair calls one about a broken water line"
#     facts:
#       "officer-calling": true
#       "members-demanding": 0
#       "voting-members": 20
#     expect: {allow: true}
test_the_chair if {
	answer := policy.decision with input as {"facts": {
		"officer-calling": true,
		"members-demanding": 0,
		"voting-members": 20,
	}}
	answer.allow == true
}

# Example: Five of twenty members ask for one
# No officer or committee head calls it, the number of members asking for it is
# 5 (25%), and the number of members is 20.
# The answer should be yes.

# METADATA
# title: "Five of twenty members ask for one"
# custom:
#   example:
#     id: "five-of-twenty"
#     title: "Five of twenty members ask for one"
#     facts:
#       "officer-calling": false
#       "members-demanding": 5
#       "voting-members": 20
#     expect: {allow: true}
test_five_of_twenty if {
	answer := policy.decision with input as {"facts": {
		"officer-calling": false,
		"members-demanding": 5,
		"voting-members": 20,
	}}
	answer.allow == true
}

# Example: Two members ask for one
# No officer or committee head calls it, the number of members asking for it is
# 2 (10%), and the number of members is 20.
# The answer should be no.

# METADATA
# title: "Two members ask for one"
# custom:
#   example:
#     id: "two-members"
#     title: "Two members ask for one"
#     facts:
#       "officer-calling": false
#       "members-demanding": 2
#       "voting-members": 20
#     expect: {allow: false, because: ["called-by"]}
test_two_members if {
	answer := policy.decision with input as {"facts": {
		"officer-calling": false,
		"members-demanding": 2,
		"voting-members": 20,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"called-by"}
}

# What it allows in "The Chair calls one about a broken water line",
# nothing these documents follow refuses outright in the standard it answers.
test_the_chair_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"officer-calling": true,
		"members-demanding": 0,
		"voting-members": 20,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Five of twenty members ask for one",
# nothing these documents follow refuses outright in the standard it answers.
test_five_of_twenty_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"officer-calling": false,
		"members-demanding": 5,
		"voting-members": 20,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["calling-a-special-meeting"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
