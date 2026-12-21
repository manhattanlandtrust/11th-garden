# The examples of Deciding at a meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["deciding-at-a-meeting_test"]

import data.handbook["11th.garden"].policies["deciding-at-a-meeting"] as policy
import data.org.fairgarden.meetings.policies.deciding as standard
import rego.v1

# Example: Eight of twelve, with a quorum
# A quorum is present, the number of votes for it is 8 (66.7%),
# and the number of votes cast is 12.
# The answer should be yes.

# METADATA
# title: "Eight of twelve, with a quorum"
# custom:
#   example:
#     id: "eight-of-twelve"
#     title: "Eight of twelve, with a quorum"
#     facts: {"quorum-present": true, "votes-for": 8, "votes-cast": 12}
#     expect: {allow: true}
test_eight_of_twelve if {
	answer := policy.decision with input as {"facts": {"quorum-present": true, "votes-for": 8, "votes-cast": 12}}
	answer.allow == true
}

# Example: Five members on a rainy night
# There is no quorum, the number of votes for it is 8 (66.7%),
# and the number of votes cast is 12.
# The answer should be no, because of (a).

# METADATA
# title: "Five members on a rainy night"
# custom:
#   example:
#     id: "too-few"
#     title: "Five members on a rainy night"
#     facts: {"quorum-present": false, "votes-for": 8, "votes-cast": 12}
#     expect: {allow: false, because: ["quorum"]}
test_too_few if {
	answer := policy.decision with input as {"facts": {"quorum-present": false, "votes-for": 8, "votes-cast": 12}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quorum"}
}

# Example: Six for and six against
# A quorum is present, the number of votes for it is 6 (50%),
# and the number of votes cast is 12.
# The answer should be no, because of (b).

# METADATA
# title: "Six for and six against"
# custom:
#   example:
#     id: "tied"
#     title: "Six for and six against"
#     facts: {"quorum-present": true, "votes-for": 6, "votes-cast": 12}
#     expect: {allow: false, because: ["majority"]}
test_tied if {
	answer := policy.decision with input as {"facts": {"quorum-present": true, "votes-for": 6, "votes-cast": 12}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "Eight of twelve, with a quorum",
# nothing these documents follow refuses outright in the standard it answers.
test_eight_of_twelve_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"quorum-present": true,
		"votes-for": 8,
		"votes-cast": 12,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["deciding-at-a-meeting"].decision`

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
