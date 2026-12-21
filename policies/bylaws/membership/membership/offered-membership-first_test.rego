# The examples of Who is offered membership first, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["offered-membership-first_test"]

import data.handbook["11th.garden"].policies["offered-membership-first"] as policy
import data.org.fairgarden.growth.policies["membership-priority"] as standard
import rego.v1

# Example: A neighbor with no garden of their own
# They belong to no other garden.
# The answer should be yes.

# METADATA
# title: "A neighbor with no garden of their own"
# custom:
#   example:
#     id: "first-garden"
#     title: "A neighbor with no garden of their own"
#     facts: {"member-elsewhere": false}
#     expect: {allow: true}
test_first_garden if {
	answer := policy.decision with input as {"facts": {"member-elsewhere": false}}
	answer.allow == true
}

# Example: A member of a garden on 12th Street
# They are a member of another garden.
# The answer should be no.

# METADATA
# title: "A member of a garden on 12th Street"
# custom:
#   example:
#     id: "has-a-garden"
#     title: "A member of a garden on 12th Street"
#     facts: {"member-elsewhere": true}
#     expect: {allow: false, because: ["no-other-garden"]}
test_has_a_garden if {
	answer := policy.decision with input as {"facts": {"member-elsewhere": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-other-garden"}
}

# What it allows in "A neighbor with no garden of their own",
# nothing these documents follow refuses outright in the standard it answers.
test_first_garden_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"member-elsewhere": false}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["offered-membership-first"].decision`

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
