# The examples of Complete minutes, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["complete-minutes_test"]

import data.handbook["11th.garden"].policies["complete-minutes"] as policy
import data.org.fairgarden.documents.policies.minutes as standard
import rego.v1

# Example: May’s minutes, posted on the board and online
# They list the members present, they list every motion and what became of it,
# and they are posted in the garden and online.
# The answer should be yes.

# METADATA
# title: "May’s minutes, posted on the board and online"
# custom:
#   example:
#     id: "may-minutes"
#     title: "May’s minutes, posted on the board and online"
#     facts:
#       "lists-who-came": true
#       "lists-motions": true
#       "minutes-posted": true
#     expect: {allow: true}
test_may_minutes if {
	answer := policy.decision with input as {"facts": {
		"lists-who-came": true,
		"lists-motions": true,
		"minutes-posted": true,
	}}
	answer.allow == true
}

# Example: Minutes without a list of who came
# They do not list who came, they list every motion and what became of it,
# and they are posted in the garden and online.
# The answer should be no, because of (a).

# METADATA
# title: "Minutes without a list of who came"
# custom:
#   example:
#     id: "no-names"
#     title: "Minutes without a list of who came"
#     facts:
#       "lists-who-came": false
#       "lists-motions": true
#       "minutes-posted": true
#     expect: {allow: false, because: ["present"]}
test_no_names if {
	answer := policy.decision with input as {"facts": {
		"lists-who-came": false,
		"lists-motions": true,
		"minutes-posted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"present"}
}

# Example: A tabled motion left out
# They list the members present, they leave out a motion,
# and they are posted in the garden and online.
# The answer should be no, because of (b).

# METADATA
# title: "A tabled motion left out"
# custom:
#   example:
#     id: "no-motions"
#     title: "A tabled motion left out"
#     facts:
#       "lists-who-came": true
#       "lists-motions": false
#       "minutes-posted": true
#     expect: {allow: false, because: ["motions"]}
test_no_motions if {
	answer := policy.decision with input as {"facts": {
		"lists-who-came": true,
		"lists-motions": false,
		"minutes-posted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"motions"}
}

# Example: Kept in the Secretary’s notebook
# They list the members present, they list every motion and what became of it,
# and they are not posted.
# The answer should be no, because of (c).

# METADATA
# title: "Kept in the Secretary’s notebook"
# custom:
#   example:
#     id: "unposted"
#     title: "Kept in the Secretary’s notebook"
#     facts:
#       "lists-who-came": true
#       "lists-motions": true
#       "minutes-posted": false
#     expect: {allow: false, because: ["posted"]}
test_unposted if {
	answer := policy.decision with input as {"facts": {
		"lists-who-came": true,
		"lists-motions": true,
		"minutes-posted": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"posted"}
}

# What it allows in "May’s minutes, posted on the board and online",
# nothing these documents follow refuses outright in the standard it answers.
test_may_minutes_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"lists-who-came": true,
		"lists-motions": true,
		"minutes-posted": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["complete-minutes"].decision`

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
