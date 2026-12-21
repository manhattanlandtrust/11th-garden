# The examples of During a suspension, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook["11th.garden"].tests["during-a-suspension_test"]

import data.handbook["11th.garden"].policies["during-a-suspension"] as policy
import data.org.fairgarden.membership.policies.suspension as standard
import rego.v1

# Example: Suspended from events, and staying away from them
# What they are suspended from is event attendance, they are at no garden event,
# they are off the garden property, and they have handed in their key.
# The answer should be yes.

# METADATA
# title: "Suspended from events, and staying away from them"
# custom:
#   example:
#     id: "away"
#     title: "Suspended from events, and staying away from them"
#     facts:
#       suspension: "events"
#       "at-an-event": false
#       "on-the-property": false
#       "has-key": false
#     expect: {allow: true}
test_away if {
	answer := policy.decision with input as {"facts": {
		"suspension": "events",
		"at-an-event": false,
		"on-the-property": false,
		"has-key": false,
	}}
	answer.allow == true
}

# Example: At the Saturday concert
# What they are suspended from is event attendance, they are at a garden event,
# they are off the garden property, and they have handed in their key.
# The answer should be no, because of (a).

# METADATA
# title: "At the Saturday concert"
# custom:
#   example:
#     id: "at-the-concert"
#     title: "At the Saturday concert"
#     facts:
#       suspension: "events"
#       "at-an-event": true
#       "on-the-property": false
#       "has-key": false
#     expect: {allow: false, because: ["no-events"]}
test_at_the_concert if {
	answer := policy.decision with input as {"facts": {
		"suspension": "events",
		"at-an-event": true,
		"on-the-property": false,
		"has-key": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-events"}
}

# Example: Weeding on a weekday, suspended only from events
# What they are suspended from is event attendance, they are at no garden event,
# they are on the garden property, and they still have their key.
# The answer should be yes.

# METADATA
# title: "Weeding on a weekday, suspended only from events"
# custom:
#   example:
#     id: "weeding"
#     title: "Weeding on a weekday, suspended only from events"
#     facts:
#       suspension: "events"
#       "at-an-event": false
#       "on-the-property": true
#       "has-key": true
#     expect: {allow: true}
test_weeding if {
	answer := policy.decision with input as {"facts": {
		"suspension": "events",
		"at-an-event": false,
		"on-the-property": true,
		"has-key": true,
	}}
	answer.allow == true
}

# Example: Suspended from visiting, and kept their key
# What they are suspended from is visiting privileges,
# they are at no garden event, they are off the garden property,
# and they still have their key.
# The answer should be no, because of (b).

# METADATA
# title: "Suspended from visiting, and kept their key"
# custom:
#   example:
#     id: "kept-key"
#     title: "Suspended from visiting, and kept their key"
#     facts:
#       suspension: "visits"
#       "at-an-event": false
#       "on-the-property": false
#       "has-key": true
#     expect: {allow: false, because: ["off-the-property"]}
test_kept_key if {
	answer := policy.decision with input as {"facts": {
		"suspension": "visits",
		"at-an-event": false,
		"on-the-property": false,
		"has-key": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"off-the-property"}
}

# What it allows in "Suspended from events, and staying away from them",
# nothing these documents follow refuses outright in the standard it answers.
test_away_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"suspension": "events",
		"at-an-event": false,
		"on-the-property": false,
		"has-key": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Weeding on a weekday, suspended only from events",
# nothing these documents follow refuses outright in the standard it answers.
test_weeding_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"suspension": "events",
		"at-an-event": false,
		"on-the-property": true,
		"has-key": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["during-a-suspension"].decision`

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
