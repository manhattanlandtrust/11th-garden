# The examples of Becoming a Sprout, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["becoming-a-sprout_test"]

import data.handbook["11th.garden"].policies["becoming-a-sprout"] as policy
import data.org.fairgarden.membership.policies.joining as standard
import rego.v1

# Example: Came in April, applied three weeks before May’s meeting
# They came to a monthly meeting, the time between applying
# and the meeting is 21 days, and they agreed on the application to the
# meetings, the opening, and the rules.
# The answer should be yes.

# METADATA
# title: "Came in April, applied three weeks before May’s meeting"
# custom:
#   example:
#     id: "applied-early"
#     title: "Came in April, applied three weeks before May’s meeting"
#     facts:
#       "came-to-a-meeting": true
#       "days-before-meeting": 21
#       "form-completed": true
#     expect: {allow: true}
test_applied_early if {
	answer := policy.decision with input as {"facts": {
		"came-to-a-meeting": true,
		"days-before-meeting": 21,
		"form-completed": true,
	}}
	answer.allow == true
}

# Example: Applied two weeks before May’s meeting
# They came to a monthly meeting, the time between applying
# and the meeting is 14 days, and they agreed on the application to the
# meetings, the opening, and the rules.
# The answer should be yes.

# METADATA
# title: "Applied two weeks before May’s meeting"
# custom:
#   example:
#     id: "two-weeks-before"
#     title: "Applied two weeks before May’s meeting"
#     facts:
#       "came-to-a-meeting": true
#       "days-before-meeting": 14
#       "form-completed": true
#     expect: {allow: true}
test_two_weeks_before if {
	answer := policy.decision with input as {"facts": {
		"came-to-a-meeting": true,
		"days-before-meeting": 14,
		"form-completed": true,
	}}
	answer.allow == true
}

# Example: Applied online, never came
# They have not come to a meeting, the time between applying
# and the meeting is 14 days, and they agreed on the application to the
# meetings, the opening, and the rules.
# The answer should be no, because of (a).

# METADATA
# title: "Applied online, never came"
# custom:
#   example:
#     id: "never-came"
#     title: "Applied online, never came"
#     facts:
#       "came-to-a-meeting": false
#       "days-before-meeting": 14
#       "form-completed": true
#     expect: {allow: false, because: ["came"]}
test_never_came if {
	answer := policy.decision with input as {"facts": {
		"came-to-a-meeting": false,
		"days-before-meeting": 14,
		"form-completed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"came"}
}

# Example: Applied the night before
# They came to a monthly meeting, the time between applying
# and the meeting is 1 day, and they agreed on the application to the meetings,
# the opening, and the rules.
# The answer should be no, because of (b).

# METADATA
# title: "Applied the night before"
# custom:
#   example:
#     id: "the-night-before"
#     title: "Applied the night before"
#     facts:
#       "came-to-a-meeting": true
#       "days-before-meeting": 1
#       "form-completed": true
#     expect: {allow: false, because: ["in-time"]}
test_the_night_before if {
	answer := policy.decision with input as {"facts": {
		"came-to-a-meeting": true,
		"days-before-meeting": 1,
		"form-completed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-time"}
}

# Example: Will not open the garden
# They came to a monthly meeting, the time between applying
# and the meeting is 14 days, and they did not agree to them.
# The answer should be no, because of (c).

# METADATA
# title: "Will not open the garden"
# custom:
#   example:
#     id: "no-opening"
#     title: "Will not open the garden"
#     facts:
#       "came-to-a-meeting": true
#       "days-before-meeting": 14
#       "form-completed": false
#     expect: {allow: false, because: ["agreed"]}
test_no_opening if {
	answer := policy.decision with input as {"facts": {
		"came-to-a-meeting": true,
		"days-before-meeting": 14,
		"form-completed": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"agreed"}
}

# What it allows in "Came in April, applied three weeks before May’s meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_applied_early_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"came-to-a-meeting": true,
		"days-before-meeting": 21,
		"form-completed": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Applied two weeks before May’s meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_two_weeks_before_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"came-to-a-meeting": true,
		"days-before-meeting": 14,
		"form-completed": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["becoming-a-sprout"].decision`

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
