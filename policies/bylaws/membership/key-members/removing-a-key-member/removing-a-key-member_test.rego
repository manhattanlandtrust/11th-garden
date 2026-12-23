# The examples of Removing a key member, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["removing-a-key-member_test"]

import data.handbook["11th.garden"].policies["removing-a-key-member"] as policy
import data.org.fairgarden.membership.policies["reduced-membership"] as standard
import rego.v1

# Example: A key member for three years
# The time since they became a key member is 36 months.
# The answer should be yes.

# METADATA
# title: "A key member for three years"
# custom:
#   example:
#     id: "three-years"
#     title: "A key member for three years"
#     facts: {"months-since-reduced": 36}
#     expect: {allow: true}
test_three_years if {
	answer := policy.decision with input as {"facts": {"months-since-reduced": 36}}
	answer.allow == true
}

# Example: A key member for two years
# The time since they became a key member is 24 months.
# The answer should be yes.

# METADATA
# title: "A key member for two years"
# custom:
#   example:
#     id: "two-years"
#     title: "A key member for two years"
#     facts: {"months-since-reduced": 24}
#     expect: {allow: true}
test_two_years if {
	answer := policy.decision with input as {"facts": {"months-since-reduced": 24}}
	answer.allow == true
}

# Example: A key member for six months
# The time since they became a key member is 6 months.
# The answer should be no.

# METADATA
# title: "A key member for six months"
# custom:
#   example:
#     id: "six-months"
#     title: "A key member for six months"
#     facts: {"months-since-reduced": 6}
#     expect: {allow: false, because: ["two-years"]}
test_six_months if {
	answer := policy.decision with input as {"facts": {"months-since-reduced": 6}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-years"}
}

# What it allows in "A key member for three years",
# nothing these documents follow refuses outright in the standard it answers.
test_three_years_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"months-since-reduced": 36}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A key member for two years",
# nothing these documents follow refuses outright in the standard it answers.
test_two_years_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"months-since-reduced": 24}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["removing-a-key-member"].decision`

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
