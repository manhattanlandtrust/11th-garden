# The examples of Having the floor, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["having-the-floor_test"]

import data.handbook["11th.garden"].policies["having-the-floor"] as policy
import data.org.fairgarden.meetings.policies.floor as standard
import rego.v1

# Example: A raised hand, and a nod from the Chair
# The Chair gave them the floor.
# The answer should be yes.

# METADATA
# title: "A raised hand, and a nod from the Chair"
# custom:
#   example:
#     id: "nodded"
#     title: "A raised hand, and a nod from the Chair"
#     facts: {"given-the-floor": true}
#     expect: {allow: true}
test_nodded if {
	answer := policy.decision with input as {"facts": {"given-the-floor": true}}
	answer.allow == true
}

# Example: Talking over someone
# The Chair has not given them the floor.
# The answer should be no.

# METADATA
# title: "Talking over someone"
# custom:
#   example:
#     id: "interrupting"
#     title: "Talking over someone"
#     facts: {"given-the-floor": false}
#     expect: {allow: false, because: ["given"]}
test_interrupting if {
	answer := policy.decision with input as {"facts": {"given-the-floor": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"given"}
}

# What it allows in "A raised hand, and a nod from the Chair",
# nothing these documents follow refuses outright in the standard it answers.
test_nodded_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"given-the-floor": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["having-the-floor"].decision`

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
