# The examples of Items left in the garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["items-left-in-the-garden_test"]

import data.handbook["11th.garden"].policies["items-left-in-the-garden"] as policy
import data.org.fairgarden.operations.policies["abandoned-items"] as standard
import rego.v1

# Example: Broken chairs, three warnings, and a vote
# It was left overnight, the number of warnings given to whoever brought it is
# 3, and the members voted to remove it.
# The answer should be yes.

# METADATA
# title: "Broken chairs, three warnings, and a vote"
# custom:
#   example:
#     id: "old-chairs"
#     title: "Broken chairs, three warnings, and a vote"
#     facts: {"left-overnight": true, warnings: 3, "members-voted": true}
#     expect: {allow: true}
test_old_chairs if {
	answer := policy.decision with input as {"facts": {"left-overnight": true, "warnings": 3, "members-voted": true}}
	answer.allow == true
}

# Example: Brought in this morning
# It was not left overnight, the number of warnings given to whoever brought it
# is 3, and the members voted to remove it.
# The answer should be no, because of (a).

# METADATA
# title: "Brought in this morning"
# custom:
#   example:
#     id: "just-now"
#     title: "Brought in this morning"
#     facts: {"left-overnight": false, warnings: 3, "members-voted": true}
#     expect: {allow: false, because: ["overnight"]}
test_just_now if {
	answer := policy.decision with input as {"facts": {"left-overnight": false, "warnings": 3, "members-voted": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"overnight"}
}

# Example: Warned once
# It was left overnight, the number of warnings given to whoever brought it is
# 1, and the members voted to remove it.
# The answer should be no, because of (b).

# METADATA
# title: "Warned once"
# custom:
#   example:
#     id: "one-warning"
#     title: "Warned once"
#     facts: {"left-overnight": true, warnings: 1, "members-voted": true}
#     expect: {allow: false, because: ["warned"]}
test_one_warning if {
	answer := policy.decision with input as {"facts": {"left-overnight": true, "warnings": 1, "members-voted": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"warned"}
}

# Example: One member decided alone
# It was left overnight, the number of warnings given to whoever brought it is
# 3, and the members have not voted on it.
# The answer should be no, because of (c).

# METADATA
# title: "One member decided alone"
# custom:
#   example:
#     id: "one-member"
#     title: "One member decided alone"
#     facts: {"left-overnight": true, warnings: 3, "members-voted": false}
#     expect: {allow: false, because: ["voted"]}
test_one_member if {
	answer := policy.decision with input as {"facts": {"left-overnight": true, "warnings": 3, "members-voted": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted"}
}

# What it allows in "Broken chairs, three warnings, and a vote",
# nothing these documents follow refuses outright in the standard it answers.
test_old_chairs_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"left-overnight": true,
		"warnings": 3,
		"members-voted": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["items-left-in-the-garden"].decision`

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
