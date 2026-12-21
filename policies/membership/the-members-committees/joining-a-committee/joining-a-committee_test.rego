# The examples of Joining a committee, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook["11th.garden"].tests["joining-a-committee_test"]

import data.handbook["11th.garden"].policies["joining-a-committee"] as policy
import data.org.fairgarden.membership.policies["committee-membership"] as standard
import rego.v1

# Example: Came to the Beautification Committee’s June meeting
# They came to one of the committee’s meetings.
# The answer should be yes.

# METADATA
# title: "Came to the Beautification Committee’s June meeting"
# custom:
#   example:
#     id: "came"
#     title: "Came to the Beautification Committee’s June meeting"
#     facts: {"attended-a-committee-meeting": true}
#     expect: {allow: true}
test_came if {
	answer := policy.decision with input as {"facts": {"attended-a-committee-meeting": true}}
	answer.allow == true
}

# Example: Signed up online, never came
# They have not come to one of its meetings.
# The answer should be no.

# METADATA
# title: "Signed up online, never came"
# custom:
#   example:
#     id: "never-came"
#     title: "Signed up online, never came"
#     facts: {"attended-a-committee-meeting": false}
#     expect: {allow: false, because: ["came"]}
test_never_came if {
	answer := policy.decision with input as {"facts": {"attended-a-committee-meeting": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"came"}
}

# What it allows in "Came to the Beautification Committee’s June meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_came_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"attended-a-committee-meeting": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["joining-a-committee"].decision`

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
