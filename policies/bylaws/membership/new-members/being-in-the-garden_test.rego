# The examples of Being in the garden, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook["11th.garden"].tests["being-in-the-garden_test"]

import data.handbook["11th.garden"].policies["being-in-the-garden"] as policy
import data.org.fairgarden.membership.policies.access as standard
import rego.v1

# Example: A neighbor on a Sunday afternoon
# It is during posted hours, they hold no key, and no member with a key is
# with them.
# The answer should be yes.

# METADATA
# title: "A neighbor on a Sunday afternoon"
# custom:
#   example:
#     id: "open-hours"
#     title: "A neighbor on a Sunday afternoon"
#     facts: {"during-open-hours": true, "has-a-key": false, "is-member": false}
#     expect: {allow: true}
test_open_hours if {
	answer := policy.decision with input as {"facts": {
		"during-open-hours": true,
		"has-a-key": false,
		"is-member": false,
	}}
	answer.allow == true
}

# Example: A new member after hours, with their sponsor
# It is outside posted hours, they hold no key, and a member with a key is
# with them.
# The answer should be yes.

# METADATA
# title: "A new member after hours, with their sponsor"
# custom:
#   example:
#     id: "with-sponsor"
#     title: "A new member after hours, with their sponsor"
#     facts: {"during-open-hours": false, "has-a-key": false, "is-member": true}
#     expect: {allow: true}
test_with_sponsor if {
	answer := policy.decision with input as {"facts": {
		"during-open-hours": false,
		"has-a-key": false,
		"is-member": true,
	}}
	answer.allow == true
}

# Example: A visitor alone after hours
# It is outside posted hours, they hold no key, and no member with a key is
# with them.
# The answer should be no.

# METADATA
# title: "A visitor alone after hours"
# custom:
#   example:
#     id: "alone-after-hours"
#     title: "A visitor alone after hours"
#     facts:
#       "during-open-hours": false
#       "has-a-key": false
#       "is-member": false
#     expect: {allow: false, because: ["open-or-with-a-member"]}
test_alone_after_hours if {
	answer := policy.decision with input as {"facts": {
		"during-open-hours": false,
		"has-a-key": false,
		"is-member": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"open-or-with-a-member"}
}

# What it allows in "A neighbor on a Sunday afternoon",
# nothing these documents follow refuses outright in the standard it answers.
test_open_hours_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"during-open-hours": true,
		"has-a-key": false,
		"is-member": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A new member after hours, with their sponsor",
# nothing these documents follow refuses outright in the standard it answers.
test_with_sponsor_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"during-open-hours": false,
		"has-a-key": false,
		"is-member": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["being-in-the-garden"].decision`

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
