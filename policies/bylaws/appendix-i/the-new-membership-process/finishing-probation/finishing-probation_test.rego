# The examples of From Sprout to Sapling, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["finishing-probation_test"]

import data.handbook["11th.garden"].policies["finishing-probation"] as policy
import data.org.fairgarden.membership.policies["trial-membership"] as standard
import rego.v1

# Example: Two months, trained, eight hours, sponsor sure, voted in
# The time since they became a Sprout is 2 months,
# they attended membership training, the hours they have volunteered is 8 hours,
# their sponsor reported to the Membership Committee,
# and the members approved them by a simple majority.
# The answer should be yes.

# METADATA
# title: "Two months, trained, eight hours, sponsor sure, voted in"
# custom:
#   example:
#     id: "ready"
#     title: "Two months, trained, eight hours, sponsor sure, voted in"
#     facts:
#       "months-on-trial": 2
#       trained: true
#       "hours-volunteered": 8
#       "sponsor-reported": true
#       "members-approved": true
#     expect: {allow: true}
test_ready if {
	answer := policy.decision with input as {"facts": {
		"months-on-trial": 2,
		"trained": true,
		"hours-volunteered": 8,
		"sponsor-reported": true,
		"members-approved": true,
	}}
	answer.allow == true
}

# Example: The same after one month
# The time since they became a Sprout is 1 month,
# they attended membership training, the hours they have volunteered is 8 hours,
# their sponsor reported to the Membership Committee,
# and the members approved them by a simple majority.
# The answer should be yes.

# METADATA
# title: "The same after one month"
# custom:
#   example:
#     id: "one-month"
#     title: "The same after one month"
#     facts:
#       "months-on-trial": 1
#       trained: true
#       "hours-volunteered": 8
#       "sponsor-reported": true
#       "members-approved": true
#     expect: {allow: true}
test_one_month if {
	answer := policy.decision with input as {"facts": {
		"months-on-trial": 1,
		"trained": true,
		"hours-volunteered": 8,
		"sponsor-reported": true,
		"members-approved": true,
	}}
	answer.allow == true
}

# Example: A week after applying
# The time since they became a Sprout is 0 months,
# they attended membership training, the hours they have volunteered is 8 hours,
# their sponsor reported to the Membership Committee,
# and the members approved them by a simple majority.
# The answer should be no, because of (a).

# METADATA
# title: "A week after applying"
# custom:
#   example:
#     id: "a-week"
#     title: "A week after applying"
#     facts:
#       "months-on-trial": 0
#       trained: true
#       "hours-volunteered": 8
#       "sponsor-reported": true
#       "members-approved": true
#     expect: {allow: false, because: ["a-month"]}
test_a_week if {
	answer := policy.decision with input as {"facts": {
		"months-on-trial": 0,
		"trained": true,
		"hours-volunteered": 8,
		"sponsor-reported": true,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"a-month"}
}

# Example: Eight hours given, no training yet
# The time since they became a Sprout is 2 months,
# they have not attended membership training, the hours they have volunteered is
# 8 hours, their sponsor reported to the Membership Committee,
# and the members approved them by a simple majority.
# The answer should be no, because of (b).

# METADATA
# title: "Eight hours given, no training yet"
# custom:
#   example:
#     id: "untrained"
#     title: "Eight hours given, no training yet"
#     facts:
#       "months-on-trial": 2
#       trained: false
#       "hours-volunteered": 8
#       "sponsor-reported": true
#       "members-approved": true
#     expect: {allow: false, because: ["trained"]}
test_untrained if {
	answer := policy.decision with input as {"facts": {
		"months-on-trial": 2,
		"trained": false,
		"hours-volunteered": 8,
		"sponsor-reported": true,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"trained"}
}

# Example: Five hours volunteered
# The time since they became a Sprout is 2 months,
# they attended membership training, the hours they have volunteered is 5 hours,
# their sponsor reported to the Membership Committee,
# and the members approved them by a simple majority.
# The answer should be no, because of (c).

# METADATA
# title: "Five hours volunteered"
# custom:
#   example:
#     id: "five-hours"
#     title: "Five hours volunteered"
#     facts:
#       "months-on-trial": 2
#       trained: true
#       "hours-volunteered": 5
#       "sponsor-reported": true
#       "members-approved": true
#     expect: {allow: false, because: ["eight-hours"]}
test_five_hours if {
	answer := policy.decision with input as {"facts": {
		"months-on-trial": 2,
		"trained": true,
		"hours-volunteered": 5,
		"sponsor-reported": true,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"eight-hours"}
}

# Example: Their sponsor is not sure yet
# The time since they became a Sprout is 2 months,
# they attended membership training, the hours they have volunteered is 8 hours,
# their sponsor has not reported, and the members approved them by a
# simple majority.
# The answer should be no, because of (d).

# METADATA
# title: "Their sponsor is not sure yet"
# custom:
#   example:
#     id: "no-report"
#     title: "Their sponsor is not sure yet"
#     facts:
#       "months-on-trial": 2
#       trained: true
#       "hours-volunteered": 8
#       "sponsor-reported": false
#       "members-approved": true
#     expect: {allow: false, because: ["sponsor"]}
test_no_report if {
	answer := policy.decision with input as {"facts": {
		"months-on-trial": 2,
		"trained": true,
		"hours-volunteered": 8,
		"sponsor-reported": false,
		"members-approved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"sponsor"}
}

# Example: Voted down
# The time since they became a Sprout is 2 months,
# they attended membership training, the hours they have volunteered is 8 hours,
# their sponsor reported to the Membership Committee,
# and the members did not approve them.
# The answer should be no, because of (e).

# METADATA
# title: "Voted down"
# custom:
#   example:
#     id: "voted-down"
#     title: "Voted down"
#     facts:
#       "months-on-trial": 2
#       trained: true
#       "hours-volunteered": 8
#       "sponsor-reported": true
#       "members-approved": false
#     expect: {allow: false, because: ["voted"]}
test_voted_down if {
	answer := policy.decision with input as {"facts": {
		"months-on-trial": 2,
		"trained": true,
		"hours-volunteered": 8,
		"sponsor-reported": true,
		"members-approved": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted"}
}

# What it allows in "Two months, trained, eight hours, sponsor sure, voted in",
# nothing these documents follow refuses outright in the standard it answers.
test_ready_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"months-on-trial": 2,
		"trained": true,
		"hours-volunteered": 8,
		"sponsor-reported": true,
		"members-approved": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "The same after one month", nothing these documents follow
# refuses outright in the standard it answers.
test_one_month_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"months-on-trial": 1,
		"trained": true,
		"hours-volunteered": 8,
		"sponsor-reported": true,
		"members-approved": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["finishing-probation"].decision`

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
