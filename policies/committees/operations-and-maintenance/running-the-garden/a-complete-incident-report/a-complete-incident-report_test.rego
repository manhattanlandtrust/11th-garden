# The examples of A complete incident report, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["a-complete-incident-report_test"]

import data.handbook["11th.garden"].policies["a-complete-incident-report"] as policy
import data.org.fairgarden.operations.policies["incident-reports"] as standard
import rego.v1

# Example: Every question answered
# It gives the reporter, the date, time and place, and who was involved,
# it says what happened, and who else saw it, and it says how it should
# be resolved.
# The answer should be yes.

# METADATA
# title: "Every question answered"
# custom:
#   example:
#     id: "filled-in"
#     title: "Every question answered"
#     facts:
#       "says-who-when-where": true
#       "says-what-happened": true
#       "says-resolution": true
#     expect: {allow: true}
test_filled_in if {
	answer := policy.decision with input as {"facts": {
		"says-who-when-where": true,
		"says-what-happened": true,
		"says-resolution": true,
	}}
	answer.allow == true
}

# Example: A note with no name or date
# It leaves out who, when or where, it says what happened, and who else saw it,
# and it says how it should be resolved.
# The answer should be no.

# METADATA
# title: "A note with no name or date"
# custom:
#   example:
#     id: "anonymous"
#     title: "A note with no name or date"
#     facts:
#       "says-who-when-where": false
#       "says-what-happened": true
#       "says-resolution": true
#     expect: {allow: false, because: ["everything"]}
test_anonymous if {
	answer := policy.decision with input as {"facts": {
		"says-who-when-where": false,
		"says-what-happened": true,
		"says-resolution": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"everything"}
}

# What it allows in "Every question answered", nothing these documents follow
# refuses outright in the standard it answers.
test_filled_in_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"says-who-when-where": true,
		"says-what-happened": true,
		"says-resolution": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["a-complete-incident-report"].decision`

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
