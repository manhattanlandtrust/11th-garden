# The examples of Creating a committee, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["creating-a-committee_test"]

import data.handbook["11th.garden"].policies["creating-a-committee"] as policy
import data.org.fairgarden.procedure.policies["committee-creation"] as standard
import rego.v1

# Example: A beautification committee, voted nine to three
# The number of votes for it is 9 (75%), the number of votes cast is 12,
# and its head would not sit on the Executive Body.
# The answer should be yes.

# METADATA
# title: "A beautification committee, voted nine to three"
# custom:
#   example:
#     id: "beautification"
#     title: "A beautification committee, voted nine to three"
#     facts: {"votes-for": 9, "votes-cast": 12, "head-on-the-executive": false}
#     expect: {allow: true}
test_beautification if {
	answer := policy.decision with input as {"facts": {
		"votes-for": 9,
		"votes-cast": 12,
		"head-on-the-executive": false,
	}}
	answer.allow == true
}

# Example: Six for and six against
# The number of votes for it is 6 (50%), the number of votes cast is 12,
# and its head would not sit on the Executive Body.
# The answer should be no, because of (a).

# METADATA
# title: "Six for and six against"
# custom:
#   example:
#     id: "tied"
#     title: "Six for and six against"
#     facts: {"votes-for": 6, "votes-cast": 12, "head-on-the-executive": false}
#     expect: {allow: false, because: ["majority"]}
test_tied if {
	answer := policy.decision with input as {"facts": {
		"votes-for": 6,
		"votes-cast": 12,
		"head-on-the-executive": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# Example: A committee whose head joins the Executive Body
# The number of votes for it is 9 (75%), the number of votes cast is 12,
# and its head would sit on the Executive Body.
# The answer should be no, because of (b).

# METADATA
# title: "A committee whose head joins the Executive Body"
# custom:
#   example:
#     id: "a-fifth-head"
#     title: "A committee whose head joins the Executive Body"
#     facts: {"votes-for": 9, "votes-cast": 12, "head-on-the-executive": true}
#     expect: {allow: false, because: ["not-on-the-executive"]}
test_a_fifth_head if {
	answer := policy.decision with input as {"facts": {"votes-for": 9, "votes-cast": 12, "head-on-the-executive": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-on-the-executive"}
}

# What it allows in "A beautification committee, voted nine to three",
# nothing these documents follow refuses outright in the standard it answers.
test_beautification_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"votes-for": 9,
		"votes-cast": 12,
		"head-on-the-executive": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["creating-a-committee"].decision`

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
