# The examples of Signing a check, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["signing-a-check_test"]

import data.handbook["11th.garden"].policies["signing-a-check"] as policy
import data.org.fairgarden.finances.policies["check-signing"] as standard
import rego.v1

# Example: The Treasurer and both co-signers
# The number of designated co-signers who signed with the Treasurer is 2.
# The answer should be yes.

# METADATA
# title: "The Treasurer and both co-signers"
# custom:
#   example:
#     id: "three-signatures"
#     title: "The Treasurer and both co-signers"
#     facts: {"authorized-signatures": 2}
#     expect: {allow: true}
test_three_signatures if {
	answer := policy.decision with input as {"facts": {"authorized-signatures": 2}}
	answer.allow == true
}

# Example: Signed by the Treasurer and one other
# The number of designated co-signers who signed with the Treasurer is 1.
# The answer should be no.

# METADATA
# title: "Signed by the Treasurer and one other"
# custom:
#   example:
#     id: "one-signature"
#     title: "Signed by the Treasurer and one other"
#     facts: {"authorized-signatures": 1}
#     expect: {allow: false, because: ["co-signed"]}
test_one_signature if {
	answer := policy.decision with input as {"facts": {"authorized-signatures": 1}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"co-signed"}
}

# What it allows in "The Treasurer and both co-signers",
# nothing these documents follow refuses outright in the standard it answers.
test_three_signatures_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"authorized-signatures": 2}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["signing-a-check"].decision`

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
