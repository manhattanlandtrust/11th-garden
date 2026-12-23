# The examples of Amending the by-laws, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["amending-the-bylaws_test"]

import data.handbook["11th.garden"].policies["amending-the-bylaws"] as policy
import data.org.fairgarden.procedure.policies["amending-the-bylaws"] as standard
import rego.v1

# Example: Twelve of fifteen, absentee ballots among them
# It was proposed, then discussed at the following meeting,
# the vote is at the meeting after the discussion, the number voting for it,
# absentee ballots among them is 12 (80%), and the number voting,
# absentee ballots among them is 15.
# The answer should be yes.

# METADATA
# title: "Twelve of fifteen, absentee ballots among them"
# custom:
#   example:
#     id: "twelve-of-fifteen"
#     title: "Twelve of fifteen, absentee ballots among them"
#     facts:
#       "discussed-first": true
#       "voted-at-subsequent-meeting": true
#       "votes-for": 12
#       "votes-cast": 15
#     expect: {allow: true}
test_twelve_of_fifteen if {
	answer := policy.decision with input as {"facts": {
		"discussed-first": true,
		"voted-at-subsequent-meeting": true,
		"votes-for": 12,
		"votes-cast": 15,
	}}
	answer.allow == true
}

# Example: Twelve of sixteen, which is three-quarters
# It was proposed, then discussed at the following meeting,
# the vote is at the meeting after the discussion, the number voting for it,
# absentee ballots among them is 12 (75%), and the number voting,
# absentee ballots among them is 16.
# The answer should be yes.

# METADATA
# title: "Twelve of sixteen, which is three-quarters"
# custom:
#   example:
#     id: "twelve-of-sixteen"
#     title: "Twelve of sixteen, which is three-quarters"
#     facts:
#       "discussed-first": true
#       "voted-at-subsequent-meeting": true
#       "votes-for": 12
#       "votes-cast": 16
#     expect: {allow: true}
test_twelve_of_sixteen if {
	answer := policy.decision with input as {"facts": {
		"discussed-first": true,
		"voted-at-subsequent-meeting": true,
		"votes-for": 12,
		"votes-cast": 16,
	}}
	answer.allow == true
}

# Example: Proposed and voted on the same night
# It was not proposed and discussed first, the vote is at the meeting after the
# discussion, the number voting for it, absentee ballots among them is 12 (80%),
# and the number voting, absentee ballots among them is 15.
# The answer should be no, because of (a).

# METADATA
# title: "Proposed and voted on the same night"
# custom:
#   example:
#     id: "same-night"
#     title: "Proposed and voted on the same night"
#     facts:
#       "discussed-first": false
#       "voted-at-subsequent-meeting": true
#       "votes-for": 12
#       "votes-cast": 15
#     expect: {allow: false, because: ["discussed"]}
test_same_night if {
	answer := policy.decision with input as {"facts": {
		"discussed-first": false,
		"voted-at-subsequent-meeting": true,
		"votes-for": 12,
		"votes-cast": 15,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"discussed"}
}

# Example: Discussed and voted on the same night
# It was proposed, then discussed at the following meeting,
# the vote is at the same meeting as the discussion, the number voting for it,
# absentee ballots among them is 12 (80%), and the number voting,
# absentee ballots among them is 15.
# The answer should be no, because of (b).

# METADATA
# title: "Discussed and voted on the same night"
# custom:
#   example:
#     id: "discussed-and-voted"
#     title: "Discussed and voted on the same night"
#     facts:
#       "discussed-first": true
#       "voted-at-subsequent-meeting": false
#       "votes-for": 12
#       "votes-cast": 15
#     expect: {allow: false, because: ["subsequent"]}
test_discussed_and_voted if {
	answer := policy.decision with input as {"facts": {
		"discussed-first": true,
		"voted-at-subsequent-meeting": false,
		"votes-for": 12,
		"votes-cast": 15,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"subsequent"}
}

# Example: Ten of fifteen
# It was proposed, then discussed at the following meeting,
# the vote is at the meeting after the discussion, the number voting for it,
# absentee ballots among them is 10 (66.7%), and the number voting,
# absentee ballots among them is 15.
# The answer should be no, because of (c).

# METADATA
# title: "Ten of fifteen"
# custom:
#   example:
#     id: "two-thirds"
#     title: "Ten of fifteen"
#     facts:
#       "discussed-first": true
#       "voted-at-subsequent-meeting": true
#       "votes-for": 10
#       "votes-cast": 15
#     expect: {allow: false, because: ["three-quarters"]}
test_two_thirds if {
	answer := policy.decision with input as {"facts": {
		"discussed-first": true,
		"voted-at-subsequent-meeting": true,
		"votes-for": 10,
		"votes-cast": 15,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three-quarters"}
}

# Example: Eleven of fifteen, just short of it
# It was proposed, then discussed at the following meeting,
# the vote is at the meeting after the discussion, the number voting for it,
# absentee ballots among them is 11 (73.3%), and the number voting,
# absentee ballots among them is 15.
# The answer should be no, because of (c).

# METADATA
# title: "Eleven of fifteen, just short of it"
# custom:
#   example:
#     id: "eleven-of-fifteen"
#     title: "Eleven of fifteen, just short of it"
#     facts:
#       "discussed-first": true
#       "voted-at-subsequent-meeting": true
#       "votes-for": 11
#       "votes-cast": 15
#     expect: {allow: false, because: ["three-quarters"]}
test_eleven_of_fifteen if {
	answer := policy.decision with input as {"facts": {
		"discussed-first": true,
		"voted-at-subsequent-meeting": true,
		"votes-for": 11,
		"votes-cast": 15,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three-quarters"}
}

# What it allows in "Twelve of fifteen, absentee ballots among them",
# nothing these documents follow refuses outright in the standard it answers.
test_twelve_of_fifteen_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"discussed-first": true,
		"voted-at-subsequent-meeting": true,
		"votes-for": 12,
		"votes-cast": 15,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Twelve of sixteen, which is three-quarters",
# nothing these documents follow refuses outright in the standard it answers.
test_twelve_of_sixteen_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"discussed-first": true,
		"voted-at-subsequent-meeting": true,
		"votes-for": 12,
		"votes-cast": 16,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["amending-the-bylaws"].decision`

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
