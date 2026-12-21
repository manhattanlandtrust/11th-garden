# The examples of Vetoing the members’ decision, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["vetoing-a-decision_test"]

import data.handbook["11th.garden"].policies["vetoing-a-decision"] as policy
import data.org.fairgarden.meetings.policies.veto as standard
import rego.v1

# Example: Six of eight vote to veto
# The number of the Executive Body voting to veto is 6 (75%)
# and the number on the Executive Body is 8.
# The answer should be yes.

# METADATA
# title: "Six of eight vote to veto"
# custom:
#   example:
#     id: "six-of-eight"
#     title: "Six of eight vote to veto"
#     facts: {"votes-for": 6, "executive-members": 8}
#     expect: {allow: true}
test_six_of_eight if {
	answer := policy.decision with input as {"facts": {"votes-for": 6, "executive-members": 8}}
	answer.allow == true
}

# Example: Five of eight vote to veto
# The number of the Executive Body voting to veto is 5 (62.5%)
# and the number on the Executive Body is 8.
# The answer should be no.

# METADATA
# title: "Five of eight vote to veto"
# custom:
#   example:
#     id: "five-of-eight"
#     title: "Five of eight vote to veto"
#     facts: {"votes-for": 5, "executive-members": 8}
#     expect: {allow: false, because: ["three-quarters"]}
test_five_of_eight if {
	answer := policy.decision with input as {"facts": {"votes-for": 5, "executive-members": 8}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three-quarters"}
}

# What it allows in "Six of eight vote to veto", nothing these documents follow
# refuses outright in the standard it answers.
test_six_of_eight_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"votes-for": 6, "executive-members": 8}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["vetoing-a-decision"].decision`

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
