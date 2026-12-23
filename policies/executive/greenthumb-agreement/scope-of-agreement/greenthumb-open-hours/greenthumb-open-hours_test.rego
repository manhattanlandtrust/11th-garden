# The examples of Open hours under the GreenThumb agreement, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["greenthumb-open-hours_test"]

import data.handbook["11th.garden"].policies["greenthumb-open-hours"] as policy
import data.org.fairgarden.operations.policies["public-hours"] as standard
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: Twenty hours a week in July, the sign up
# It is from April 1 to October 31, the hours it is open to the public this week
# is 20 hours, a sign on the fence gives the group’s name, a contact,
# that it is open to new members, and its open hours,
# and the GreenThumb agreement is in effect.
# The answer should be yes.

# METADATA
# title: "Twenty hours a week in July, the sign up"
# custom:
#   example:
#     id: "summer"
#     title: "Twenty hours a week in July, the sign up"
#     facts:
#       "in-season": true
#       "weekly-open-hours": 20
#       "hours-posted": true
#       "agreement-in-effect": true
#     expect: {allow: true}
test_summer if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"weekly-open-hours": 20,
		"hours-posted": true,
		"agreement-in-effect": true,
	}}
	answer.allow == true
}

# Example: Closed in January
# It is from November to March, the hours it is open to the public this week is
# 0 hours, a sign on the fence gives the group’s name, a contact,
# that it is open to new members, and its open hours,
# and the GreenThumb agreement is in effect.
# The answer should be yes.

# METADATA
# title: "Closed in January"
# custom:
#   example:
#     id: "winter"
#     title: "Closed in January"
#     facts:
#       "in-season": false
#       "weekly-open-hours": 0
#       "hours-posted": true
#       "agreement-in-effect": true
#     expect: {allow: true}
test_winter if {
	answer := policy.decision with input as {"facts": {
		"in-season": false,
		"weekly-open-hours": 0,
		"hours-posted": true,
		"agreement-in-effect": true,
	}}
	answer.allow == true
}

# Example: Open Tuesday, Thursday and Sunday: 11 hours
# It is from April 1 to October 31, the hours it is open to the public this week
# is 11 hours, a sign on the fence gives the group’s name, a contact,
# that it is open to new members, and its open hours,
# and the GreenThumb agreement is in effect.
# The answer should be no, because of (a).

# METADATA
# title: "Open Tuesday, Thursday and Sunday: 11 hours"
# custom:
#   example:
#     id: "eleven-hours"
#     title: "Open Tuesday, Thursday and Sunday: 11 hours"
#     facts:
#       "in-season": true
#       "weekly-open-hours": 11
#       "hours-posted": true
#       "agreement-in-effect": true
#     expect: {allow: false, because: ["twenty-hours"]}
test_eleven_hours if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"weekly-open-hours": 11,
		"hours-posted": true,
		"agreement-in-effect": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"twenty-hours"}
}

# Example: The sign blew down
# It is from April 1 to October 31, the hours it is open to the public this week
# is 20 hours, there is no such sign on the fence,
# and the GreenThumb agreement is in effect.
# The answer should be no, because of (b).

# METADATA
# title: "The sign blew down"
# custom:
#   example:
#     id: "no-sign"
#     title: "The sign blew down"
#     facts:
#       "in-season": true
#       "weekly-open-hours": 20
#       "hours-posted": false
#       "agreement-in-effect": true
#     expect: {allow: false, because: ["posted"]}
test_no_sign if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"weekly-open-hours": 20,
		"hours-posted": false,
		"agreement-in-effect": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"posted"}
}

# Example: Eleven hours a week, with no agreement in effect
# It is from April 1 to October 31, the hours it is open to the public this week
# is 11 hours, a sign on the fence gives the group’s name, a contact,
# that it is open to new members, and its open hours,
# and the GreenThumb agreement is not in effect.
# The answer should be yes.

# METADATA
# title: "Eleven hours a week, with no agreement in effect"
# custom:
#   example:
#     id: "expired"
#     title: "Eleven hours a week, with no agreement in effect"
#     facts:
#       "in-season": true
#       "weekly-open-hours": 11
#       "hours-posted": true
#       "agreement-in-effect": false
#     expect: {allow: true}
test_expired if {
	answer := policy.decision with input as {"facts": {
		"in-season": true,
		"weekly-open-hours": 11,
		"hours-posted": true,
		"agreement-in-effect": false,
	}}
	answer.allow == true
}

# What it allows in "Twenty hours a week in July, the sign up",
# nothing these documents follow refuses outright in the standard it answers.
test_summer_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-season": true,
		"weekly-open-hours": 20,
		"hours-posted": true,
		"agreement-in-effect": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Closed in January", nothing these documents follow refuses
# outright in the standard it answers.
test_winter_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-season": false,
		"weekly-open-hours": 0,
		"hours-posted": true,
		"agreement-in-effect": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Eleven hours a week, with no agreement in effect",
# nothing these documents follow refuses outright in the standard it answers.
test_expired_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-season": true,
		"weekly-open-hours": 11,
		"hours-posted": true,
		"agreement-in-effect": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Open Tuesday, Thursday and Sunday:
# 11 hours", the agreement it is a clause of still refuses,
# whatever an organization that follows these documents adds.
test_eleven_hours_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"in-season": true,
		"weekly-open-hours": 11,
		"hours-posted": true,
		"agreement-in-effect": true,
		"clause": "operations.fairgarden.org/policies/public-hours",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The sign blew down", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_no_sign_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"in-season": true,
		"weekly-open-hours": 20,
		"hours-posted": false,
		"agreement-in-effect": true,
		"clause": "operations.fairgarden.org/policies/public-hours",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["greenthumb-open-hours"].decision`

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
