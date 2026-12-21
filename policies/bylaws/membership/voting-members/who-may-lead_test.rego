# The examples of Who may lead, and have a plot, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["who-may-lead_test"]

import data.handbook["11th.garden"].policies["who-may-lead"] as policy
import data.org.fairgarden.membership.policies.leadership as standard
import rego.v1

# Example: A full member standing for Secretary
# The kind of member they are is a full member.
# The answer should be yes.

# METADATA
# title: "A full member standing for Secretary"
# custom:
#   example:
#     id: "a-full-member"
#     title: "A full member standing for Secretary"
#     facts: {kind: "full"}
#     expect: {allow: true}
test_a_full_member if {
	answer := policy.decision with input as {"facts": {"kind": "full"}}
	answer.allow == true
}

# Example: A new member asking to chair Events
# The kind of member they are is a new member, a Sapling.
# The answer should be no.

# METADATA
# title: "A new member asking to chair Events"
# custom:
#   example:
#     id: "a-seedling"
#     title: "A new member asking to chair Events"
#     facts: {kind: "new"}
#     expect: {allow: false, because: ["full"]}
test_a_seedling if {
	answer := policy.decision with input as {"facts": {"kind": "new"}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"full"}
}

# What it allows in "A full member standing for Secretary",
# nothing these documents follow refuses outright in the standard it answers.
test_a_full_member_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"kind": "full"}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["who-may-lead"].decision`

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
