# The examples of From Sapling to Tree, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["becoming-a-full-member_test"]

import data.handbook["11th.garden"].policies["becoming-a-full-member"] as policy
import data.org.fairgarden.membership.policies["full-membership"] as standard
import rego.v1

# Example: A year on, at four of eight meetings, hours kept, voted in
# The time since they became a Sprout is 12 months,
# the Executive Body did not speed it up, the number of meetings they came to
# this year is 4 (50%), the number of meetings held this year is 8,
# they kept their open and volunteer hours, they took part in garden activities,
# and the members approved them by a simple majority.
# The answer should be yes.

# METADATA
# title: "A year on, at four of eight meetings, hours kept, voted in"
# custom:
#   example:
#     id: "a-tree"
#     title: "A year on, at four of eight meetings, hours kept, voted in"
#     facts:
#       "months-since-joining": 12
#       "sped-up": false
#       "meetings-attended": 4
#       "meetings-held": 8
#       "kept-their-hours": true
#       "took-part": true
#       "members-approved": true
#     expect: {allow: true}
test_a_tree if {
	answer := policy.decision with input as {"facts": {
		"months-since-joining": 12,
		"sped-up": false,
		"meetings-attended": 4,
		"meetings-held": 8,
		"kept-their-hours": true,
		"took-part": true,
		"members-approved": true,
	}}
	answer.allow == true
}

# Example: Eight months in, sped up by the Executive Body
# The time since they became a Sprout is 8 months,
# the Executive Body sped up their process, the number of meetings they came to
# this year is 4 (50%), the number of meetings held this year is 8,
# they kept their open and volunteer hours, they took part in garden activities,
# and the members approved them by a simple majority.
# The answer should be yes.

# METADATA
# title: "Eight months in, sped up by the Executive Body"
# custom:
#   example:
#     id: "sped-up"
#     title: "Eight months in, sped up by the Executive Body"
#     facts:
#       "months-since-joining": 8
#       "sped-up": true
#       "meetings-attended": 4
#       "meetings-held": 8
#       "kept-their-hours": true
#       "took-part": true
#       "members-approved": true
#     expect: {allow: true}
test_sped_up if {
	answer := policy.decision with input as {"facts": {
		"months-since-joining": 8,
		"sped-up": true,
		"meetings-attended": 4,
		"meetings-held": 8,
		"kept-their-hours": true,
		"took-part": true,
		"members-approved": true,
	}}
	answer.allow == true
}

# Example: Eight months in
# The time since they became a Sprout is 8 months,
# the Executive Body did not speed it up, the number of meetings they came to
# this year is 4 (50%), the number of meetings held this year is 8,
# they kept their open and volunteer hours, they took part in garden activities,
# and the members approved them by a simple majority.
# The answer should be no, because of (a).

# METADATA
# title: "Eight months in"
# custom:
#   example:
#     id: "eight-months"
#     title: "Eight months in"
#     facts:
#       "months-since-joining": 8
#       "sped-up": false
#       "meetings-attended": 4
#       "meetings-held": 8
#       "kept-their-hours": true
#       "took-part": true
#       "members-approved": true
#     expect: {allow: false, because: ["a-year"]}
test_eight_months if {
	answer := policy.decision with input as {"facts": {
		"months-since-joining": 8,
		"sped-up": false,
		"meetings-attended": 4,
		"meetings-held": 8,
		"kept-their-hours": true,
		"took-part": true,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"a-year"}
}

# Example: At three of eight meetings
# The time since they became a Sprout is 12 months,
# the Executive Body did not speed it up, the number of meetings they came to
# this year is 3 (37.5%), the number of meetings held this year is 8,
# they kept their open and volunteer hours, they took part in garden activities,
# and the members approved them by a simple majority.
# The answer should be no, because of (b).

# METADATA
# title: "At three of eight meetings"
# custom:
#   example:
#     id: "three-of-eight"
#     title: "At three of eight meetings"
#     facts:
#       "months-since-joining": 12
#       "sped-up": false
#       "meetings-attended": 3
#       "meetings-held": 8
#       "kept-their-hours": true
#       "took-part": true
#       "members-approved": true
#     expect: {allow: false, because: ["half-the-meetings"]}
test_three_of_eight if {
	answer := policy.decision with input as {"facts": {
		"months-since-joining": 12,
		"sped-up": false,
		"meetings-attended": 3,
		"meetings-held": 8,
		"kept-their-hours": true,
		"took-part": true,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"half-the-meetings"}
}

# Example: Ten open hours short
# The time since they became a Sprout is 12 months,
# the Executive Body did not speed it up, the number of meetings they came to
# this year is 4 (50%), the number of meetings held this year is 8,
# they fell short of their open or volunteer hours,
# they took part in garden activities, and the members approved them by a
# simple majority.
# The answer should be no, because of (c).

# METADATA
# title: "Ten open hours short"
# custom:
#   example:
#     id: "short"
#     title: "Ten open hours short"
#     facts:
#       "months-since-joining": 12
#       "sped-up": false
#       "meetings-attended": 4
#       "meetings-held": 8
#       "kept-their-hours": false
#       "took-part": true
#       "members-approved": true
#     expect: {allow: false, because: ["hours"]}
test_short if {
	answer := policy.decision with input as {"facts": {
		"months-since-joining": 12,
		"sped-up": false,
		"meetings-attended": 4,
		"meetings-held": 8,
		"kept-their-hours": false,
		"took-part": true,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"hours"}
}

# Example: Not seen all summer
# The time since they became a Sprout is 12 months,
# the Executive Body did not speed it up, the number of meetings they came to
# this year is 4 (50%), the number of meetings held this year is 8,
# they kept their open and volunteer hours, they took no part in garden
# activities, and the members approved them by a simple majority.
# The answer should be no, because of (d).

# METADATA
# title: "Not seen all summer"
# custom:
#   example:
#     id: "absent"
#     title: "Not seen all summer"
#     facts:
#       "months-since-joining": 12
#       "sped-up": false
#       "meetings-attended": 4
#       "meetings-held": 8
#       "kept-their-hours": true
#       "took-part": false
#       "members-approved": true
#     expect: {allow: false, because: ["active"]}
test_absent if {
	answer := policy.decision with input as {"facts": {
		"months-since-joining": 12,
		"sped-up": false,
		"meetings-attended": 4,
		"meetings-held": 8,
		"kept-their-hours": true,
		"took-part": false,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"active"}
}

# Example: Voted down
# The time since they became a Sprout is 12 months,
# the Executive Body did not speed it up, the number of meetings they came to
# this year is 4 (50%), the number of meetings held this year is 8,
# they kept their open and volunteer hours, they took part in garden activities,
# and the members did not approve them.
# The answer should be no, because of (e).

# METADATA
# title: "Voted down"
# custom:
#   example:
#     id: "voted-down"
#     title: "Voted down"
#     facts:
#       "months-since-joining": 12
#       "sped-up": false
#       "meetings-attended": 4
#       "meetings-held": 8
#       "kept-their-hours": true
#       "took-part": true
#       "members-approved": false
#     expect: {allow: false, because: ["voted"]}
test_voted_down if {
	answer := policy.decision with input as {"facts": {
		"months-since-joining": 12,
		"sped-up": false,
		"meetings-attended": 4,
		"meetings-held": 8,
		"kept-their-hours": true,
		"took-part": true,
		"members-approved": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted"}
}

# What it allows in "A year on, at four of eight meetings, hours kept,
# voted in", nothing these documents follow refuses outright in the standard
# it answers.
test_a_tree_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"months-since-joining": 12,
		"sped-up": false,
		"meetings-attended": 4,
		"meetings-held": 8,
		"kept-their-hours": true,
		"took-part": true,
		"members-approved": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Eight months in, sped up by the Executive Body",
# nothing these documents follow refuses outright in the standard it answers.
test_sped_up_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"months-since-joining": 8,
		"sped-up": true,
		"meetings-attended": 4,
		"meetings-held": 8,
		"kept-their-hours": true,
		"took-part": true,
		"members-approved": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["becoming-a-full-member"].decision`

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
