# The examples of A photo to post, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["a-photo-to-post_test"]

import data.handbook["11th.garden"].policies["a-photo-to-post"] as policy
import data.org.fairgarden.www.policies.photos as standard
import rego.v1

# Example: A guitarist under the roses
# Nobody is caught awkwardly, it is tidy, the garden looks full,
# and it shows the garden surrounded by plants.
# The answer should be yes.

# METADATA
# title: "A guitarist under the roses"
# custom:
#   example:
#     id: "roses"
#     title: "A guitarist under the roses"
#     facts:
#       "awkward-faces": false
#       "clutter-in-frame": false
#       "empty-audience": false
#       "plants-in-frame": true
#     expect: {allow: true}
test_roses if {
	answer := policy.decision with input as {"facts": {
		"awkward-faces": false,
		"clutter-in-frame": false,
		"empty-audience": false,
		"plants-in-frame": true,
	}}
	answer.allow == true
}

# Example: Someone mid-bite
# Someone’s face is caught awkwardly, it is tidy, the garden looks full,
# and it shows the garden surrounded by plants.
# The answer should be no, because of (a).

# METADATA
# title: "Someone mid-bite"
# custom:
#   example:
#     id: "mid-bite"
#     title: "Someone mid-bite"
#     facts:
#       "awkward-faces": true
#       "clutter-in-frame": false
#       "empty-audience": false
#       "plants-in-frame": true
#     expect: {allow: false, because: ["flattering"]}
test_mid_bite if {
	answer := policy.decision with input as {"facts": {
		"awkward-faces": true,
		"clutter-in-frame": false,
		"empty-audience": false,
		"plants-in-frame": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"flattering"}
}

# Example: Cups on every table
# Nobody is caught awkwardly, there are cups, trash, phones,
# signs or clutter in it, the garden looks full, and it shows the garden
# surrounded by plants.
# The answer should be no, because of (b).

# METADATA
# title: "Cups on every table"
# custom:
#   example:
#     id: "cups"
#     title: "Cups on every table"
#     facts:
#       "awkward-faces": false
#       "clutter-in-frame": true
#       "empty-audience": false
#       "plants-in-frame": true
#     expect: {allow: false, because: ["tidy"]}
test_cups if {
	answer := policy.decision with input as {"facts": {
		"awkward-faces": false,
		"clutter-in-frame": true,
		"empty-audience": false,
		"plants-in-frame": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"tidy"}
}

# Example: Three people and empty chairs
# Nobody is caught awkwardly, it is tidy, the audience looks empty,
# or it is the same people again, and it shows the garden surrounded by plants.
# The answer should be no, because of (c).

# METADATA
# title: "Three people and empty chairs"
# custom:
#   example:
#     id: "empty"
#     title: "Three people and empty chairs"
#     facts:
#       "awkward-faces": false
#       "clutter-in-frame": false
#       "empty-audience": true
#       "plants-in-frame": true
#     expect: {allow: false, because: ["full"]}
test_empty if {
	answer := policy.decision with input as {"facts": {
		"awkward-faces": false,
		"clutter-in-frame": false,
		"empty-audience": true,
		"plants-in-frame": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"full"}
}

# Example: The band against a bare wall, no plants in sight
# Nobody is caught awkwardly, it is tidy, the garden looks full,
# and it shows no plants.
# The answer should be no, because of (d).

# METADATA
# title: "The band against a bare wall, no plants in sight"
# custom:
#   example:
#     id: "bare"
#     title: "The band against a bare wall, no plants in sight"
#     facts:
#       "awkward-faces": false
#       "clutter-in-frame": false
#       "empty-audience": false
#       "plants-in-frame": false
#     expect: {allow: false, because: ["green"]}
test_bare if {
	answer := policy.decision with input as {"facts": {
		"awkward-faces": false,
		"clutter-in-frame": false,
		"empty-audience": false,
		"plants-in-frame": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"green"}
}

# What it allows in "A guitarist under the roses",
# nothing these documents follow refuses outright in the standard it answers.
test_roses_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"awkward-faces": false,
		"clutter-in-frame": false,
		"empty-audience": false,
		"plants-in-frame": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["a-photo-to-post"].decision`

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
