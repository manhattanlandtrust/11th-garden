# The examples of Planting in community areas, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["planting-in-community-areas_test"]

import data.handbook["11th.garden"].policies["planting-in-community-areas"] as policy
import data.org.fairgarden.operations.policies["planting-approval"] as standard
import rego.v1

# Example: A pollinator patch the full members approved
# The full members approved it.
# The answer should be yes.

# METADATA
# title: "A pollinator patch the full members approved"
# custom:
#   example:
#     id: "approved"
#     title: "A pollinator patch the full members approved"
#     facts: {"planting-approved": true}
#     expect: {allow: true}
test_approved if {
	answer := policy.decision with input as {"facts": {"planting-approved": true}}
	answer.allow == true
}

# Example: Bulbs planted by the bench, unasked
# The full members have not approved it.
# The answer should be no.

# METADATA
# title: "Bulbs planted by the bench, unasked"
# custom:
#   example:
#     id: "unasked"
#     title: "Bulbs planted by the bench, unasked"
#     facts: {"planting-approved": false}
#     expect: {allow: false, because: ["approved"]}
test_unasked if {
	answer := policy.decision with input as {"facts": {"planting-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "A pollinator patch the full members approved",
# nothing these documents follow refuses outright in the standard it answers.
test_approved_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"planting-approved": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["planting-in-community-areas"].decision`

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
