# The examples of Giving up a plot, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["giving-up-a-plot_test"]

import data.handbook["11th.garden"].policies["giving-up-a-plot"] as policy
import data.org.fairgarden.operations.policies["resource-return"] as standard
import rego.v1

# Example: Moving away, and signed the letter
# They signed a letter giving it up.
# The answer should be yes.

# METADATA
# title: "Moving away, and signed the letter"
# custom:
#   example:
#     id: "signed"
#     title: "Moving away, and signed the letter"
#     facts: {"signed-a-letter": true}
#     expect: {allow: true}
test_signed if {
	answer := policy.decision with input as {"facts": {"signed-a-letter": true}}
	answer.allow == true
}

# Example: Said so at a meeting, nothing signed
# They have not signed a letter.
# The answer should be no.

# METADATA
# title: "Said so at a meeting, nothing signed"
# custom:
#   example:
#     id: "just-said-so"
#     title: "Said so at a meeting, nothing signed"
#     facts: {"signed-a-letter": false}
#     expect: {allow: false, because: ["letter"]}
test_just_said_so if {
	answer := policy.decision with input as {"facts": {"signed-a-letter": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"letter"}
}

# What it allows in "Moving away, and signed the letter",
# nothing these documents follow refuses outright in the standard it answers.
test_signed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"signed-a-letter": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["giving-up-a-plot"].decision`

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
