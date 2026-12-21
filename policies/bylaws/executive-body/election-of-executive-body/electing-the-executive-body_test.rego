# The examples of Electing the Executive Body, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["electing-the-executive-body_test"]

import data.handbook["11th.garden"].policies["electing-the-executive-body"] as policy
import data.org.fairgarden.meetings.policies.elections as standard
import rego.v1

# Example: Nine of twelve votes, by secret ballot in October
# They were nominated and seconded, they are a full member holding no other
# position, the vote was by secret ballot, the number of votes for them is 9
# (75%), and the number of votes cast is 12.
# The answer should be yes.

# METADATA
# title: "Nine of twelve votes, by secret ballot in October"
# custom:
#   example:
#     id: "october"
#     title: "Nine of twelve votes, by secret ballot in October"
#     facts:
#       nominated: true
#       "candidate-may-serve": true
#       "secret-ballot": true
#       "candidate-votes": 9
#       "votes-cast": 12
#     expect: {allow: true}
test_october if {
	answer := policy.decision with input as {"facts": {
		"nominated": true,
		"candidate-may-serve": true,
		"secret-ballot": true,
		"candidate-votes": 9,
		"votes-cast": 12,
	}}
	answer.allow == true
}

# Example: A name written in on the night
# They were not nominated, they are a full member holding no other position,
# the vote was by secret ballot, the number of votes for them is 9 (75%),
# and the number of votes cast is 12.
# The answer should be no, because of (a).

# METADATA
# title: "A name written in on the night"
# custom:
#   example:
#     id: "write-in"
#     title: "A name written in on the night"
#     facts:
#       nominated: false
#       "candidate-may-serve": true
#       "secret-ballot": true
#       "candidate-votes": 9
#       "votes-cast": 12
#     expect: {allow: false, because: ["nominated"]}
test_write_in if {
	answer := policy.decision with input as {"facts": {
		"nominated": false,
		"candidate-may-serve": true,
		"secret-ballot": true,
		"candidate-votes": 9,
		"votes-cast": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"nominated"}
}

# Example: A key member
# They were nominated and seconded, they are not a full member,
# or hold another position, the vote was by secret ballot,
# the number of votes for them is 9 (75%), and the number of votes cast is 12.
# The answer should be no, because of (b).

# METADATA
# title: "A key member"
# custom:
#   example:
#     id: "not-full"
#     title: "A key member"
#     facts:
#       nominated: true
#       "candidate-may-serve": false
#       "secret-ballot": true
#       "candidate-votes": 9
#       "votes-cast": 12
#     expect: {allow: false, because: ["eligible"]}
test_not_full if {
	answer := policy.decision with input as {"facts": {
		"nominated": true,
		"candidate-may-serve": false,
		"secret-ballot": true,
		"candidate-votes": 9,
		"votes-cast": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"eligible"}
}

# Example: A show of hands
# They were nominated and seconded, they are a full member holding no other
# position, the vote was by a show of hands, the number of votes for them is 9
# (75%), and the number of votes cast is 12.
# The answer should be no, because of (c).

# METADATA
# title: "A show of hands"
# custom:
#   example:
#     id: "hands"
#     title: "A show of hands"
#     facts:
#       nominated: true
#       "candidate-may-serve": true
#       "secret-ballot": false
#       "candidate-votes": 9
#       "votes-cast": 12
#     expect: {allow: false, because: ["secret"]}
test_hands if {
	answer := policy.decision with input as {"facts": {
		"nominated": true,
		"candidate-may-serve": true,
		"secret-ballot": false,
		"candidate-votes": 9,
		"votes-cast": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"secret"}
}

# Example: Six of twelve votes
# They were nominated and seconded, they are a full member holding no other
# position, the vote was by secret ballot, the number of votes for them is 6
# (50%), and the number of votes cast is 12.
# The answer should be no, because of (d).

# METADATA
# title: "Six of twelve votes"
# custom:
#   example:
#     id: "half"
#     title: "Six of twelve votes"
#     facts:
#       nominated: true
#       "candidate-may-serve": true
#       "secret-ballot": true
#       "candidate-votes": 6
#       "votes-cast": 12
#     expect: {allow: false, because: ["majority"]}
test_half if {
	answer := policy.decision with input as {"facts": {
		"nominated": true,
		"candidate-may-serve": true,
		"secret-ballot": true,
		"candidate-votes": 6,
		"votes-cast": 12,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "Nine of twelve votes, by secret ballot in October",
# nothing these documents follow refuses outright in the standard it answers.
test_october_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"nominated": true,
		"candidate-may-serve": true,
		"secret-ballot": true,
		"candidate-votes": 9,
		"votes-cast": 12,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["electing-the-executive-body"].decision`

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
