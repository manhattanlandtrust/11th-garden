# The examples of The garden’s hours, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["the-gardens-hours_test"]

import data.handbook["11th.garden"].policies["the-gardens-hours"] as policy
import data.org.fairgarden.operations.policies["hours-of-use"] as standard
import rego.v1

# Example: A visitor on a Sunday afternoon
# It is quiet, and they are in the front half, it is Sunday to Thursday,
# the hour, on a 24-hour clock is 17, and they are a member of the public.
# The answer should be yes.

# METADATA
# title: "A visitor on a Sunday afternoon"
# custom:
#   example:
#     id: "afternoon"
#     title: "A visitor on a Sunday afternoon"
#     facts:
#       "making-noise": false
#       "weekend-night": false
#       hour: 17
#       "is-member": false
#     expect: {allow: true}
test_afternoon if {
	answer := policy.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": false,
		"hour": 17,
		"is-member": false,
	}}
	answer.allow == true
}

# Example: The radio on at 6 pm on a Tuesday
# Music or a radio is on, or they are in the back half of the garden,
# it is Sunday to Thursday, the hour, on a 24-hour clock is 18,
# and they are a member of the public.
# The answer should be yes.

# METADATA
# title: "The radio on at 6 pm on a Tuesday"
# custom:
#   example:
#     id: "radio-at-six"
#     title: "The radio on at 6 pm on a Tuesday"
#     facts:
#       "making-noise": true
#       "weekend-night": false
#       hour: 18
#       "is-member": false
#     expect: {allow: true}
test_radio_at_six if {
	answer := policy.decision with input as {"facts": {
		"making-noise": true,
		"weekend-night": false,
		"hour": 18,
		"is-member": false,
	}}
	answer.allow == true
}

# Example: The radio on at 7:30 pm on a Tuesday
# Music or a radio is on, or they are in the back half of the garden,
# it is Sunday to Thursday, the hour, on a 24-hour clock is 19.5,
# and they are a member of the public.
# The answer should be no, because of (a).

# METADATA
# title: "The radio on at 7:30 pm on a Tuesday"
# custom:
#   example:
#     id: "radio-at-half-seven"
#     title: "The radio on at 7:30 pm on a Tuesday"
#     facts:
#       "making-noise": true
#       "weekend-night": false
#       hour: 19.5
#       "is-member": false
#     expect: {allow: false, because: ["quiet"]}
test_radio_at_half_seven if {
	answer := policy.decision with input as {"facts": {
		"making-noise": true,
		"weekend-night": false,
		"hour": 19.5,
		"is-member": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quiet"}
}

# Example: A band at 8:30 pm on a Saturday
# Music or a radio is on, or they are in the back half of the garden,
# it is a Friday or a Saturday, the hour, on a 24-hour clock is 20.5,
# and they are a member of the public.
# The answer should be no, because of (b).

# METADATA
# title: "A band at 8:30 pm on a Saturday"
# custom:
#   example:
#     id: "band-at-half-eight"
#     title: "A band at 8:30 pm on a Saturday"
#     facts:
#       "making-noise": true
#       "weekend-night": true
#       hour: 20.5
#       "is-member": false
#     expect: {allow: false, because: ["quiet-weekend"]}
test_band_at_half_eight if {
	answer := policy.decision with input as {"facts": {
		"making-noise": true,
		"weekend-night": true,
		"hour": 20.5,
		"is-member": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quiet-weekend"}
}

# Example: A member watering at 8:30 pm on a Wednesday
# It is quiet, and they are in the front half, it is Sunday to Thursday,
# the hour, on a 24-hour clock is 20.5, and they are a member.
# The answer should be yes.

# METADATA
# title: "A member watering at 8:30 pm on a Wednesday"
# custom:
#   example:
#     id: "member-at-half-eight"
#     title: "A member watering at 8:30 pm on a Wednesday"
#     facts:
#       "making-noise": false
#       "weekend-night": false
#       hour: 20.5
#       "is-member": true
#     expect: {allow: true}
test_member_at_half_eight if {
	answer := policy.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": false,
		"hour": 20.5,
		"is-member": true,
	}}
	answer.allow == true
}

# Example: A visitor at 8:30 pm on a Wednesday
# It is quiet, and they are in the front half, it is Sunday to Thursday,
# the hour, on a 24-hour clock is 20.5, and they are a member of the public.
# The answer should be no, because of (c).

# METADATA
# title: "A visitor at 8:30 pm on a Wednesday"
# custom:
#   example:
#     id: "visitor-at-half-eight"
#     title: "A visitor at 8:30 pm on a Wednesday"
#     facts:
#       "making-noise": false
#       "weekend-night": false
#       hour: 20.5
#       "is-member": false
#     expect: {allow: false, because: ["public"]}
test_visitor_at_half_eight if {
	answer := policy.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": false,
		"hour": 20.5,
		"is-member": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"public"}
}

# Example: A visitor at 9:30 pm on a Friday
# It is quiet, and they are in the front half, it is a Friday or a Saturday,
# the hour, on a 24-hour clock is 21.5, and they are a member of the public.
# The answer should be no, because of (d).

# METADATA
# title: "A visitor at 9:30 pm on a Friday"
# custom:
#   example:
#     id: "visitor-at-half-nine"
#     title: "A visitor at 9:30 pm on a Friday"
#     facts:
#       "making-noise": false
#       "weekend-night": true
#       hour: 21.5
#       "is-member": false
#     expect: {allow: false, because: ["public-weekend"]}
test_visitor_at_half_nine if {
	answer := policy.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": true,
		"hour": 21.5,
		"is-member": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"public-weekend"}
}

# Example: A member still there at 9:30 pm on a Monday
# It is quiet, and they are in the front half, it is Sunday to Thursday,
# the hour, on a 24-hour clock is 21.5, and they are a member.
# The answer should be no, because of (e).

# METADATA
# title: "A member still there at 9:30 pm on a Monday"
# custom:
#   example:
#     id: "member-at-half-nine"
#     title: "A member still there at 9:30 pm on a Monday"
#     facts:
#       "making-noise": false
#       "weekend-night": false
#       hour: 21.5
#       "is-member": true
#     expect: {allow: false, because: ["empty"]}
test_member_at_half_nine if {
	answer := policy.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": false,
		"hour": 21.5,
		"is-member": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"empty"}
}

# Example: A member still there at 10:30 pm on a Saturday
# It is quiet, and they are in the front half, it is a Friday or a Saturday,
# the hour, on a 24-hour clock is 22.5, and they are a member.
# The answer should be no, because of (f).

# METADATA
# title: "A member still there at 10:30 pm on a Saturday"
# custom:
#   example:
#     id: "member-at-half-ten"
#     title: "A member still there at 10:30 pm on a Saturday"
#     facts:
#       "making-noise": false
#       "weekend-night": true
#       hour: 22.5
#       "is-member": true
#     expect: {allow: false, because: ["empty-weekend"]}
test_member_at_half_ten if {
	answer := policy.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": true,
		"hour": 22.5,
		"is-member": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"empty-weekend"}
}

# Example: A member there at 2 am
# It is quiet, and they are in the front half, it is Sunday to Thursday,
# the hour, on a 24-hour clock is 2, and they are a member.
# The answer should be no, because of (g).

# METADATA
# title: "A member there at 2 am"
# custom:
#   example:
#     id: "member-at-two"
#     title: "A member there at 2 am"
#     facts:
#       "making-noise": false
#       "weekend-night": false
#       hour: 2
#       "is-member": true
#     expect: {allow: false, because: ["morning"]}
test_member_at_two if {
	answer := policy.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": false,
		"hour": 2,
		"is-member": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"morning"}
}

# What it allows in "A visitor on a Sunday afternoon",
# nothing these documents follow refuses outright in the standard it answers.
test_afternoon_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": false,
		"hour": 17,
		"is-member": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "The radio on at 6 pm on a Tuesday",
# nothing these documents follow refuses outright in the standard it answers.
test_radio_at_six_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"making-noise": true,
		"weekend-night": false,
		"hour": 18,
		"is-member": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A member watering at 8:30 pm on a Wednesday",
# nothing these documents follow refuses outright in the standard it answers.
test_member_at_half_eight_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"making-noise": false,
		"weekend-night": false,
		"hour": 20.5,
		"is-member": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["the-gardens-hours"].decision`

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
