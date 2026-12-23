# The examples of Collecting dues, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["collecting-dues_test"]

import data.handbook["11th.garden"].policies["collecting-dues"] as policy
import data.org.fairgarden.membership.policies["dues-collection"] as standard
import rego.v1

# Example: Paid in March
# They are collected in March and no other arrangements were made.
# The answer should be yes.

# METADATA
# title: "Paid in March"
# custom:
#   example:
#     id: "in-collection-month"
#     title: "Paid in March"
#     facts: {"in-collection-month": true, "arranged-otherwise": false}
#     expect: {allow: true}
test_in_collection_month if {
	answer := policy.decision with input as {"facts": {"in-collection-month": true, "arranged-otherwise": false}}
	answer.allow == true
}

# Example: Paid in May, as agreed
# They are collected in another month and other arrangements were made.
# The answer should be yes.

# METADATA
# title: "Paid in May, as agreed"
# custom:
#   example:
#     id: "arranged"
#     title: "Paid in May, as agreed"
#     facts: {"in-collection-month": false, "arranged-otherwise": true}
#     expect: {allow: true}
test_arranged if {
	answer := policy.decision with input as {"facts": {"in-collection-month": false, "arranged-otherwise": true}}
	answer.allow == true
}

# Example: Asked for in June out of the blue
# They are collected in another month and no other arrangements were made.
# The answer should be no.

# METADATA
# title: "Asked for in June out of the blue"
# custom:
#   example:
#     id: "june"
#     title: "Asked for in June out of the blue"
#     facts: {"in-collection-month": false, "arranged-otherwise": false}
#     expect: {allow: false, because: ["march"]}
test_june if {
	answer := policy.decision with input as {"facts": {"in-collection-month": false, "arranged-otherwise": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"march"}
}

# What it allows in "Paid in March", nothing these documents follow refuses
# outright in the standard it answers.
test_in_collection_month_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-collection-month": true,
		"arranged-otherwise": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Paid in May, as agreed", nothing these documents follow
# refuses outright in the standard it answers.
test_arranged_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-collection-month": false,
		"arranged-otherwise": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["collecting-dues"].decision`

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
