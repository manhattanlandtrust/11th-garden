# The examples of Keeping the GreenThumb agreement, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["keeping-the-greenthumb-agreement_test"]

import data.handbook["11th.garden"].policies["keeping-the-greenthumb-agreement"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: Two free concerts, at GrowTogether, signs up
# The number of free community events it hosted this season is 2,
# the number of GreenThumb-sponsored events it sent someone to this year is 1,
# GreenThumb’s sign is on the fence, plots and membership go first come,
# first served, by a waiting list, the hours it is open on Saturday
# and Sunday is 6 hours, it made no effort to open on weekends,
# and the GreenThumb agreement is in effect.
# The answer should be yes.

# METADATA
# title: "Two free concerts, at GrowTogether, signs up"
# custom:
#   example:
#     id: "season"
#     title: "Two free concerts, at GrowTogether, signs up"
#     facts:
#       "free-events": 2
#       "greenthumb-events": 1
#       "greenthumb-sign": true
#       "first-come": true
#       "weekend-hours": 6
#       "tried-for-weekends": false
#       "agreement-in-effect": true
#     expect: {allow: true}
test_season if {
	answer := policy.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
	}}
	answer.allow == true
}

# Example: One free event all season
# The number of free community events it hosted this season is 1,
# the number of GreenThumb-sponsored events it sent someone to this year is 1,
# GreenThumb’s sign is on the fence, plots and membership go first come,
# first served, by a waiting list, the hours it is open on Saturday
# and Sunday is 6 hours, it made no effort to open on weekends,
# and the GreenThumb agreement is in effect.
# The answer should be no, because of (a).

# METADATA
# title: "One free event all season"
# custom:
#   example:
#     id: "one-event"
#     title: "One free event all season"
#     facts:
#       "free-events": 1
#       "greenthumb-events": 1
#       "greenthumb-sign": true
#       "first-come": true
#       "weekend-hours": 6
#       "tried-for-weekends": false
#       "agreement-in-effect": true
#     expect: {allow: false, because: ["free-events"]}
test_one_event if {
	answer := policy.decision with input as {"facts": {
		"free-events": 1,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"free-events"}
}

# Example: Nobody went to GrowTogether
# The number of free community events it hosted this season is 2,
# the number of GreenThumb-sponsored events it sent someone to this year is 0,
# GreenThumb’s sign is on the fence, plots and membership go first come,
# first served, by a waiting list, the hours it is open on Saturday
# and Sunday is 6 hours, it made no effort to open on weekends,
# and the GreenThumb agreement is in effect.
# The answer should be no, because of (b).

# METADATA
# title: "Nobody went to GrowTogether"
# custom:
#   example:
#     id: "none"
#     title: "Nobody went to GrowTogether"
#     facts:
#       "free-events": 2
#       "greenthumb-events": 0
#       "greenthumb-sign": true
#       "first-come": true
#       "weekend-hours": 6
#       "tried-for-weekends": false
#       "agreement-in-effect": true
#     expect: {allow: false, because: ["greenthumb-event"]}
test_none if {
	answer := policy.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 0,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"greenthumb-event"}
}

# Example: GreenThumb’s sign taken down
# The number of free community events it hosted this season is 2,
# the number of GreenThumb-sponsored events it sent someone to this year is 1,
# GreenThumb’s sign is not on the fence, plots and membership go first come,
# first served, by a waiting list, the hours it is open on Saturday
# and Sunday is 6 hours, it made no effort to open on weekends,
# and the GreenThumb agreement is in effect.
# The answer should be no, because of (c).

# METADATA
# title: "GreenThumb’s sign taken down"
# custom:
#   example:
#     id: "no-sign"
#     title: "GreenThumb’s sign taken down"
#     facts:
#       "free-events": 2
#       "greenthumb-events": 1
#       "greenthumb-sign": false
#       "first-come": true
#       "weekend-hours": 6
#       "tried-for-weekends": false
#       "agreement-in-effect": true
#     expect: {allow: false, because: ["greenthumb-sign"]}
test_no_sign if {
	answer := policy.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 1,
		"greenthumb-sign": false,
		"first-come": true,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"greenthumb-sign"}
}

# Example: Membership by invitation only
# The number of free community events it hosted this season is 2,
# the number of GreenThumb-sponsored events it sent someone to this year is 1,
# GreenThumb’s sign is on the fence, plots or membership go some other way,
# the hours it is open on Saturday and Sunday is 6 hours,
# it made no effort to open on weekends, and the GreenThumb agreement is
# in effect.
# The answer should be no, because of (d).

# METADATA
# title: "Membership by invitation only"
# custom:
#   example:
#     id: "by-invitation"
#     title: "Membership by invitation only"
#     facts:
#       "free-events": 2
#       "greenthumb-events": 1
#       "greenthumb-sign": true
#       "first-come": false
#       "weekend-hours": 6
#       "tried-for-weekends": false
#       "agreement-in-effect": true
#     expect: {allow: false, because: ["first-come"]}
test_by_invitation if {
	answer := policy.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": false,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"first-come"}
}

# Example: Only three weekend hours, for want of openers
# The number of free community events it hosted this season is 2,
# the number of GreenThumb-sponsored events it sent someone to this year is 1,
# GreenThumb’s sign is on the fence, plots and membership go first come,
# first served, by a waiting list, the hours it is open on Saturday
# and Sunday is 3 hours, it made its best efforts to open five weekend hours,
# and the GreenThumb agreement is in effect.
# The answer should be yes.

# METADATA
# title: "Only three weekend hours, for want of openers"
# custom:
#   example:
#     id: "tried"
#     title: "Only three weekend hours, for want of openers"
#     facts:
#       "free-events": 2
#       "greenthumb-events": 1
#       "greenthumb-sign": true
#       "first-come": true
#       "weekend-hours": 3
#       "tried-for-weekends": true
#       "agreement-in-effect": true
#     expect: {allow: true}
test_tried if {
	answer := policy.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 3,
		"tried-for-weekends": true,
		"agreement-in-effect": true,
	}}
	answer.allow == true
}

# Example: Closed every weekend
# The number of free community events it hosted this season is 2,
# the number of GreenThumb-sponsored events it sent someone to this year is 1,
# GreenThumb’s sign is on the fence, plots and membership go first come,
# first served, by a waiting list, the hours it is open on Saturday
# and Sunday is 0 hours, it made no effort to open on weekends,
# and the GreenThumb agreement is in effect.
# The answer should be no, because of (e).

# METADATA
# title: "Closed every weekend"
# custom:
#   example:
#     id: "closed-weekends"
#     title: "Closed every weekend"
#     facts:
#       "free-events": 2
#       "greenthumb-events": 1
#       "greenthumb-sign": true
#       "first-come": true
#       "weekend-hours": 0
#       "tried-for-weekends": false
#       "agreement-in-effect": true
#     expect: {allow: false, because: ["weekends"]}
test_closed_weekends if {
	answer := policy.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 0,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"weekends"}
}

# Example: One free event, with no agreement in effect
# The number of free community events it hosted this season is 1,
# the number of GreenThumb-sponsored events it sent someone to this year is 1,
# GreenThumb’s sign is on the fence, plots and membership go first come,
# first served, by a waiting list, the hours it is open on Saturday
# and Sunday is 6 hours, it made no effort to open on weekends,
# and the GreenThumb agreement is not in effect.
# The answer should be yes.

# METADATA
# title: "One free event, with no agreement in effect"
# custom:
#   example:
#     id: "expired"
#     title: "One free event, with no agreement in effect"
#     facts:
#       "free-events": 1
#       "greenthumb-events": 1
#       "greenthumb-sign": true
#       "first-come": true
#       "weekend-hours": 6
#       "tried-for-weekends": false
#       "agreement-in-effect": false
#     expect: {allow: true}
test_expired if {
	answer := policy.decision with input as {"facts": {
		"free-events": 1,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": false,
	}}
	answer.allow == true
}

# What it refuses in "One free event all season",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_one_event_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"free-events": 1,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
		"clause": "keeping-the-greenthumb-agreement",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Nobody went to GrowTogether",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_none_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 0,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
		"clause": "keeping-the-greenthumb-agreement",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "GreenThumb’s sign taken down",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_no_sign_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 1,
		"greenthumb-sign": false,
		"first-come": true,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
		"clause": "keeping-the-greenthumb-agreement",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Membership by invitation only",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_by_invitation_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": false,
		"weekend-hours": 6,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
		"clause": "keeping-the-greenthumb-agreement",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Closed every weekend", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_closed_weekends_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"free-events": 2,
		"greenthumb-events": 1,
		"greenthumb-sign": true,
		"first-come": true,
		"weekend-hours": 0,
		"tried-for-weekends": false,
		"agreement-in-effect": true,
		"clause": "keeping-the-greenthumb-agreement",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
