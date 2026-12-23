# The examples of Taking on a project, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook["11th.garden"].tests["taking-on-a-project_test"]

import data.handbook["11th.garden"].policies["taking-on-a-project"] as policy
import data.org.fairgarden.projects.policies["project-approval"] as standard
import rego.v1

# Example: The concrete path, approved by Special Projects
# It is outside the normal running of the garden and Special Projects,
# or the committee it belongs to, approved it.
# The answer should be yes.

# METADATA
# title: "The concrete path, approved by Special Projects"
# custom:
#   example:
#     id: "concrete"
#     title: "The concrete path, approved by Special Projects"
#     facts: {"regular-upkeep": false, "project-approved": true}
#     expect: {allow: true}
test_concrete if {
	answer := policy.decision with input as {"facts": {"regular-upkeep": false, "project-approved": true}}
	answer.allow == true
}

# Example: Sweeping the paths
# It is part of the normal running of the garden and no committee has
# approved it.
# The answer should be yes.

# METADATA
# title: "Sweeping the paths"
# custom:
#   example:
#     id: "sweeping"
#     title: "Sweeping the paths"
#     facts: {"regular-upkeep": true, "project-approved": false}
#     expect: {allow: true}
test_sweeping if {
	answer := policy.decision with input as {"facts": {"regular-upkeep": true, "project-approved": false}}
	answer.allow == true
}

# Example: A new deck nobody approved
# It is outside the normal running of the garden and no committee has
# approved it.
# The answer should be no.

# METADATA
# title: "A new deck nobody approved"
# custom:
#   example:
#     id: "new-deck"
#     title: "A new deck nobody approved"
#     facts: {"regular-upkeep": false, "project-approved": false}
#     expect: {allow: false, because: ["approved"]}
test_new_deck if {
	answer := policy.decision with input as {"facts": {"regular-upkeep": false, "project-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "The concrete path, approved by Special Projects",
# nothing these documents follow refuses outright in the standard it answers.
test_concrete_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"regular-upkeep": false,
		"project-approved": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Sweeping the paths", nothing these documents follow refuses
# outright in the standard it answers.
test_sweeping_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"regular-upkeep": true,
		"project-approved": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["taking-on-a-project"].decision`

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
