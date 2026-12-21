# The examples of Using the hydrant, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["using-the-hydrant_test"]

import data.handbook["11th.garden"].policies["using-the-hydrant"] as policy
import data.org.fairgarden.operations.policies["water-use"] as standard
import rego.v1

# Example: A July morning, permit in hand
# This year’s permit is in effect, it is from April 1 to October 31,
# and the hour, on a 24-hour clock is 10.
# The answer should be yes.

# METADATA
# title: "A July morning, permit in hand"
# custom:
#   example:
#     id: "july"
#     title: "A July morning, permit in hand"
#     facts: {"permit-in-effect": true, "in-season": true, hour: 10}
#     expect: {allow: true}
test_july if {
	answer := policy.decision with input as {"facts": {"permit-in-effect": true, "in-season": true, "hour": 10}}
	answer.allow == true
}

# Example: Last year’s permit
# There is no permit this year, it is from April 1 to October 31, and the hour,
# on a 24-hour clock is 10.
# The answer should be no, because of (a).

# METADATA
# title: "Last year’s permit"
# custom:
#   example:
#     id: "expired"
#     title: "Last year’s permit"
#     facts: {"permit-in-effect": false, "in-season": true, hour: 10}
#     expect: {allow: false, because: ["permit"]}
test_expired if {
	answer := policy.decision with input as {"facts": {"permit-in-effect": false, "in-season": true, "hour": 10}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"permit"}
}

# Example: In November
# This year’s permit is in effect, it is from November to March, and the hour,
# on a 24-hour clock is 10.
# The answer should be no, because of (b).

# METADATA
# title: "In November"
# custom:
#   example:
#     id: "november"
#     title: "In November"
#     facts: {"permit-in-effect": true, "in-season": false, hour: 10}
#     expect: {allow: false, because: ["season"]}
test_november if {
	answer := policy.decision with input as {"facts": {"permit-in-effect": true, "in-season": false, "hour": 10}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"season"}
}

# What it allows in "A July morning, permit in hand",
# nothing these documents follow refuses outright in the standard it answers.
test_july_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"permit-in-effect": true,
		"in-season": true,
		"hour": 10,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["using-the-hydrant"].decision`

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
