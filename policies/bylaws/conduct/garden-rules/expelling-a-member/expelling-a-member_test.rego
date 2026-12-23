# The examples of Expelling a member, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["expelling-a-member_test"]

import data.handbook["11th.garden"].policies["expelling-a-member"] as policy
import data.org.fairgarden.membership.policies.expulsion as standard
import rego.v1

# Example: Repeated harassment, and the members agree
# They stole nothing, they harassed or abused another member,
# they raised no money without permission, they reported the results of any
# money they raised, and the membership agreed by consensus.
# The answer should be yes.

# METADATA
# title: "Repeated harassment, and the members agree"
# custom:
#   example:
#     id: "harassment"
#     title: "Repeated harassment, and the members agree"
#     facts:
#       stole: false
#       harassed: true
#       "raised-money-unapproved": false
#       "results-unreported": false
#       consensus: true
#     expect: {allow: true}
test_harassment if {
	answer := policy.decision with input as {"facts": {
		"stole": false,
		"harassed": true,
		"raised-money-unapproved": false,
		"results-unreported": false,
		"consensus": true,
	}}
	answer.allow == true
}

# Example: Caught taking the garden’s tools home
# They stole in the garden, they harassed nobody,
# they raised no money without permission, they reported the results of any
# money they raised, and the membership did not agree.
# The answer should be yes.

# METADATA
# title: "Caught taking the garden’s tools home"
# custom:
#   example:
#     id: "stealing"
#     title: "Caught taking the garden’s tools home"
#     facts:
#       stole: true
#       harassed: false
#       "raised-money-unapproved": false
#       "results-unreported": false
#       consensus: false
#     expect: {allow: true}
test_stealing if {
	answer := policy.decision with input as {"facts": {
		"stole": true,
		"harassed": false,
		"raised-money-unapproved": false,
		"results-unreported": false,
		"consensus": false,
	}}
	answer.allow == true
}

# Example: A bake sale in the garden’s name, never reported
# They stole nothing, they harassed nobody, they raised no money without
# permission, they raised money in the garden’s name
# and did not report the results, and the membership did not agree.
# The answer should be yes.

# METADATA
# title: "A bake sale in the garden’s name, never reported"
# custom:
#   example:
#     id: "unreported"
#     title: "A bake sale in the garden’s name, never reported"
#     facts:
#       stole: false
#       harassed: false
#       "raised-money-unapproved": false
#       "results-unreported": true
#       consensus: false
#     expect: {allow: true}
test_unreported if {
	answer := policy.decision with input as {"facts": {
		"stole": false,
		"harassed": false,
		"raised-money-unapproved": false,
		"results-unreported": true,
		"consensus": false,
	}}
	answer.allow == true
}

# Example: Dues a month late
# They stole nothing, they harassed nobody, they raised no money without
# permission, they reported the results of any money they raised,
# and the membership agreed by consensus.
# The answer should be no, because of (a).

# METADATA
# title: "Dues a month late"
# custom:
#   example:
#     id: "late-dues"
#     title: "Dues a month late"
#     facts:
#       stole: false
#       harassed: false
#       "raised-money-unapproved": false
#       "results-unreported": false
#       consensus: true
#     expect: {allow: false, because: ["cause"]}
test_late_dues if {
	answer := policy.decision with input as {"facts": {
		"stole": false,
		"harassed": false,
		"raised-money-unapproved": false,
		"results-unreported": false,
		"consensus": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cause"}
}

# Example: Harassment, and the members are split
# They stole nothing, they harassed or abused another member,
# they raised no money without permission, they reported the results of any
# money they raised, and the membership did not agree.
# The answer should be no, because of (b).

# METADATA
# title: "Harassment, and the members are split"
# custom:
#   example:
#     id: "split"
#     title: "Harassment, and the members are split"
#     facts:
#       stole: false
#       harassed: true
#       "raised-money-unapproved": false
#       "results-unreported": false
#       consensus: false
#     expect: {allow: false, because: ["consensus"]}
test_split if {
	answer := policy.decision with input as {"facts": {
		"stole": false,
		"harassed": true,
		"raised-money-unapproved": false,
		"results-unreported": false,
		"consensus": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"consensus"}
}

# What it allows in "Repeated harassment, and the members agree",
# nothing these documents follow refuses outright in the standard it answers.
test_harassment_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"stole": false,
		"harassed": true,
		"raised-money-unapproved": false,
		"results-unreported": false,
		"consensus": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Caught taking the garden’s tools home",
# nothing these documents follow refuses outright in the standard it answers.
test_stealing_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"stole": true,
		"harassed": false,
		"raised-money-unapproved": false,
		"results-unreported": false,
		"consensus": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A bake sale in the garden’s name, never reported",
# nothing these documents follow refuses outright in the standard it answers.
test_unreported_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"stole": false,
		"harassed": false,
		"raised-money-unapproved": false,
		"results-unreported": true,
		"consensus": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["expelling-a-member"].decision`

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
