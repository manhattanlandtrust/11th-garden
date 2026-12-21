# The examples of The general meetings, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["the-general-meetings_test"]

import data.handbook["11th.garden"].policies["the-general-meetings"] as policy
import data.org.fairgarden.meetings.policies["regular-meetings"] as standard
import rego.v1

# Example: The second Monday in May, posted
# It is from March through October, it is the second Monday of the month,
# it is not the Sunday after one, and notice was posted on the bulletin board.
# The answer should be yes.

# METADATA
# title: "The second Monday in May, posted"
# custom:
#   example:
#     id: "may-meeting"
#     title: "The second Monday in May, posted"
#     facts:
#       "in-season": true
#       "on-the-set-day": true
#       "on-the-fallback-day": false
#       "notice-posted": true
#     expect: {allow: true}
test_may_meeting if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": true,
		"on-the-fallback-day": false,
		"notice-posted": true,
	}}
	answer.allow == true
}

# Example: A meeting in December
# It is from November through February, it is the second Monday of the month,
# it is not the Sunday after one, and notice was posted on the bulletin board.
# The answer should be no, because of (a).

# METADATA
# title: "A meeting in December"
# custom:
#   example:
#     id: "december"
#     title: "A meeting in December"
#     facts:
#       "in-season": false
#       "on-the-set-day": true
#       "on-the-fallback-day": false
#       "notice-posted": true
#     expect: {allow: false, because: ["in-season"]}
test_december if {
	answer := policy.decision with input as {"facts": {
		"in-season": false,
		"on-the-set-day": true,
		"on-the-fallback-day": false,
		"notice-posted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-season"}
}

# Example: Moved to the Sunday after a holiday Monday
# It is from March through October, it is not the second Monday,
# it is the Sunday after an inconvenient second Monday,
# and notice was posted on the bulletin board.
# The answer should be yes.

# METADATA
# title: "Moved to the Sunday after a holiday Monday"
# custom:
#   example:
#     id: "columbus-day"
#     title: "Moved to the Sunday after a holiday Monday"
#     facts:
#       "in-season": true
#       "on-the-set-day": false
#       "on-the-fallback-day": true
#       "notice-posted": true
#     expect: {allow: true}
test_columbus_day if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": false,
		"on-the-fallback-day": true,
		"notice-posted": true,
	}}
	answer.allow == true
}

# Example: On a Wednesday
# It is from March through October, it is not the second Monday,
# it is not the Sunday after one, and notice was posted on the bulletin board.
# The answer should be no, because of (b).

# METADATA
# title: "On a Wednesday"
# custom:
#   example:
#     id: "a-wednesday"
#     title: "On a Wednesday"
#     facts:
#       "in-season": true
#       "on-the-set-day": false
#       "on-the-fallback-day": false
#       "notice-posted": true
#     expect: {allow: false, because: ["on-the-set-day"]}
test_a_wednesday if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": false,
		"on-the-fallback-day": false,
		"notice-posted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"on-the-set-day"}
}

# Example: Nobody posted the notice
# It is from March through October, it is the second Monday of the month,
# it is not the Sunday after one, and no notice was posted.
# The answer should be no, because of (c).

# METADATA
# title: "Nobody posted the notice"
# custom:
#   example:
#     id: "unannounced"
#     title: "Nobody posted the notice"
#     facts:
#       "in-season": true
#       "on-the-set-day": true
#       "on-the-fallback-day": false
#       "notice-posted": false
#     expect: {allow: false, because: ["posted"]}
test_unannounced if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": true,
		"on-the-fallback-day": false,
		"notice-posted": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"posted"}
}

# What it allows in "The second Monday in May, posted",
# nothing these documents follow refuses outright in the standard it answers.
test_may_meeting_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": true,
		"on-the-fallback-day": false,
		"notice-posted": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Moved to the Sunday after a holiday Monday",
# nothing these documents follow refuses outright in the standard it answers.
test_columbus_day_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-season": true,
		"on-the-set-day": false,
		"on-the-fallback-day": true,
		"notice-posted": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["the-general-meetings"].decision`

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
