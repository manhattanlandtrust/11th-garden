# The examples of When the Chair votes, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["when-the-chair-votes_test"]

import data.handbook["11th.garden"].policies["when-the-chair-votes"] as policy
import data.org.fairgarden.meetings.policies["chair-votes"] as standard
import rego.v1

# Example: Six for and six against
# The vote is tied.
# The answer should be yes.

# METADATA
# title: "Six for and six against"
# custom:
#   example:
#     id: "six-and-six"
#     title: "Six for and six against"
#     facts: {tied: true}
#     expect: {allow: true}
test_six_and_six if {
	answer := policy.decision with input as {"facts": {"tied": true}}
	answer.allow == true
}

# Example: Eight for and three against
# The vote is not tied.
# The answer should be no.

# METADATA
# title: "Eight for and three against"
# custom:
#   example:
#     id: "not-tied"
#     title: "Eight for and three against"
#     facts: {tied: false}
#     expect: {allow: false, because: ["tie"]}
test_not_tied if {
	answer := policy.decision with input as {"facts": {"tied": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"tie"}
}

# What it allows in "Six for and six against", nothing these documents follow
# refuses outright in the standard it answers.
test_six_and_six_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"tied": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["when-the-chair-votes"].decision`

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
