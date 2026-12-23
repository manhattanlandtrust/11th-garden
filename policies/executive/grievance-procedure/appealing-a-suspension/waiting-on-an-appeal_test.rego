# The examples of Waiting on an appeal, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["waiting-on-an-appeal_test"]

import data.handbook["11th.garden"].policies["waiting-on-an-appeal"] as policy
import data.org.fairgarden.membership.policies["appeal-waiting"] as standard
import rego.v1

# Example: The Chair agrees to wait
# The Chair agrees to wait, the Grievance Coordinator does not agree to wait,
# the number of voting members who agree to wait is 0 (0%),
# and the number of voting members is 20.
# The answer should be yes.

# METADATA
# title: "The Chair agrees to wait"
# custom:
#   example:
#     id: "the-chair"
#     title: "The Chair agrees to wait"
#     facts:
#       "chair-agrees": true
#       "coordinator-agrees": false
#       "members-agreeing": 0
#       "voting-members": 20
#     expect: {allow: true}
test_the_chair if {
	answer := policy.decision with input as {"facts": {
		"chair-agrees": true,
		"coordinator-agrees": false,
		"members-agreeing": 0,
		"voting-members": 20,
	}}
	answer.allow == true
}

# Example: Six of twenty voting members agree
# The Chair does not agree to wait, the Grievance Coordinator does not agree to
# wait, the number of voting members who agree to wait is 6 (30%),
# and the number of voting members is 20.
# The answer should be yes.

# METADATA
# title: "Six of twenty voting members agree"
# custom:
#   example:
#     id: "members"
#     title: "Six of twenty voting members agree"
#     facts:
#       "chair-agrees": false
#       "coordinator-agrees": false
#       "members-agreeing": 6
#       "voting-members": 20
#     expect: {allow: true}
test_members if {
	answer := policy.decision with input as {"facts": {
		"chair-agrees": false,
		"coordinator-agrees": false,
		"members-agreeing": 6,
		"voting-members": 20,
	}}
	answer.allow == true
}

# Example: Two members agree
# The Chair does not agree to wait, the Grievance Coordinator does not agree to
# wait, the number of voting members who agree to wait is 2 (10%),
# and the number of voting members is 20.
# The answer should be no.

# METADATA
# title: "Two members agree"
# custom:
#   example:
#     id: "two-members"
#     title: "Two members agree"
#     facts:
#       "chair-agrees": false
#       "coordinator-agrees": false
#       "members-agreeing": 2
#       "voting-members": 20
#     expect: {allow: false, because: ["agreed"]}
test_two_members if {
	answer := policy.decision with input as {"facts": {
		"chair-agrees": false,
		"coordinator-agrees": false,
		"members-agreeing": 2,
		"voting-members": 20,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"agreed"}
}

# What it allows in "The Chair agrees to wait", nothing these documents follow
# refuses outright in the standard it answers.
test_the_chair_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"chair-agrees": true,
		"coordinator-agrees": false,
		"members-agreeing": 0,
		"voting-members": 20,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Six of twenty voting members agree",
# nothing these documents follow refuses outright in the standard it answers.
test_members_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"chair-agrees": false,
		"coordinator-agrees": false,
		"members-agreeing": 6,
		"voting-members": 20,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["waiting-on-an-appeal"].decision`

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
