# The examples of Who holds a key, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["who-holds-a-key_test"]

import data.handbook["11th.garden"].policies["who-holds-a-key"] as policy
import data.org.fairgarden.operations.policies["key-holding"] as standard
import rego.v1

# Example: A new member, sponsored and trained
# The kind of member they are is a new member, a Sapling
# and their sponsorship period is over.
# The answer should be yes.

# METADATA
# title: "A new member, sponsored and trained"
# custom:
#   example:
#     id: "a-sapling"
#     title: "A new member, sponsored and trained"
#     facts: {kind: "new", "sponsorship-done": true}
#     expect: {allow: true}
test_a_sapling if {
	answer := policy.decision with input as {"facts": {"kind": "new", "sponsorship-done": true}}
	answer.allow == true
}

# Example: A Sprout in their first month
# The kind of member they are is a Sprout, on probation
# and their sponsorship period is over.
# The answer should be no, because of (a).

# METADATA
# title: "A Sprout in their first month"
# custom:
#   example:
#     id: "a-sprout"
#     title: "A Sprout in their first month"
#     facts: {kind: "sprout", "sponsorship-done": true}
#     expect: {allow: false, because: ["kind"]}
test_a_sprout if {
	answer := policy.decision with input as {"facts": {"kind": "sprout", "sponsorship-done": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kind"}
}

# Example: A full member
# The kind of member they are is a full member and they are still in their
# sponsorship period.
# The answer should be yes.

# METADATA
# title: "A full member"
# custom:
#   example:
#     id: "a-full-member"
#     title: "A full member"
#     facts: {kind: "full", "sponsorship-done": false}
#     expect: {allow: true}
test_a_full_member if {
	answer := policy.decision with input as {"facts": {"kind": "full", "sponsorship-done": false}}
	answer.allow == true
}

# Example: A new member voted in last night
# The kind of member they are is a new member, a Sapling
# and they are still in their sponsorship period.
# The answer should be no, because of (b).

# METADATA
# title: "A new member voted in last night"
# custom:
#   example:
#     id: "just-voted"
#     title: "A new member voted in last night"
#     facts: {kind: "new", "sponsorship-done": false}
#     expect: {allow: false, because: ["sponsored"]}
test_just_voted if {
	answer := policy.decision with input as {"facts": {"kind": "new", "sponsorship-done": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"sponsored"}
}

# What it allows in "A new member, sponsored and trained",
# nothing these documents follow refuses outright in the standard it answers.
test_a_sapling_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"kind": "new", "sponsorship-done": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A full member", nothing these documents follow refuses
# outright in the standard it answers.
test_a_full_member_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"kind": "full",
		"sponsorship-done": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["who-holds-a-key"].decision`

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
