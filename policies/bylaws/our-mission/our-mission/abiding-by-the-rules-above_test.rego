# The examples of Keeping to the rules above the garden’s own, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["abiding-by-the-rules-above_test"]

import data.handbook["11th.garden"].policies["abiding-by-the-rules-above"] as policy
import data.org.fairgarden.procedure.policies.compliance as standard
import rego.v1

# Example: A plant sale, as MLT and the city allow
# It keeps to these by-laws, it keeps to the MLT license agreement,
# and it keeps to the city’s, the state’s and federal law.
# The answer should be yes.

# METADATA
# title: "A plant sale, as MLT and the city allow"
# custom:
#   example:
#     id: "a-plant-sale"
#     title: "A plant sale, as MLT and the city allow"
#     facts: {"keeps-the-bylaws": true, "keeps-the-license": true, lawful: true}
#     expect: {allow: true}
test_a_plant_sale if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-bylaws": true,
		"keeps-the-license": true,
		"lawful": true,
	}}
	answer.allow == true
}

# Example: A vote outside a meeting
# It goes against these by-laws, it keeps to the MLT license agreement,
# and it keeps to the city’s, the state’s and federal law.
# The answer should be no, because of (a).

# METADATA
# title: "A vote outside a meeting"
# custom:
#   example:
#     id: "against-the-bylaws"
#     title: "A vote outside a meeting"
#     facts:
#       "keeps-the-bylaws": false
#       "keeps-the-license": true
#       lawful: true
#     expect: {allow: false, because: ["by-laws"]}
test_against_the_bylaws if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-bylaws": false,
		"keeps-the-license": true,
		"lawful": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"by-laws"}
}

# Example: A new shed nobody at MLT approved
# It keeps to these by-laws, it goes against the MLT license agreement,
# and it keeps to the city’s, the state’s and federal law.
# The answer should be no, because of (b).

# METADATA
# title: "A new shed nobody at MLT approved"
# custom:
#   example:
#     id: "a-new-shed"
#     title: "A new shed nobody at MLT approved"
#     facts:
#       "keeps-the-bylaws": true
#       "keeps-the-license": false
#       lawful: true
#     expect: {allow: false, because: ["license"]}
test_a_new_shed if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-bylaws": true,
		"keeps-the-license": false,
		"lawful": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"license"}
}

# Example: An amplified band without a sound permit
# It keeps to these by-laws, it keeps to the MLT license agreement,
# and it breaks a law.
# The answer should be no, because of (c).

# METADATA
# title: "An amplified band without a sound permit"
# custom:
#   example:
#     id: "unpermitted-band"
#     title: "An amplified band without a sound permit"
#     facts:
#       "keeps-the-bylaws": true
#       "keeps-the-license": true
#       lawful: false
#     expect: {allow: false, because: ["lawful"]}
test_unpermitted_band if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-bylaws": true,
		"keeps-the-license": true,
		"lawful": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"lawful"}
}

# What it allows in "A plant sale, as MLT and the city allow",
# nothing these documents follow refuses outright in the standard it answers.
test_a_plant_sale_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"keeps-the-bylaws": true,
		"keeps-the-license": true,
		"lawful": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["abiding-by-the-rules-above"].decision`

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
