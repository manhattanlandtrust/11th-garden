# The examples of Taking part in a meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["taking-part-in-a-meeting_test"]

import data.handbook["11th.garden"].policies["taking-part-in-a-meeting"] as policy
import data.org.fairgarden.meetings.policies.participation as standard
import rego.v1

# Example: A visitor raising a question about the compost
# They keep to the posted garden rules.
# The answer should be yes.

# METADATA
# title: "A visitor raising a question about the compost"
# custom:
#   example:
#     id: "a-visitor"
#     title: "A visitor raising a question about the compost"
#     facts: {"follows-posted-rules": true}
#     expect: {allow: true}
test_a_visitor if {
	answer := policy.decision with input as {"facts": {"follows-posted-rules": true}}
	answer.allow == true
}

# Example: A visitor shouting over others
# They are breaking the posted garden rules.
# The answer should be no.

# METADATA
# title: "A visitor shouting over others"
# custom:
#   example:
#     id: "shouting"
#     title: "A visitor shouting over others"
#     facts: {"follows-posted-rules": false}
#     expect: {allow: false, because: ["reads-the-rules"]}
test_shouting if {
	answer := policy.decision with input as {"facts": {"follows-posted-rules": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reads-the-rules"}
}

# What it allows in "A visitor raising a question about the compost",
# nothing these documents follow refuses outright in the standard it answers.
test_a_visitor_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"follows-posted-rules": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["taking-part-in-a-meeting"].decision`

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
