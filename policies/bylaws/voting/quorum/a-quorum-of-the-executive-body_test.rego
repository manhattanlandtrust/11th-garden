# The examples of A quorum of the Executive Body, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["a-quorum-of-the-executive-body_test"]

import data.handbook["11th.garden"].policies["a-quorum-of-the-executive-body"] as policy
import data.org.fairgarden.meetings.policies["board-quorum"] as standard
import rego.v1

# Example: Five there, two of them officers
# The number of the Executive Body present is 5 and the number of officers
# present is 2.
# The answer should be yes.

# METADATA
# title: "Five there, two of them officers"
# custom:
#   example:
#     id: "five-two"
#     title: "Five there, two of them officers"
#     facts: {present: 5, "officers-present": 2}
#     expect: {allow: true}
test_five_two if {
	answer := policy.decision with input as {"facts": {"present": 5, "officers-present": 2}}
	answer.allow == true
}

# Example: Four there
# The number of the Executive Body present is 4 and the number of officers
# present is 2.
# The answer should be no, because of (a).

# METADATA
# title: "Four there"
# custom:
#   example:
#     id: "four"
#     title: "Four there"
#     facts: {present: 4, "officers-present": 2}
#     expect: {allow: false, because: ["five"]}
test_four if {
	answer := policy.decision with input as {"facts": {"present": 4, "officers-present": 2}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"five"}
}

# Example: Four committee heads and one officer
# The number of the Executive Body present is 5 and the number of officers
# present is 1.
# The answer should be no, because of (b).

# METADATA
# title: "Four committee heads and one officer"
# custom:
#   example:
#     id: "one-officer"
#     title: "Four committee heads and one officer"
#     facts: {present: 5, "officers-present": 1}
#     expect: {allow: false, because: ["two-officers"]}
test_one_officer if {
	answer := policy.decision with input as {"facts": {"present": 5, "officers-present": 1}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-officers"}
}

# What it allows in "Five there, two of them officers",
# nothing these documents follow refuses outright in the standard it answers.
test_five_two_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"present": 5, "officers-present": 2}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["a-quorum-of-the-executive-body"].decision`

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
