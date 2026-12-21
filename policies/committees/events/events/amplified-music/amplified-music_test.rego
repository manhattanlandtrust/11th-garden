# The examples of Amplified music, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["amplified-music_test"]

import data.handbook["11th.garden"].policies["amplified-music"] as policy
import data.org.fairgarden.events.policies["amplified-sound"] as standard
import rego.v1

# Example: 3 to 7 pm on a Saturday, permit posted
# There is a sound permit for it, posted on the gate,
# how long the music plays is 4 hours, and the hour it ends,
# on a 24-hour clock is 19.
# The answer should be yes.

# METADATA
# title: "3 to 7 pm on a Saturday, permit posted"
# custom:
#   example:
#     id: "saturday"
#     title: "3 to 7 pm on a Saturday, permit posted"
#     facts: {"sound-permit": true, "hours-of-music": 4, "ends-at": 19}
#     expect: {allow: true}
test_saturday if {
	answer := policy.decision with input as {"facts": {"sound-permit": true, "hours-of-music": 4, "ends-at": 19}}
	answer.allow == true
}

# Example: A speaker with no permit
# There is no sound permit, how long the music plays is 4 hours,
# and the hour it ends, on a 24-hour clock is 19.
# The answer should be no, because of (a).

# METADATA
# title: "A speaker with no permit"
# custom:
#   example:
#     id: "no-permit"
#     title: "A speaker with no permit"
#     facts: {"sound-permit": false, "hours-of-music": 4, "ends-at": 19}
#     expect: {allow: false, because: ["permit"]}
test_no_permit if {
	answer := policy.decision with input as {"facts": {"sound-permit": false, "hours-of-music": 4, "ends-at": 19}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"permit"}
}

# Example: Five hours of music
# There is a sound permit for it, posted on the gate,
# how long the music plays is 5 hours, and the hour it ends,
# on a 24-hour clock is 19.
# The answer should be no, because of (b).

# METADATA
# title: "Five hours of music"
# custom:
#   example:
#     id: "five-hours"
#     title: "Five hours of music"
#     facts: {"sound-permit": true, "hours-of-music": 5, "ends-at": 19}
#     expect: {allow: false, because: ["four-hours"]}
test_five_hours if {
	answer := policy.decision with input as {"facts": {"sound-permit": true, "hours-of-music": 5, "ends-at": 19}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"four-hours"}
}

# Example: Playing until 8 pm
# There is a sound permit for it, posted on the gate,
# how long the music plays is 4 hours, and the hour it ends,
# on a 24-hour clock is 20.
# The answer should be no, because of (c).

# METADATA
# title: "Playing until 8 pm"
# custom:
#   example:
#     id: "till-eight"
#     title: "Playing until 8 pm"
#     facts: {"sound-permit": true, "hours-of-music": 4, "ends-at": 20}
#     expect: {allow: false, because: ["by-seven"]}
test_till_eight if {
	answer := policy.decision with input as {"facts": {"sound-permit": true, "hours-of-music": 4, "ends-at": 20}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"by-seven"}
}

# What it allows in "3 to 7 pm on a Saturday, permit posted",
# nothing these documents follow refuses outright in the standard it answers.
test_saturday_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"sound-permit": true,
		"hours-of-music": 4,
		"ends-at": 19,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["amplified-music"].decision`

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
