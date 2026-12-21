# The examples of What the garden allows, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["what-the-garden-allows_test"]

import data.handbook["11th.garden"].policies["what-the-garden-allows"] as policy
import data.org.fairgarden.operations.policies["space-use"] as standard
import rego.v1

# Example: Reading on a bench
# It leaves no trash behind, it takes nothing that is not theirs,
# it involves no alcohol or illegal substance, it is quiet,
# and it is cordial and respectful.
# The answer should be yes.

# METADATA
# title: "Reading on a bench"
# custom:
#   example:
#     id: "reading"
#     title: "Reading on a bench"
#     facts:
#       litter: false
#       stealing: false
#       alcohol: false
#       loud: false
#       respectful: true
#     expect: {allow: true}
test_reading if {
	answer := policy.decision with input as {"facts": {
		"litter": false,
		"stealing": false,
		"alcohol": false,
		"loud": false,
		"respectful": true,
	}}
	answer.allow == true
}

# Example: Cups left on the benches
# It leaves refuse or litter, it takes nothing that is not theirs,
# it involves no alcohol or illegal substance, it is quiet,
# and it is cordial and respectful.
# The answer should be no, because of (a).

# METADATA
# title: "Cups left on the benches"
# custom:
#   example:
#     id: "cups"
#     title: "Cups left on the benches"
#     facts:
#       litter: true
#       stealing: false
#       alcohol: false
#       loud: false
#       respectful: true
#     expect: {allow: false, because: ["no-litter"]}
test_cups if {
	answer := policy.decision with input as {"facts": {
		"litter": true,
		"stealing": false,
		"alcohol": false,
		"loud": false,
		"respectful": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-litter"}
}

# Example: Cutting flowers from someone else’s plot
# It leaves no trash behind, it takes what is not theirs,
# it involves no alcohol or illegal substance, it is quiet,
# and it is cordial and respectful.
# The answer should be no, because of (b).

# METADATA
# title: "Cutting flowers from someone else’s plot"
# custom:
#   example:
#     id: "flowers"
#     title: "Cutting flowers from someone else’s plot"
#     facts:
#       litter: false
#       stealing: true
#       alcohol: false
#       loud: false
#       respectful: true
#     expect: {allow: false, because: ["no-stealing"]}
test_flowers if {
	answer := policy.decision with input as {"facts": {
		"litter": false,
		"stealing": true,
		"alcohol": false,
		"loud": false,
		"respectful": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-stealing"}
}

# Example: A bottle of wine at a picnic
# It leaves no trash behind, it takes nothing that is not theirs,
# it involves alcohol or an illegal substance, it is quiet,
# and it is cordial and respectful.
# The answer should be no, because of (c).

# METADATA
# title: "A bottle of wine at a picnic"
# custom:
#   example:
#     id: "wine"
#     title: "A bottle of wine at a picnic"
#     facts:
#       litter: false
#       stealing: false
#       alcohol: true
#       loud: false
#       respectful: true
#     expect: {allow: false, because: ["no-alcohol"]}
test_wine if {
	answer := policy.decision with input as {"facts": {
		"litter": false,
		"stealing": false,
		"alcohol": true,
		"loud": false,
		"respectful": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-alcohol"}
}

# Example: A speaker turned up
# It leaves no trash behind, it takes nothing that is not theirs,
# it involves no alcohol or illegal substance, it is loud music
# or unnecessary noise, and it is cordial and respectful.
# The answer should be no, because of (d).

# METADATA
# title: "A speaker turned up"
# custom:
#   example:
#     id: "speaker"
#     title: "A speaker turned up"
#     facts:
#       litter: false
#       stealing: false
#       alcohol: false
#       loud: true
#       respectful: true
#     expect: {allow: false, because: ["no-noise"]}
test_speaker if {
	answer := policy.decision with input as {"facts": {
		"litter": false,
		"stealing": false,
		"alcohol": false,
		"loud": true,
		"respectful": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-noise"}
}

# Example: Yelling at a neighbor
# It leaves no trash behind, it takes nothing that is not theirs,
# it involves no alcohol or illegal substance, it is quiet,
# and it is rude or harmful.
# The answer should be no, because of (e).

# METADATA
# title: "Yelling at a neighbor"
# custom:
#   example:
#     id: "yelling"
#     title: "Yelling at a neighbor"
#     facts:
#       litter: false
#       stealing: false
#       alcohol: false
#       loud: false
#       respectful: false
#     expect: {allow: false, because: ["respect"]}
test_yelling if {
	answer := policy.decision with input as {"facts": {
		"litter": false,
		"stealing": false,
		"alcohol": false,
		"loud": false,
		"respectful": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"respect"}
}

# What it allows in "Reading on a bench", nothing these documents follow refuses
# outright in the standard it answers.
test_reading_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"litter": false,
		"stealing": false,
		"alcohol": false,
		"loud": false,
		"respectful": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["what-the-garden-allows"].decision`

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
