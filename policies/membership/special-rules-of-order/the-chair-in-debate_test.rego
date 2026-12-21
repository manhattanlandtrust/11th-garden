# The examples of The Chair in debate, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook["11th.garden"].tests["the-chair-in-debate_test"]

import data.handbook["11th.garden"].policies["the-chair-in-debate"] as policy
import data.org.fairgarden.meetings.policies["chair-in-debate"] as standard
import rego.v1

# Example: The Chair speaks for the compost motion
# Nobody asked for a temporary chair.
# The answer should be yes.

# METADATA
# title: "The Chair speaks for the compost motion"
# custom:
#   example:
#     id: "speaking"
#     title: "The Chair speaks for the compost motion"
#     facts: {"temporary-chair-asked": false}
#     expect: {allow: true}
test_speaking if {
	answer := policy.decision with input as {"facts": {"temporary-chair-asked": false}}
	answer.allow == true
}

# Example: A member asks for a temporary chair
# A point of order asked for a temporary chair for the motion.
# The answer should be no.

# METADATA
# title: "A member asks for a temporary chair"
# custom:
#   example:
#     id: "temporary"
#     title: "A member asks for a temporary chair"
#     facts: {"temporary-chair-asked": true}
#     expect: {allow: false, because: ["no-point-of-order"]}
test_temporary if {
	answer := policy.decision with input as {"facts": {"temporary-chair-asked": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-point-of-order"}
}

# What it allows in "The Chair speaks for the compost motion",
# nothing these documents follow refuses outright in the standard it answers.
test_speaking_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"temporary-chair-asked": false}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["the-chair-in-debate"].decision`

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
