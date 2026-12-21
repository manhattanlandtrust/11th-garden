# The examples of Keeping a key, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook["11th.garden"].tests["keeping-a-key_test"]

import data.handbook["11th.garden"].policies["keeping-a-key"] as policy
import data.org.fairgarden.operations.policies["key-care"] as standard
import rego.v1

# Example: A key kept safe for years
# They have kept it to themselves, they never lost a key,
# and they have not paid for the lost key.
# The answer should be yes.

# METADATA
# title: "A key kept safe for years"
# custom:
#   example:
#     id: "kept"
#     title: "A key kept safe for years"
#     facts:
#       "copied-or-handed-on": false
#       "lost-one": false
#       "paid-for-lost": false
#     expect: {allow: true}
test_kept if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"lost-one": false,
		"paid-for-lost": false,
	}}
	answer.allow == true
}

# Example: A copy made for a roommate
# They copied it, or gave it to someone, they never lost a key,
# and they have not paid for the lost key.
# The answer should be no, because of (a).

# METADATA
# title: "A copy made for a roommate"
# custom:
#   example:
#     id: "copied"
#     title: "A copy made for a roommate"
#     facts:
#       "copied-or-handed-on": true
#       "lost-one": false
#       "paid-for-lost": false
#     expect: {allow: false, because: ["not-copied"]}
test_copied if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": true,
		"lost-one": false,
		"paid-for-lost": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-copied"}
}

# Example: Lost one, and paid for it
# They have kept it to themselves, they lost a key,
# and they paid for the lost key.
# The answer should be yes.

# METADATA
# title: "Lost one, and paid for it"
# custom:
#   example:
#     id: "paid"
#     title: "Lost one, and paid for it"
#     facts:
#       "copied-or-handed-on": false
#       "lost-one": true
#       "paid-for-lost": true
#     expect: {allow: true}
test_paid if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"lost-one": true,
		"paid-for-lost": true,
	}}
	answer.allow == true
}

# Example: Lost one, and will not pay
# They have kept it to themselves, they lost a key,
# and they have not paid for the lost key.
# The answer should be no, because of (b).

# METADATA
# title: "Lost one, and will not pay"
# custom:
#   example:
#     id: "unpaid"
#     title: "Lost one, and will not pay"
#     facts:
#       "copied-or-handed-on": false
#       "lost-one": true
#       "paid-for-lost": false
#     expect: {allow: false, because: ["lost-paid-for"]}
test_unpaid if {
	answer := policy.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"lost-one": true,
		"paid-for-lost": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"lost-paid-for"}
}

# What it allows in "A key kept safe for years", nothing these documents follow
# refuses outright in the standard it answers.
test_kept_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"lost-one": false,
		"paid-for-lost": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Lost one, and paid for it", nothing these documents follow
# refuses outright in the standard it answers.
test_paid_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"copied-or-handed-on": false,
		"lost-one": true,
		"paid-for-lost": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["keeping-a-key"].decision`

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
