# The examples of Children in the garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["children-in-the-garden_test"]

import data.handbook["11th.garden"].policies["children-in-the-garden"] as policy
import data.org.fairgarden.operations.policies.children as standard
import rego.v1

# Example: A child planting with their father
# A parent or guardian is with them.
# The answer should be yes.

# METADATA
# title: "A child planting with their father"
# custom:
#   example:
#     id: "family"
#     title: "A child planting with their father"
#     facts: {"guardian-present": true}
#     expect: {allow: true}
test_family if {
	answer := policy.decision with input as {"facts": {"guardian-present": true}}
	answer.allow == true
}

# Example: A child dropped off alone
# No parent or guardian is with them.
# The answer should be no.

# METADATA
# title: "A child dropped off alone"
# custom:
#   example:
#     id: "alone"
#     title: "A child dropped off alone"
#     facts: {"guardian-present": false}
#     expect: {allow: false, because: ["with-a-grown-up"]}
test_alone if {
	answer := policy.decision with input as {"facts": {"guardian-present": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"with-a-grown-up"}
}

# What it allows in "A child planting with their father",
# nothing these documents follow refuses outright in the standard it answers.
test_family_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"guardian-present": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["children-in-the-garden"].decision`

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
