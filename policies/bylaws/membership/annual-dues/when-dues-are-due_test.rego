# The examples of When dues are due, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["when-dues-are-due_test"]

import data.handbook["11th.garden"].policies["when-dues-are-due"] as policy
import data.org.fairgarden.membership.policies["dues-timing"] as standard
import rego.v1

# Example: Five weeks after applying
# The time since they filled out their application is 31 days.
# The answer should be yes.

# METADATA
# title: "Five weeks after applying"
# custom:
#   example:
#     id: "five-weeks"
#     title: "Five weeks after applying"
#     facts: {"days-since-joining": 31}
#     expect: {allow: true}
test_five_weeks if {
	answer := policy.decision with input as {"facts": {"days-since-joining": 31}}
	answer.allow == true
}

# Example: Two weeks after applying
# The time since they filled out their application is 14 days.
# The answer should be no.

# METADATA
# title: "Two weeks after applying"
# custom:
#   example:
#     id: "trial"
#     title: "Two weeks after applying"
#     facts: {"days-since-joining": 14}
#     expect: {allow: false, because: ["a-month-on"]}
test_trial if {
	answer := policy.decision with input as {"facts": {"days-since-joining": 14}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"a-month-on"}
}

# What it allows in "Five weeks after applying", nothing these documents follow
# refuses outright in the standard it answers.
test_five_weeks_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"days-since-joining": 31}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["when-dues-are-due"].decision`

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
