# The examples of Who may vote, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook["11th.garden"].tests["who-may-vote_test"]

import data.handbook["11th.garden"].policies["who-may-vote"] as policy
import data.org.fairgarden.membership.policies.voting as standard
import rego.v1

# Example: A full member at the October meeting
# They are a full member, or the members agreed they may vote,
# they are at the meeting, they vote themselves, they do not vote by absentee
# ballot, and the vote is on anything else.
# The answer should be yes.

# METADATA
# title: "A full member at the October meeting"
# custom:
#   example:
#     id: "at-the-meeting"
#     title: "A full member at the October meeting"
#     facts:
#       "voting-member": true
#       present: true
#       "through-representative": false
#       "bylaws-amendment": false
#       "by-absentee-ballot": false
#     expect: {allow: true}
test_at_the_meeting if {
	answer := policy.decision with input as {"facts": {
		"voting-member": true,
		"present": true,
		"through-representative": false,
		"by-absentee-ballot": false,
		"bylaws-amendment": false,
	}}
	answer.allow == true
}

# Example: A key member
# They are not a full member, and the members did not agree they may vote,
# they are at the meeting, they vote themselves, they do not vote by absentee
# ballot, and the vote is on anything else.
# The answer should be no, because of (a).

# METADATA
# title: "A key member"
# custom:
#   example:
#     id: "a-key-member"
#     title: "A key member"
#     facts:
#       "voting-member": false
#       present: true
#       "through-representative": false
#       "bylaws-amendment": false
#       "by-absentee-ballot": false
#     expect: {allow: false, because: ["full-member"]}
test_a_key_member if {
	answer := policy.decision with input as {"facts": {
		"voting-member": false,
		"present": true,
		"through-representative": false,
		"by-absentee-ballot": false,
		"bylaws-amendment": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"full-member"}
}

# Example: An absentee ballot on an amendment
# They are a full member, or the members agreed they may vote,
# they are not at the meeting, they vote themselves,
# they vote by absentee ballot, and the vote is on an amendment to the by-laws.
# The answer should be yes.

# METADATA
# title: "An absentee ballot on an amendment"
# custom:
#   example:
#     id: "absentee-amendment"
#     title: "An absentee ballot on an amendment"
#     facts:
#       "voting-member": true
#       present: false
#       "through-representative": false
#       "bylaws-amendment": true
#       "by-absentee-ballot": true
#     expect: {allow: true}
test_absentee_amendment if {
	answer := policy.decision with input as {"facts": {
		"voting-member": true,
		"present": false,
		"through-representative": false,
		"by-absentee-ballot": true,
		"bylaws-amendment": true,
	}}
	answer.allow == true
}

# Example: An absentee ballot on the budget
# They are a full member, or the members agreed they may vote,
# they are not at the meeting, they vote themselves,
# they vote by absentee ballot, and the vote is on anything else.
# The answer should be no, because of (c).

# METADATA
# title: "An absentee ballot on the budget"
# custom:
#   example:
#     id: "absentee-otherwise"
#     title: "An absentee ballot on the budget"
#     facts:
#       "voting-member": true
#       present: false
#       "through-representative": false
#       "by-absentee-ballot": true
#       "bylaws-amendment": false
#     expect: {allow: false, because: ["in-person"]}
test_absentee_otherwise if {
	answer := policy.decision with input as {"facts": {
		"voting-member": true,
		"present": false,
		"through-representative": false,
		"by-absentee-ballot": true,
		"bylaws-amendment": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-person"}
}

# Example: A proxy handed to a friend
# They are a full member, or the members agreed they may vote,
# they are not at the meeting, they vote by proxy,
# they do not vote by absentee ballot, and the vote is on anything else.
# The answer should be no, because of (b), (c).

# METADATA
# title: "A proxy handed to a friend"
# custom:
#   example:
#     id: "by-proxy"
#     title: "A proxy handed to a friend"
#     facts:
#       "voting-member": true
#       present: false
#       "through-representative": true
#       "bylaws-amendment": false
#       "by-absentee-ballot": false
#     expect: {allow: false, because: ["no-proxy", "in-person"]}
test_by_proxy if {
	answer := policy.decision with input as {"facts": {
		"voting-member": true,
		"present": false,
		"through-representative": true,
		"by-absentee-ballot": false,
		"bylaws-amendment": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-person", "no-proxy"}
}

# Example: A proxy on an amendment
# They are a full member, or the members agreed they may vote,
# they are not at the meeting, they vote by proxy,
# they do not vote by absentee ballot, and the vote is on an amendment to
# the by-laws.
# The answer should be no, because of (b), (c).

# METADATA
# title: "A proxy on an amendment"
# custom:
#   example:
#     id: "proxy-amendment"
#     title: "A proxy on an amendment"
#     facts:
#       "voting-member": true
#       present: false
#       "through-representative": true
#       "by-absentee-ballot": false
#       "bylaws-amendment": true
#     expect: {allow: false, because: ["no-proxy", "in-person"]}
test_proxy_amendment if {
	answer := policy.decision with input as {"facts": {
		"voting-member": true,
		"present": false,
		"through-representative": true,
		"by-absentee-ballot": false,
		"bylaws-amendment": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-person", "no-proxy"}
}

# What it allows in "A full member at the October meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_at_the_meeting_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"voting-member": true,
		"present": true,
		"through-representative": false,
		"by-absentee-ballot": false,
		"bylaws-amendment": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "An absentee ballot on an amendment",
# nothing these documents follow refuses outright in the standard it answers.
test_absentee_amendment_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"voting-member": true,
		"present": false,
		"through-representative": false,
		"by-absentee-ballot": true,
		"bylaws-amendment": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["who-may-vote"].decision`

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
