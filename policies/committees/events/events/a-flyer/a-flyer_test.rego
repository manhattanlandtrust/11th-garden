# The examples of A flyer, as tests: opa test shows whether the rules give the
# answers the organization says they should.
package handbook["11th.garden"].tests["a-flyer_test"]

import data.handbook["11th.garden"].policies["a-flyer"] as policy
import data.org.fairgarden.www.policies.flyers as standard
import rego.v1

# Example: The concert flyer, on blue paper
# It writes the name as 11th Street Community Garden, it is in a serif font,
# it prints in black ink only, its words can be changed in Google Drawings,
# and its margins, in inches is 0.5.
# The answer should be yes.

# METADATA
# title: "The concert flyer, on blue paper"
# custom:
#   example:
#     id: "concert"
#     title: "The concert flyer, on blue paper"
#     facts:
#       "name-written-right": true
#       serif: true
#       "black-ink": true
#       "text-editable": true
#       "margin-inches": 0.5
#     expect: {allow: true}
test_concert if {
	answer := policy.decision with input as {"facts": {
		"name-written-right": true,
		"serif": true,
		"black-ink": true,
		"text-editable": true,
		"margin-inches": 0.5,
	}}
	answer.allow == true
}

# Example: “Eleventh St. Garden”
# It writes the name some other way, it is in a serif font,
# it prints in black ink only, its words can be changed in Google Drawings,
# and its margins, in inches is 0.5.
# The answer should be no, because of (a).

# METADATA
# title: "“Eleventh St. Garden”"
# custom:
#   example:
#     id: "eleventh"
#     title: "“Eleventh St. Garden”"
#     facts:
#       "name-written-right": false
#       serif: true
#       "black-ink": true
#       "text-editable": true
#       "margin-inches": 0.5
#     expect: {allow: false, because: ["name"]}
test_eleventh if {
	answer := policy.decision with input as {"facts": {
		"name-written-right": false,
		"serif": true,
		"black-ink": true,
		"text-editable": true,
		"margin-inches": 0.5,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"name"}
}

# Example: In Arial
# It writes the name as 11th Street Community Garden,
# it is in a sans-serif font, it prints in black ink only,
# its words can be changed in Google Drawings, and its margins,
# in inches is 0.5.
# The answer should be no, because of (b).

# METADATA
# title: "In Arial"
# custom:
#   example:
#     id: "sans"
#     title: "In Arial"
#     facts:
#       "name-written-right": true
#       serif: false
#       "black-ink": true
#       "text-editable": true
#       "margin-inches": 0.5
#     expect: {allow: false, because: ["serif"]}
test_sans if {
	answer := policy.decision with input as {"facts": {
		"name-written-right": true,
		"serif": false,
		"black-ink": true,
		"text-editable": true,
		"margin-inches": 0.5,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"serif"}
}

# Example: A full-color flyer
# It writes the name as 11th Street Community Garden, it is in a serif font,
# it needs color ink, its words can be changed in Google Drawings,
# and its margins, in inches is 0.5.
# The answer should be no, because of (c).

# METADATA
# title: "A full-color flyer"
# custom:
#   example:
#     id: "color"
#     title: "A full-color flyer"
#     facts:
#       "name-written-right": true
#       serif: true
#       "black-ink": false
#       "text-editable": true
#       "margin-inches": 0.5
#     expect: {allow: false, because: ["black-ink"]}
test_color if {
	answer := policy.decision with input as {"facts": {
		"name-written-right": true,
		"serif": true,
		"black-ink": false,
		"text-editable": true,
		"margin-inches": 0.5,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"black-ink"}
}

# Example: Words baked into the picture
# It writes the name as 11th Street Community Garden, it is in a serif font,
# it prints in black ink only, its words are part of the image, and its margins,
# in inches is 0.5.
# The answer should be no, because of (d).

# METADATA
# title: "Words baked into the picture"
# custom:
#   example:
#     id: "flattened"
#     title: "Words baked into the picture"
#     facts:
#       "name-written-right": true
#       serif: true
#       "black-ink": true
#       "text-editable": false
#       "margin-inches": 0.5
#     expect: {allow: false, because: ["editable"]}
test_flattened if {
	answer := policy.decision with input as {"facts": {
		"name-written-right": true,
		"serif": true,
		"black-ink": true,
		"text-editable": false,
		"margin-inches": 0.5,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"editable"}
}

# Example: Printed to the edge
# It writes the name as 11th Street Community Garden, it is in a serif font,
# it prints in black ink only, its words can be changed in Google Drawings,
# and its margins, in inches is 0.
# The answer should be no, because of (e).

# METADATA
# title: "Printed to the edge"
# custom:
#   example:
#     id: "edge"
#     title: "Printed to the edge"
#     facts:
#       "name-written-right": true
#       serif: true
#       "black-ink": true
#       "text-editable": true
#       "margin-inches": 0
#     expect: {allow: false, because: ["margins"]}
test_edge if {
	answer := policy.decision with input as {"facts": {
		"name-written-right": true,
		"serif": true,
		"black-ink": true,
		"text-editable": true,
		"margin-inches": 0,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"margins"}
}

# What it allows in "The concert flyer, on blue paper",
# nothing these documents follow refuses outright in the standard it answers.
test_concert_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"name-written-right": true,
		"serif": true,
		"black-ink": true,
		"text-editable": true,
		"margin-inches": 0.5,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["a-flyer"].decision`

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
