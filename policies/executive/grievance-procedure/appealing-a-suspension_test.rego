# The examples of Appealing a suspension, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["appealing-a-suspension_test"]

import data.handbook["11th.garden"].policies["appealing-a-suspension"] as policy
import data.org.fairgarden.membership.policies.appeals as standard
import rego.v1

# Example: Appealed, and reversed at the next meeting
# The member appealed to the Chair or the Grievance Coordinator
# and the Executive Body voted to reverse it.
# The answer should be yes.

# METADATA
# title: "Appealed, and reversed at the next meeting"
# custom:
#   example:
#     id: "reversed"
#     title: "Appealed, and reversed at the next meeting"
#     facts: {appealed: true, "executive-voted-to-reverse": true}
#     expect: {allow: true}
test_reversed if {
	answer := policy.decision with input as {"facts": {"appealed": true, "executive-voted-to-reverse": true}}
	answer.allow == true
}

# Example: Nobody appealed
# The member has not appealed and the Executive Body voted to reverse it.
# The answer should be no, because of (a).

# METADATA
# title: "Nobody appealed"
# custom:
#   example:
#     id: "no-appeal"
#     title: "Nobody appealed"
#     facts: {appealed: false, "executive-voted-to-reverse": true}
#     expect: {allow: false, because: ["appealed"]}
test_no_appeal if {
	answer := policy.decision with input as {"facts": {"appealed": false, "executive-voted-to-reverse": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"appealed"}
}

# Example: Before the Executive Body meets
# The member appealed to the Chair or the Grievance Coordinator
# and the Executive Body has not voted to reverse it.
# The answer should be no, because of (b).

# METADATA
# title: "Before the Executive Body meets"
# custom:
#   example:
#     id: "before-the-meeting"
#     title: "Before the Executive Body meets"
#     facts: {appealed: true, "executive-voted-to-reverse": false}
#     expect: {allow: false, because: ["voted"]}
test_before_the_meeting if {
	answer := policy.decision with input as {"facts": {"appealed": true, "executive-voted-to-reverse": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted"}
}

# What it allows in "Appealed, and reversed at the next meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_reversed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"appealed": true,
		"executive-voted-to-reverse": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["appealing-a-suspension"].decision`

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
