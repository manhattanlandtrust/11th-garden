# The examples of Adding to the agenda, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["adding-to-the-agenda_test"]

import data.handbook["11th.garden"].policies["adding-to-the-agenda"] as policy
import data.org.fairgarden.meetings.policies.agenda as standard
import rego.v1

# Example: Sent to the Chair two weeks ahead
# The time between telling the Chair and the meeting is 14 days, it can wait,
# and the members did not vote to add it.
# The answer should be yes.

# METADATA
# title: "Sent to the Chair two weeks ahead"
# custom:
#   example:
#     id: "two-weeks"
#     title: "Sent to the Chair two weeks ahead"
#     facts: {"days-before-meeting": 14, urgent: false, "members-agreed": false}
#     expect: {allow: true}
test_two_weeks if {
	answer := policy.decision with input as {"facts": {
		"days-before-meeting": 14,
		"urgent": false,
		"members-agreed": false,
	}}
	answer.allow == true
}

# Example: A broken gate, raised at the meeting and voted on
# The time between telling the Chair and the meeting is 0 days, it is urgent,
# or last minute, and the members voted to add it.
# The answer should be yes.

# METADATA
# title: "A broken gate, raised at the meeting and voted on"
# custom:
#   example:
#     id: "urgent"
#     title: "A broken gate, raised at the meeting and voted on"
#     facts: {"days-before-meeting": 0, urgent: true, "members-agreed": true}
#     expect: {allow: true}
test_urgent if {
	answer := policy.decision with input as {"facts": {
		"days-before-meeting": 0,
		"urgent": true,
		"members-agreed": true,
	}}
	answer.allow == true
}

# Example: Emailed the Chair three days before
# The time between telling the Chair and the meeting is 3 days, it can wait,
# and the members did not vote to add it.
# The answer should be no.

# METADATA
# title: "Emailed the Chair three days before"
# custom:
#   example:
#     id: "late"
#     title: "Emailed the Chair three days before"
#     facts: {"days-before-meeting": 3, urgent: false, "members-agreed": false}
#     expect: {allow: false, because: ["in-time"]}
test_late if {
	answer := policy.decision with input as {"facts": {
		"days-before-meeting": 3,
		"urgent": false,
		"members-agreed": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-time"}
}

# What it allows in "Sent to the Chair two weeks ahead",
# nothing these documents follow refuses outright in the standard it answers.
test_two_weeks_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"days-before-meeting": 14,
		"urgent": false,
		"members-agreed": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A broken gate, raised at the meeting and voted on",
# nothing these documents follow refuses outright in the standard it answers.
test_urgent_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"days-before-meeting": 0,
		"urgent": true,
		"members-agreed": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["adding-to-the-agenda"].decision`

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
