# The examples of Staying a full member, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["staying-a-full-member_test"]

import data.handbook["11th.garden"].policies["staying-a-full-member"] as policy
import data.org.fairgarden.membership.policies["staying-active"] as standard
import rego.v1

# Example: On the Membership Committee, at six of eight meetings
# They are on a committee, the time since they became a full member is 12
# months, the number of meetings in a row they have missed is 0,
# the number of meetings they came to this year is 6 (75%),
# and the number of meetings held this year is 8.
# The answer should be yes.

# METADATA
# title: "On the Membership Committee, at six of eight meetings"
# custom:
#   example:
#     id: "on-membership"
#     title: "On the Membership Committee, at six of eight meetings"
#     facts:
#       "on-a-committee": true
#       "months-as-full-member": 12
#       "meetings-missed-in-a-row": 0
#       "meetings-attended": 6
#       "meetings-held": 8
#     expect: {allow: true}
test_on_membership if {
	answer := policy.decision with input as {"facts": {
		"on-a-committee": true,
		"months-as-full-member": 12,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 6,
		"meetings-held": 8,
	}}
	answer.allow == true
}

# Example: Four months in, still choosing a committee
# They are on no committee, the time since they became a full member is 4
# months, the number of meetings in a row they have missed is 0,
# the number of meetings they came to this year is 6 (75%),
# and the number of meetings held this year is 8.
# The answer should be yes.

# METADATA
# title: "Four months in, still choosing a committee"
# custom:
#   example:
#     id: "still-choosing"
#     title: "Four months in, still choosing a committee"
#     facts:
#       "on-a-committee": false
#       "months-as-full-member": 4
#       "meetings-missed-in-a-row": 0
#       "meetings-attended": 6
#       "meetings-held": 8
#     expect: {allow: true}
test_still_choosing if {
	answer := policy.decision with input as {"facts": {
		"on-a-committee": false,
		"months-as-full-member": 4,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 6,
		"meetings-held": 8,
	}}
	answer.allow == true
}

# Example: At four of eight meetings
# They are on a committee, the time since they became a full member is 12
# months, the number of meetings in a row they have missed is 0,
# the number of meetings they came to this year is 4 (50%),
# and the number of meetings held this year is 8.
# The answer should be yes.

# METADATA
# title: "At four of eight meetings"
# custom:
#   example:
#     id: "four-of-eight"
#     title: "At four of eight meetings"
#     facts:
#       "on-a-committee": true
#       "months-as-full-member": 12
#       "meetings-missed-in-a-row": 0
#       "meetings-attended": 4
#       "meetings-held": 8
#     expect: {allow: true}
test_four_of_eight if {
	answer := policy.decision with input as {"facts": {
		"on-a-committee": true,
		"months-as-full-member": 12,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 4,
		"meetings-held": 8,
	}}
	answer.allow == true
}

# Example: A year in, and on no committee
# They are on no committee, the time since they became a full member is 12
# months, the number of meetings in a row they have missed is 0,
# the number of meetings they came to this year is 6 (75%),
# and the number of meetings held this year is 8.
# The answer should be no, because of (a).

# METADATA
# title: "A year in, and on no committee"
# custom:
#   example:
#     id: "no-committee"
#     title: "A year in, and on no committee"
#     facts:
#       "on-a-committee": false
#       "months-as-full-member": 12
#       "meetings-missed-in-a-row": 0
#       "meetings-attended": 6
#       "meetings-held": 8
#     expect: {allow: false, because: ["on-a-committee"]}
test_no_committee if {
	answer := policy.decision with input as {"facts": {
		"on-a-committee": false,
		"months-as-full-member": 12,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 6,
		"meetings-held": 8,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"on-a-committee"}
}

# Example: Six months in, and on no committee
# They are on no committee, the time since they became a full member is 6
# months, the number of meetings in a row they have missed is 0,
# the number of meetings they came to this year is 6 (75%),
# and the number of meetings held this year is 8.
# The answer should be no, because of (a).

# METADATA
# title: "Six months in, and on no committee"
# custom:
#   example:
#     id: "six-months"
#     title: "Six months in, and on no committee"
#     facts:
#       "on-a-committee": false
#       "months-as-full-member": 6
#       "meetings-missed-in-a-row": 0
#       "meetings-attended": 6
#       "meetings-held": 8
#     expect: {allow: false, because: ["on-a-committee"]}
test_six_months if {
	answer := policy.decision with input as {"facts": {
		"on-a-committee": false,
		"months-as-full-member": 6,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 6,
		"meetings-held": 8,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"on-a-committee"}
}

# Example: Missed June, July, August and September
# They are on a committee, the time since they became a full member is 12
# months, the number of meetings in a row they have missed is 4,
# the number of meetings they came to this year is 6 (75%),
# and the number of meetings held this year is 8.
# The answer should be no, because of (b).

# METADATA
# title: "Missed June, July, August and September"
# custom:
#   example:
#     id: "four-missed"
#     title: "Missed June, July, August and September"
#     facts:
#       "on-a-committee": true
#       "months-as-full-member": 12
#       "meetings-missed-in-a-row": 4
#       "meetings-attended": 6
#       "meetings-held": 8
#     expect: {allow: false, because: ["not-four-in-a-row"]}
test_four_missed if {
	answer := policy.decision with input as {"facts": {
		"on-a-committee": true,
		"months-as-full-member": 12,
		"meetings-missed-in-a-row": 4,
		"meetings-attended": 6,
		"meetings-held": 8,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-four-in-a-row"}
}

# Example: At three of eight meetings
# They are on a committee, the time since they became a full member is 12
# months, the number of meetings in a row they have missed is 0,
# the number of meetings they came to this year is 3 (37.5%),
# and the number of meetings held this year is 8.
# The answer should be no, because of (c).

# METADATA
# title: "At three of eight meetings"
# custom:
#   example:
#     id: "three-of-eight"
#     title: "At three of eight meetings"
#     facts:
#       "on-a-committee": true
#       "months-as-full-member": 12
#       "meetings-missed-in-a-row": 0
#       "meetings-attended": 3
#       "meetings-held": 8
#     expect: {allow: false, because: ["half-the-meetings"]}
test_three_of_eight if {
	answer := policy.decision with input as {"facts": {
		"on-a-committee": true,
		"months-as-full-member": 12,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 3,
		"meetings-held": 8,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"half-the-meetings"}
}

# What it allows in "On the Membership Committee, at six of eight meetings",
# nothing these documents follow refuses outright in the standard it answers.
test_on_membership_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-a-committee": true,
		"months-as-full-member": 12,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 6,
		"meetings-held": 8,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Four months in, still choosing a committee",
# nothing these documents follow refuses outright in the standard it answers.
test_still_choosing_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-a-committee": false,
		"months-as-full-member": 4,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 6,
		"meetings-held": 8,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "At four of eight meetings", nothing these documents follow
# refuses outright in the standard it answers.
test_four_of_eight_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-a-committee": true,
		"months-as-full-member": 12,
		"meetings-missed-in-a-row": 0,
		"meetings-attended": 4,
		"meetings-held": 8,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["staying-a-full-member"].decision`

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
