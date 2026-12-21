# The examples of Locking up, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook["11th.garden"].tests["locking-up_test"]

import data.handbook["11th.garden"].policies["locking-up"] as policy
import data.org.fairgarden.operations.policies["locking-up"] as standard
import rego.v1

# Example: Everything put away, gate locked
# They locked the gate and they secured the garden property.
# The answer should be yes.

# METADATA
# title: "Everything put away, gate locked"
# custom:
#   example:
#     id: "locked"
#     title: "Everything put away, gate locked"
#     facts: {"gate-locked": true, "property-secured": true}
#     expect: {allow: true}
test_locked if {
	answer := policy.decision with input as {"facts": {"gate-locked": true, "property-secured": true}}
	answer.allow == true
}

# Example: The gate left open overnight
# They left the gate unlocked and they secured the garden property.
# The answer should be no.

# METADATA
# title: "The gate left open overnight"
# custom:
#   example:
#     id: "open-gate"
#     title: "The gate left open overnight"
#     facts: {"gate-locked": false, "property-secured": true}
#     expect: {allow: false, because: ["locked"]}
test_open_gate if {
	answer := policy.decision with input as {"facts": {"gate-locked": false, "property-secured": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"locked"}
}

# What it allows in "Everything put away, gate locked",
# nothing these documents follow refuses outright in the standard it answers.
test_locked_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"gate-locked": true,
		"property-secured": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["locking-up"].decision`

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
