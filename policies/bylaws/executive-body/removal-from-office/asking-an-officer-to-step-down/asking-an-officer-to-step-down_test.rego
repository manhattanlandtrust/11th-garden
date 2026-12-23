# The examples of Asking an officer to step down, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["asking-an-officer-to-step-down_test"]

import data.handbook["11th.garden"].policies["asking-an-officer-to-step-down"] as policy
import data.org.fairgarden.membership.policies["officer-absence"] as standard
import rego.v1

# Example: Missed June, July and August, and told by email
# The number of meetings in a row the officer missed is 3
# and the officer was told by letter or email.
# The answer should be yes.

# METADATA
# title: "Missed June, July and August, and told by email"
# custom:
#   example:
#     id: "gone-all-summer"
#     title: "Missed June, July and August, and told by email"
#     facts: {"meetings-missed-in-a-row": 3, "told-in-writing": true}
#     expect: {allow: true}
test_gone_all_summer if {
	answer := policy.decision with input as {"facts": {"meetings-missed-in-a-row": 3, "told-in-writing": true}}
	answer.allow == true
}

# Example: Missed two in a row
# The number of meetings in a row the officer missed is 2
# and the officer was told by letter or email.
# The answer should be no, because of (a).

# METADATA
# title: "Missed two in a row"
# custom:
#   example:
#     id: "two-missed"
#     title: "Missed two in a row"
#     facts: {"meetings-missed-in-a-row": 2, "told-in-writing": true}
#     expect: {allow: false, because: ["three-missed"]}
test_two_missed if {
	answer := policy.decision with input as {"facts": {"meetings-missed-in-a-row": 2, "told-in-writing": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three-missed"}
}

# Example: Never told
# The number of meetings in a row the officer missed is 3
# and the officer was not told.
# The answer should be no, because of (b).

# METADATA
# title: "Never told"
# custom:
#   example:
#     id: "not-told"
#     title: "Never told"
#     facts: {"meetings-missed-in-a-row": 3, "told-in-writing": false}
#     expect: {allow: false, because: ["told"]}
test_not_told if {
	answer := policy.decision with input as {"facts": {"meetings-missed-in-a-row": 3, "told-in-writing": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"told"}
}

# What it allows in "Missed June, July and August, and told by email",
# nothing these documents follow refuses outright in the standard it answers.
test_gone_all_summer_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"meetings-missed-in-a-row": 3,
		"told-in-writing": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["asking-an-officer-to-step-down"].decision`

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
