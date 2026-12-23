# The examples of A quorum of the members, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["a-quorum-of-the-members_test"]

import data.handbook["11th.garden"].policies["a-quorum-of-the-members"] as policy
import data.org.fairgarden.meetings.policies.quorum as standard
import rego.v1

# Example: Eight of twenty, four of them the Executive Body
# The number of full members present is 8 (40%), the number of full members is
# 20, and the number of the Executive Body present is 4.
# The answer should be yes.

# METADATA
# title: "Eight of twenty, four of them the Executive Body"
# custom:
#   example:
#     id: "eight-and-four"
#     title: "Eight of twenty, four of them the Executive Body"
#     facts:
#       "members-present": 8
#       "voting-members": 20
#       "executive-present": 4
#     expect: {allow: true}
test_eight_and_four if {
	answer := policy.decision with input as {"facts": {
		"members-present": 8,
		"voting-members": 20,
		"executive-present": 4,
	}}
	answer.allow == true
}

# Example: Six of twenty, which is 30% of them
# The number of full members present is 6 (30%), the number of full members is
# 20, and the number of the Executive Body present is 4.
# The answer should be yes.

# METADATA
# title: "Six of twenty, which is 30% of them"
# custom:
#   example:
#     id: "six-of-twenty"
#     title: "Six of twenty, which is 30% of them"
#     facts:
#       "members-present": 6
#       "voting-members": 20
#       "executive-present": 4
#     expect: {allow: true}
test_six_of_twenty if {
	answer := policy.decision with input as {"facts": {
		"members-present": 6,
		"voting-members": 20,
		"executive-present": 4,
	}}
	answer.allow == true
}

# Example: Five of twenty full members
# The number of full members present is 5 (25%), the number of full members is
# 20, and the number of the Executive Body present is 4.
# The answer should be no, because of (a).

# METADATA
# title: "Five of twenty full members"
# custom:
#   example:
#     id: "five-of-twenty"
#     title: "Five of twenty full members"
#     facts:
#       "members-present": 5
#       "voting-members": 20
#       "executive-present": 4
#     expect: {allow: false, because: ["thirty-percent"]}
test_five_of_twenty if {
	answer := policy.decision with input as {"facts": {
		"members-present": 5,
		"voting-members": 20,
		"executive-present": 4,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"thirty-percent"}
}

# Example: Only three of the Executive Body
# The number of full members present is 8 (40%), the number of full members is
# 20, and the number of the Executive Body present is 3.
# The answer should be no, because of (b).

# METADATA
# title: "Only three of the Executive Body"
# custom:
#   example:
#     id: "three-executive"
#     title: "Only three of the Executive Body"
#     facts:
#       "members-present": 8
#       "voting-members": 20
#       "executive-present": 3
#     expect: {allow: false, because: ["four-executive"]}
test_three_executive if {
	answer := policy.decision with input as {"facts": {
		"members-present": 8,
		"voting-members": 20,
		"executive-present": 3,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"four-executive"}
}

# What it allows in "Eight of twenty, four of them the Executive Body",
# nothing these documents follow refuses outright in the standard it answers.
test_eight_and_four_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"members-present": 8,
		"voting-members": 20,
		"executive-present": 4,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Six of twenty, which is 30% of them",
# nothing these documents follow refuses outright in the standard it answers.
test_six_of_twenty_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"members-present": 6,
		"voting-members": 20,
		"executive-present": 4,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["a-quorum-of-the-members"].decision`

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
