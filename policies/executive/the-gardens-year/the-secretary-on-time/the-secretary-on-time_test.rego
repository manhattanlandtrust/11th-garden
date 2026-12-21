# The examples of The Secretary on time, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["the-secretary-on-time_test"]

import data.handbook["11th.garden"].policies["the-secretary-on-time"] as policy
import data.org.fairgarden.documents.policies["minutes-timing"] as standard
import rego.v1

# Example: Notice a week ahead, minutes three days after
# The time between the notice and the meeting is 7 days
# and the time between the meeting and sending the draft minutes is 3 days.
# The answer should be yes.

# METADATA
# title: "Notice a week ahead, minutes three days after"
# custom:
#   example:
#     id: "on-time"
#     title: "Notice a week ahead, minutes three days after"
#     facts: {"notice-days": 7, "days-to-minutes": 3}
#     expect: {allow: true}
test_on_time if {
	answer := policy.decision with input as {"facts": {"notice-days": 7, "days-to-minutes": 3}}
	answer.allow == true
}

# Example: Notice two days ahead
# The time between the notice and the meeting is 2 days
# and the time between the meeting and sending the draft minutes is 3 days.
# The answer should be no, because of (a).

# METADATA
# title: "Notice two days ahead"
# custom:
#   example:
#     id: "two-days"
#     title: "Notice two days ahead"
#     facts: {"notice-days": 2, "days-to-minutes": 3}
#     expect: {allow: false, because: ["notice"]}
test_two_days if {
	answer := policy.decision with input as {"facts": {"notice-days": 2, "days-to-minutes": 3}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# Example: Minutes ten days later
# The time between the notice and the meeting is 7 days
# and the time between the meeting and sending the draft minutes is 10 days.
# The answer should be no, because of (b).

# METADATA
# title: "Minutes ten days later"
# custom:
#   example:
#     id: "ten-days"
#     title: "Minutes ten days later"
#     facts: {"notice-days": 7, "days-to-minutes": 10}
#     expect: {allow: false, because: ["minutes"]}
test_ten_days if {
	answer := policy.decision with input as {"facts": {"notice-days": 7, "days-to-minutes": 10}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"minutes"}
}

# What it allows in "Notice a week ahead, minutes three days after",
# nothing these documents follow refuses outright in the standard it answers.
test_on_time_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"notice-days": 7, "days-to-minutes": 3}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["the-secretary-on-time"].decision`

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
