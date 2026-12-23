# The examples of This month’s hours, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["this-months-hours_test"]

import data.handbook["11th.garden"].policies["this-months-hours"] as policy
import data.org.fairgarden.membership.policies["monthly-contribution"] as standard
import rego.v1

# Example: Two open hours and two hours of work in June
# It is the garden season, April to October, the open hours they have scheduled
# this month is 2 hours, and the hours of work they have done this month is
# 2 hours.
# The answer should be yes.

# METADATA
# title: "Two open hours and two hours of work in June"
# custom:
#   example:
#     id: "june"
#     title: "Two open hours and two hours of work in June"
#     facts:
#       "in-season": true
#       "scheduled-this-month": 2
#       "worked-this-month": 2
#     expect: {allow: true}
test_june if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"scheduled-this-month": 2,
		"worked-this-month": 2,
	}}
	answer.allow == true
}

# Example: No open hours in January
# It is the off-season, the open hours they have scheduled this month is 0
# hours, and the hours of work they have done this month is 0 hours.
# The answer should be yes.

# METADATA
# title: "No open hours in January"
# custom:
#   example:
#     id: "january"
#     title: "No open hours in January"
#     facts:
#       "in-season": false
#       "scheduled-this-month": 0
#       "worked-this-month": 0
#     expect: {allow: true}
test_january if {
	answer := policy.decision with input as {"facts": {
		"in-season": false,
		"scheduled-this-month": 0,
		"worked-this-month": 0,
	}}
	answer.allow == true
}

# Example: No open hours signed up for in June
# It is the garden season, April to October, the open hours they have scheduled
# this month is 0 hours, and the hours of work they have done this month is
# 2 hours.
# The answer should be no, because of (a).

# METADATA
# title: "No open hours signed up for in June"
# custom:
#   example:
#     id: "no-shift"
#     title: "No open hours signed up for in June"
#     facts:
#       "in-season": true
#       "scheduled-this-month": 0
#       "worked-this-month": 2
#     expect: {allow: false, because: ["open"]}
test_no_shift if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"scheduled-this-month": 0,
		"worked-this-month": 2,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"open"}
}

# Example: No work in July
# It is the garden season, April to October, the open hours they have scheduled
# this month is 2 hours, and the hours of work they have done this month is
# 0 hours.
# The answer should be no, because of (b).

# METADATA
# title: "No work in July"
# custom:
#   example:
#     id: "no-work"
#     title: "No work in July"
#     facts:
#       "in-season": true
#       "scheduled-this-month": 2
#       "worked-this-month": 0
#     expect: {allow: false, because: ["work"]}
test_no_work if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"scheduled-this-month": 2,
		"worked-this-month": 0,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"work"}
}

# What it allows in "Two open hours and two hours of work in June",
# nothing these documents follow refuses outright in the standard it answers.
test_june_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-season": true,
		"scheduled-this-month": 2,
		"worked-this-month": 2,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "No open hours in January", nothing these documents follow
# refuses outright in the standard it answers.
test_january_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-season": false,
		"scheduled-this-month": 0,
		"worked-this-month": 0,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["this-months-hours"].decision`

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
