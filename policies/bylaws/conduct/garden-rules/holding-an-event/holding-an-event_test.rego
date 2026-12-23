# The examples of Holding an event, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["holding-an-event_test"]

import data.handbook["11th.garden"].policies["holding-an-event"] as policy
import data.org.fairgarden.events.policies["event-approval"] as standard
import rego.v1

# Example: The live music series, approved
# It is outside the normal running of the garden, the number of guests invited,
# by everyone, to the gathering is 25, and the Events Committee approved it.
# The answer should be yes.

# METADATA
# title: "The live music series, approved"
# custom:
#   example:
#     id: "music"
#     title: "The live music series, approved"
#     facts:
#       "regular-activity": false
#       "invited-guests": 25
#       "event-endorsed": true
#     expect: {allow: true}
test_music if {
	answer := policy.decision with input as {"facts": {
		"regular-activity": false,
		"invited-guests": 25,
		"event-endorsed": true,
	}}
	answer.allow == true
}

# Example: Three friends over during open hours
# It is part of the normal running of the garden, the number of guests invited,
# by everyone, to the gathering is 3, and the Events Committee has not
# approved it.
# The answer should be yes.

# METADATA
# title: "Three friends over during open hours"
# custom:
#   example:
#     id: "a-few-friends"
#     title: "Three friends over during open hours"
#     facts:
#       "regular-activity": true
#       "invited-guests": 3
#       "event-endorsed": false
#     expect: {allow: true}
test_a_few_friends if {
	answer := policy.decision with input as {"facts": {
		"regular-activity": true,
		"invited-guests": 3,
		"event-endorsed": false,
	}}
	answer.allow == true
}

# Example: Two members inviting five guests each
# It is part of the normal running of the garden, the number of guests invited,
# by everyone, to the gathering is 10, and the Events Committee has not
# approved it.
# The answer should be no.

# METADATA
# title: "Two members inviting five guests each"
# custom:
#   example:
#     id: "two-times-five"
#     title: "Two members inviting five guests each"
#     facts:
#       "regular-activity": true
#       "invited-guests": 10
#       "event-endorsed": false
#     expect: {allow: false, because: ["approved"]}
test_two_times_five if {
	answer := policy.decision with input as {"facts": {
		"regular-activity": true,
		"invited-guests": 10,
		"event-endorsed": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "The live music series, approved",
# nothing these documents follow refuses outright in the standard it answers.
test_music_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"regular-activity": false,
		"invited-guests": 25,
		"event-endorsed": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Three friends over during open hours",
# nothing these documents follow refuses outright in the standard it answers.
test_a_few_friends_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"regular-activity": true,
		"invited-guests": 3,
		"event-endorsed": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["holding-an-event"].decision`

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
