# The examples of Keeping a plot, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["keeping-a-plot_test"]

import data.handbook["11th.garden"].policies["keeping-a-plot"] as policy
import data.org.fairgarden.operations.policies["resource-keeping"] as standard
import rego.v1

# Example: Tomatoes staked, beds weeded
# It is weeded, watered and fed, and its insects controlled,
# nobody has told them in writing, and the time since they were told is 0 days.
# The answer should be yes.

# METADATA
# title: "Tomatoes staked, beds weeded"
# custom:
#   example:
#     id: "tended"
#     title: "Tomatoes staked, beds weeded"
#     facts:
#       "kept-up": true
#       "notified-in-writing": false
#       "days-since-notice": 0
#     expect: {allow: true}
test_tended if {
	answer := policy.decision with input as {"facts": {
		"kept-up": true,
		"notified-in-writing": false,
		"days-since-notice": 0,
	}}
	answer.allow == true
}

# Example: Weedy, and told yesterday
# It is neglected, they were told in writing that it is neglected,
# and the time since they were told is 1 day.
# The answer should be yes.

# METADATA
# title: "Weedy, and told yesterday"
# custom:
#   example:
#     id: "told-yesterday"
#     title: "Weedy, and told yesterday"
#     facts:
#       "kept-up": false
#       "notified-in-writing": true
#       "days-since-notice": 1
#     expect: {allow: true}
test_told_yesterday if {
	answer := policy.decision with input as {"facts": {
		"kept-up": false,
		"notified-in-writing": true,
		"days-since-notice": 1,
	}}
	answer.allow == true
}

# Example: Still weedy ten days after the letter
# It is neglected, they were told in writing that it is neglected,
# and the time since they were told is 10 days.
# The answer should be no.

# METADATA
# title: "Still weedy ten days after the letter"
# custom:
#   example:
#     id: "ten-days"
#     title: "Still weedy ten days after the letter"
#     facts:
#       "kept-up": false
#       "notified-in-writing": true
#       "days-since-notice": 10
#     expect: {allow: false, because: ["kept-up"]}
test_ten_days if {
	answer := policy.decision with input as {"facts": {
		"kept-up": false,
		"notified-in-writing": true,
		"days-since-notice": 10,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept-up"}
}

# Example: Still weedy twelve days after the letter
# It is neglected, they were told in writing that it is neglected,
# and the time since they were told is 12 days.
# The answer should be no.

# METADATA
# title: "Still weedy twelve days after the letter"
# custom:
#   example:
#     id: "twelve-days"
#     title: "Still weedy twelve days after the letter"
#     facts:
#       "kept-up": false
#       "notified-in-writing": true
#       "days-since-notice": 12
#     expect: {allow: false, because: ["kept-up"]}
test_twelve_days if {
	answer := policy.decision with input as {"facts": {
		"kept-up": false,
		"notified-in-writing": true,
		"days-since-notice": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept-up"}
}

# What it allows in "Tomatoes staked, beds weeded",
# nothing these documents follow refuses outright in the standard it answers.
test_tended_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"kept-up": true,
		"notified-in-writing": false,
		"days-since-notice": 0,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Weedy, and told yesterday", nothing these documents follow
# refuses outright in the standard it answers.
test_told_yesterday_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"kept-up": false,
		"notified-in-writing": true,
		"days-since-notice": 1,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["keeping-a-plot"].decision`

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
