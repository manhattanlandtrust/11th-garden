# The examples of A member’s share of the work, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["a-members-share_test"]

import data.handbook["11th.garden"].policies["a-members-share"] as policy
import data.org.fairgarden.membership.policies.contribution as standard
import rego.v1

# Example: 25 open hours and 15 hours of work
# The scheduled open hours they have completed this year is 25 hours
# and the volunteer hours of work they have done this year,
# besides opening is 15 hours.
# The answer should be yes.

# METADATA
# title: "25 open hours and 15 hours of work"
# custom:
#   example:
#     id: "all-in"
#     title: "25 open hours and 15 hours of work"
#     facts: {"scheduled-hours": 25, "work-hours": 15}
#     expect: {allow: true}
test_all_in if {
	answer := policy.decision with input as {"facts": {"scheduled-hours": 25, "work-hours": 15}}
	answer.allow == true
}

# Example: Ten open hours all year
# The scheduled open hours they have completed this year is 10 hours
# and the volunteer hours of work they have done this year,
# besides opening is 15 hours.
# The answer should be no, because of (a).

# METADATA
# title: "Ten open hours all year"
# custom:
#   example:
#     id: "ten-open"
#     title: "Ten open hours all year"
#     facts: {"scheduled-hours": 10, "work-hours": 15}
#     expect: {allow: false, because: ["open-hours"]}
test_ten_open if {
	answer := policy.decision with input as {"facts": {"scheduled-hours": 10, "work-hours": 15}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"open-hours"}
}

# Example: Opened often, but never worked
# The scheduled open hours they have completed this year is 25 hours
# and the volunteer hours of work they have done this year,
# besides opening is 0 hours.
# The answer should be no, because of (b).

# METADATA
# title: "Opened often, but never worked"
# custom:
#   example:
#     id: "opening-only"
#     title: "Opened often, but never worked"
#     facts: {"scheduled-hours": 25, "work-hours": 0}
#     expect: {allow: false, because: ["work-hours"]}
test_opening_only if {
	answer := policy.decision with input as {"facts": {"scheduled-hours": 25, "work-hours": 0}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"work-hours"}
}

# What it allows in "25 open hours and 15 hours of work",
# nothing these documents follow refuses outright in the standard it answers.
test_all_in_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"scheduled-hours": 25, "work-hours": 15}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["a-members-share"].decision`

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
