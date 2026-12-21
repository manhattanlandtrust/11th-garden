# The examples of An event the garden can hold, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["an-event-proposal_test"]

import data.handbook["11th.garden"].policies["an-event-proposal"] as policy
import data.org.fairgarden.events.policies["event-proposals"] as standard
import rego.v1

# Example: A free spring painting class, a member supervising
# It is free, and nothing is sold, any donations go to the garden,
# there will be no alcohol, and a garden volunteer supervises it.
# The answer should be yes.

# METADATA
# title: "A free spring painting class, a member supervising"
# custom:
#   example:
#     id: "painting"
#     title: "A free spring painting class, a member supervising"
#     facts:
#       "charges-entry": false
#       "donations-to-group": true
#       alcohol: false
#       "member-supervising": true
#     expect: {allow: true}
test_painting if {
	answer := policy.decision with input as {"facts": {
		"charges-entry": false,
		"donations-to-group": true,
		"alcohol": false,
		"member-supervising": true,
	}}
	answer.allow == true
}

# Example: A $10 ticket
# Guests pay to take part, or tickets or merchandise are sold,
# any donations go to the garden, there will be no alcohol,
# and a garden volunteer supervises it.
# The answer should be no, because of (a).

# METADATA
# title: "A $10 ticket"
# custom:
#   example:
#     id: "tickets"
#     title: "A $10 ticket"
#     facts:
#       "charges-entry": true
#       "donations-to-group": true
#       alcohol: false
#       "member-supervising": true
#     expect: {allow: false, because: ["free"]}
test_tickets if {
	answer := policy.decision with input as {"facts": {
		"charges-entry": true,
		"donations-to-group": true,
		"alcohol": false,
		"member-supervising": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"free"}
}

# Example: A tip jar for the band
# It is free, and nothing is sold, donations go elsewhere,
# there will be no alcohol, and a garden volunteer supervises it.
# The answer should be no, because of (b).

# METADATA
# title: "A tip jar for the band"
# custom:
#   example:
#     id: "for-the-band"
#     title: "A tip jar for the band"
#     facts:
#       "charges-entry": false
#       "donations-to-group": false
#       alcohol: false
#       "member-supervising": true
#     expect: {allow: false, because: ["for-the-garden"]}
test_for_the_band if {
	answer := policy.decision with input as {"facts": {
		"charges-entry": false,
		"donations-to-group": false,
		"alcohol": false,
		"member-supervising": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"for-the-garden"}
}

# Example: A wine tasting
# It is free, and nothing is sold, any donations go to the garden,
# there will be alcohol, and a garden volunteer supervises it.
# The answer should be no, because of (c).

# METADATA
# title: "A wine tasting"
# custom:
#   example:
#     id: "wine-tasting"
#     title: "A wine tasting"
#     facts:
#       "charges-entry": false
#       "donations-to-group": true
#       alcohol: true
#       "member-supervising": true
#     expect: {allow: false, because: ["sober"]}
test_wine_tasting if {
	answer := policy.decision with input as {"facts": {
		"charges-entry": false,
		"donations-to-group": true,
		"alcohol": true,
		"member-supervising": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"sober"}
}

# Example: Nobody from the garden there
# It is free, and nothing is sold, any donations go to the garden,
# there will be no alcohol, and nobody from the garden supervises it.
# The answer should be no, because of (d).

# METADATA
# title: "Nobody from the garden there"
# custom:
#   example:
#     id: "unsupervised"
#     title: "Nobody from the garden there"
#     facts:
#       "charges-entry": false
#       "donations-to-group": true
#       alcohol: false
#       "member-supervising": false
#     expect: {allow: false, because: ["supervised"]}
test_unsupervised if {
	answer := policy.decision with input as {"facts": {
		"charges-entry": false,
		"donations-to-group": true,
		"alcohol": false,
		"member-supervising": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"supervised"}
}

# What it allows in "A free spring painting class, a member supervising",
# nothing these documents follow refuses outright in the standard it answers.
test_painting_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"charges-entry": false,
		"donations-to-group": true,
		"alcohol": false,
		"member-supervising": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["an-event-proposal"].decision`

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
