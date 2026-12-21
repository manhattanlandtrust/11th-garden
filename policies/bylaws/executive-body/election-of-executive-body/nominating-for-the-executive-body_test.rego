# The examples of Nominating for the Executive Body, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["nominating-for-the-executive-body_test"]

import data.handbook["11th.garden"].policies["nominating-for-the-executive-body"] as policy
import data.org.fairgarden.meetings.policies.nominations as standard
import rego.v1

# Example: Nominated in September, and seconded
# It was made at the September general meeting, it is not for a vacancy,
# another voting member seconded it, and the nominee is a full member holding no
# other position.
# The answer should be yes.

# METADATA
# title: "Nominated in September, and seconded"
# custom:
#   example:
#     id: "nominated"
#     title: "Nominated in September, and seconded"
#     facts:
#       "at-the-nominating-meeting": true
#       "for-a-vacancy": false
#       seconded: true
#       "candidate-may-serve": true
#     expect: {allow: true}
test_nominated if {
	answer := policy.decision with input as {"facts": {
		"at-the-nominating-meeting": true,
		"for-a-vacancy": false,
		"seconded": true,
		"candidate-may-serve": true,
	}}
	answer.allow == true
}

# Example: For the Treasurer who moved away, at the next meeting
# It was made at another time, it fills a vacancy,
# at the next general meeting after it, another voting member seconded it,
# and the nominee is a full member holding no other position.
# The answer should be yes.

# METADATA
# title: "For the Treasurer who moved away, at the next meeting"
# custom:
#   example:
#     id: "vacancy"
#     title: "For the Treasurer who moved away, at the next meeting"
#     facts:
#       "at-the-nominating-meeting": false
#       "for-a-vacancy": true
#       seconded: true
#       "candidate-may-serve": true
#     expect: {allow: true}
test_vacancy if {
	answer := policy.decision with input as {"facts": {
		"at-the-nominating-meeting": false,
		"for-a-vacancy": true,
		"seconded": true,
		"candidate-may-serve": true,
	}}
	answer.allow == true
}

# Example: Made in August
# It was made at another time, it is not for a vacancy,
# another voting member seconded it, and the nominee is a full member holding no
# other position.
# The answer should be no, because of (a).

# METADATA
# title: "Made in August"
# custom:
#   example:
#     id: "in-august"
#     title: "Made in August"
#     facts:
#       "at-the-nominating-meeting": false
#       "for-a-vacancy": false
#       seconded: true
#       "candidate-may-serve": true
#     expect: {allow: false, because: ["september"]}
test_in_august if {
	answer := policy.decision with input as {"facts": {
		"at-the-nominating-meeting": false,
		"for-a-vacancy": false,
		"seconded": true,
		"candidate-may-serve": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"september"}
}

# Example: Nobody seconded it
# It was made at the September general meeting, it is not for a vacancy,
# nobody seconded it, and the nominee is a full member holding no
# other position.
# The answer should be no, because of (b).

# METADATA
# title: "Nobody seconded it"
# custom:
#   example:
#     id: "unseconded"
#     title: "Nobody seconded it"
#     facts:
#       "at-the-nominating-meeting": true
#       "for-a-vacancy": false
#       seconded: false
#       "candidate-may-serve": true
#     expect: {allow: false, because: ["seconded"]}
test_unseconded if {
	answer := policy.decision with input as {"facts": {
		"at-the-nominating-meeting": true,
		"for-a-vacancy": false,
		"seconded": false,
		"candidate-may-serve": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"seconded"}
}

# Example: A key member nominated
# It was made at the September general meeting, it is not for a vacancy,
# another voting member seconded it, and the nominee is not a full member,
# or holds another position.
# The answer should be no, because of (c).

# METADATA
# title: "A key member nominated"
# custom:
#   example:
#     id: "key-member"
#     title: "A key member nominated"
#     facts:
#       "at-the-nominating-meeting": true
#       "for-a-vacancy": false
#       seconded: true
#       "candidate-may-serve": false
#     expect: {allow: false, because: ["full-member"]}
test_key_member if {
	answer := policy.decision with input as {"facts": {
		"at-the-nominating-meeting": true,
		"for-a-vacancy": false,
		"seconded": true,
		"candidate-may-serve": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"full-member"}
}

# What it allows in "Nominated in September, and seconded",
# nothing these documents follow refuses outright in the standard it answers.
test_nominated_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"at-the-nominating-meeting": true,
		"for-a-vacancy": false,
		"seconded": true,
		"candidate-may-serve": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "For the Treasurer who moved away, at the next meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_vacancy_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"at-the-nominating-meeting": false,
		"for-a-vacancy": true,
		"seconded": true,
		"candidate-may-serve": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["nominating-for-the-executive-body"].decision`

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
