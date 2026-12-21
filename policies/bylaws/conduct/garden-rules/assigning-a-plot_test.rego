# The examples of Assigning a plot, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["assigning-a-plot_test"]

import data.handbook["11th.garden"].policies["assigning-a-plot"] as policy
import data.org.fairgarden.operations.policies["resource-allocation"] as standard
import rego.v1

# Example: The next full member on the list, approved
# They are a full member, they are the next name on the waiting list,
# and the Executive Body approved it.
# The answer should be yes.

# METADATA
# title: "The next full member on the list, approved"
# custom:
#   example:
#     id: "next-on-the-list"
#     title: "The next full member on the list, approved"
#     facts:
#       "eligible-for-it": true
#       "next-in-line": true
#       "resource-approved": true
#     expect: {allow: true}
test_next_on_the_list if {
	answer := policy.decision with input as {"facts": {
		"eligible-for-it": true,
		"next-in-line": true,
		"resource-approved": true,
	}}
	answer.allow == true
}

# Example: A new member asking for a plot
# They are not a full member, they are the next name on the waiting list,
# and the Executive Body approved it.
# The answer should be no, because of (a).

# METADATA
# title: "A new member asking for a plot"
# custom:
#   example:
#     id: "a-seedling"
#     title: "A new member asking for a plot"
#     facts:
#       "eligible-for-it": false
#       "next-in-line": true
#       "resource-approved": true
#     expect: {allow: false, because: ["full"]}
test_a_seedling if {
	answer := policy.decision with input as {"facts": {
		"eligible-for-it": false,
		"next-in-line": true,
		"resource-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"full"}
}

# Example: Given a plot by a friend who is leaving
# They are a full member, someone is ahead of them on the waiting list,
# and the Executive Body approved it.
# The answer should be no, because of (b).

# METADATA
# title: "Given a plot by a friend who is leaving"
# custom:
#   example:
#     id: "handed-on"
#     title: "Given a plot by a friend who is leaving"
#     facts:
#       "eligible-for-it": true
#       "next-in-line": false
#       "resource-approved": true
#     expect: {allow: false, because: ["next"]}
test_handed_on if {
	answer := policy.decision with input as {"facts": {
		"eligible-for-it": true,
		"next-in-line": false,
		"resource-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"next"}
}

# Example: Taken before the Executive Body met
# They are a full member, they are the next name on the waiting list,
# and the Executive Body has not approved it.
# The answer should be no, because of (c).

# METADATA
# title: "Taken before the Executive Body met"
# custom:
#   example:
#     id: "unapproved"
#     title: "Taken before the Executive Body met"
#     facts:
#       "eligible-for-it": true
#       "next-in-line": true
#       "resource-approved": false
#     expect: {allow: false, because: ["approved"]}
test_unapproved if {
	answer := policy.decision with input as {"facts": {
		"eligible-for-it": true,
		"next-in-line": true,
		"resource-approved": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "The next full member on the list, approved",
# nothing these documents follow refuses outright in the standard it answers.
test_next_on_the_list_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"eligible-for-it": true,
		"next-in-line": true,
		"resource-approved": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["assigning-a-plot"].decision`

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
