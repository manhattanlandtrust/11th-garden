# The examples of Room for another full member, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["room-for-a-full-member_test"]

import data.handbook["11th.garden"].policies["room-for-a-full-member"] as policy
import data.org.fairgarden.growth.policies["member-limit"] as standard
import rego.v1

# Example: With 20 full members
# The number of full members already is 20.
# The answer should be yes.

# METADATA
# title: "With 20 full members"
# custom:
#   example:
#     id: "twenty-members"
#     title: "With 20 full members"
#     facts: {members: 20}
#     expect: {allow: true}
test_twenty_members if {
	answer := policy.decision with input as {"facts": {"members": 20}}
	answer.allow == true
}

# Example: The 36th full member
# The number of full members already is 35.
# The answer should be yes.

# METADATA
# title: "The 36th full member"
# custom:
#   example:
#     id: "the-last-place"
#     title: "The 36th full member"
#     facts: {members: 35}
#     expect: {allow: true}
test_the_last_place if {
	answer := policy.decision with input as {"facts": {"members": 35}}
	answer.allow == true
}

# Example: With 36 full members already
# The number of full members already is 36.
# The answer should be no.

# METADATA
# title: "With 36 full members already"
# custom:
#   example:
#     id: "full-up"
#     title: "With 36 full members already"
#     facts: {members: 36}
#     expect: {allow: false, because: ["room"]}
test_full_up if {
	answer := policy.decision with input as {"facts": {"members": 36}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"room"}
}

# What it allows in "With 20 full members", nothing these documents follow
# refuses outright in the standard it answers.
test_twenty_members_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"members": 20}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "The 36th full member", nothing these documents follow
# refuses outright in the standard it answers.
test_the_last_place_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"members": 35}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["room-for-a-full-member"].decision`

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
