# The examples of Becoming a Friend of the garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["becoming-a-friend_test"]

import data.handbook["11th.garden"].policies["becoming-a-friend"] as policy
import data.org.fairgarden.membership.policies.friends as standard
import rego.v1

# Example: A neighbor who donates compost, voted in
# The members voted them in at a monthly meeting.
# The answer should be yes.

# METADATA
# title: "A neighbor who donates compost, voted in"
# custom:
#   example:
#     id: "voted-in"
#     title: "A neighbor who donates compost, voted in"
#     facts: {"members-voted": true}
#     expect: {allow: true}
test_voted_in if {
	answer := policy.decision with input as {"facts": {"members-voted": true}}
	answer.allow == true
}

# Example: A neighbor who asked, before the meeting
# The members have not voted on them.
# The answer should be no.

# METADATA
# title: "A neighbor who asked, before the meeting"
# custom:
#   example:
#     id: "asked-only"
#     title: "A neighbor who asked, before the meeting"
#     facts: {"members-voted": false}
#     expect: {allow: false, because: ["voted"]}
test_asked_only if {
	answer := policy.decision with input as {"facts": {"members-voted": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted"}
}

# What it allows in "A neighbor who donates compost, voted in",
# nothing these documents follow refuses outright in the standard it answers.
test_voted_in_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"members-voted": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["becoming-a-friend"].decision`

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
