# The examples of Within the garden’s mission, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["within-the-mission_test"]

import data.handbook["11th.garden"].policies["within-the-mission"] as policy
import data.org.fairgarden.procedure.policies.mission as standard
import rego.v1

# Example: A planting workday with the neighbors
# What it is for is members of the community meeting,
# learning and growing together through gardening.
# The answer should be yes.

# METADATA
# title: "A planting workday with the neighbors"
# custom:
#   example:
#     id: "a-workday"
#     title: "A planting workday with the neighbors"
#     facts: {purpose: "gardening-together"}
#     expect: {allow: true}
test_a_workday if {
	answer := policy.decision with input as {"facts": {"purpose": "gardening-together"}}
	answer.allow == true
}

# Example: A private party for a member’s friends
# What it is for is something else.
# The answer should be no.

# METADATA
# title: "A private party for a member’s friends"
# custom:
#   example:
#     id: "a-private-party"
#     title: "A private party for a member’s friends"
#     facts: {purpose: "other"}
#     expect: {allow: false, because: ["gardening-together"]}
test_a_private_party if {
	answer := policy.decision with input as {"facts": {"purpose": "other"}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"gardening-together"}
}

# What it allows in "A planting workday with the neighbors",
# nothing these documents follow refuses outright in the standard it answers.
test_a_workday_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"purpose": "gardening-together"}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["within-the-mission"].decision`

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
