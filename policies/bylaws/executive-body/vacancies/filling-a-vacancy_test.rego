# The examples of Filling a vacancy, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["filling-a-vacancy_test"]

import data.handbook["11th.garden"].policies["filling-a-vacancy"] as policy
import data.org.fairgarden.membership.policies["vacancy-elections"] as standard
import rego.v1

# Example: A new Secretary elected at the next meeting
# The members were told of it and someone was nominated
# and elected at the next general meeting.
# The answer should be yes.

# METADATA
# title: "A new Secretary elected at the next meeting"
# custom:
#   example:
#     id: "elected"
#     title: "A new Secretary elected at the next meeting"
#     facts: {"members-notified": true, "elected-at-next-meeting": true}
#     expect: {allow: true}
test_elected if {
	answer := policy.decision with input as {"facts": {"members-notified": true, "elected-at-next-meeting": true}}
	answer.allow == true
}

# Example: Filled without telling anyone
# The members were not told and someone was nominated
# and elected at the next general meeting.
# The answer should be no, because of (a).

# METADATA
# title: "Filled without telling anyone"
# custom:
#   example:
#     id: "quietly"
#     title: "Filled without telling anyone"
#     facts: {"members-notified": false, "elected-at-next-meeting": true}
#     expect: {allow: false, because: ["told"]}
test_quietly if {
	answer := policy.decision with input as {"facts": {"members-notified": false, "elected-at-next-meeting": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"told"}
}

# Example: Appointed by the Chair
# The members were told of it and nobody was elected at the next
# general meeting.
# The answer should be no, because of (b).

# METADATA
# title: "Appointed by the Chair"
# custom:
#   example:
#     id: "appointed"
#     title: "Appointed by the Chair"
#     facts: {"members-notified": true, "elected-at-next-meeting": false}
#     expect: {allow: false, because: ["next-meeting"]}
test_appointed if {
	answer := policy.decision with input as {"facts": {"members-notified": true, "elected-at-next-meeting": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"next-meeting"}
}

# What it allows in "A new Secretary elected at the next meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_elected_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"members-notified": true,
		"elected-at-next-meeting": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["filling-a-vacancy"].decision`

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
