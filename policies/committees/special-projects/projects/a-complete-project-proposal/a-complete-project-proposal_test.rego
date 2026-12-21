# The examples of A complete project proposal, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["a-complete-project-proposal_test"]

import data.handbook["11th.garden"].policies["a-complete-project-proposal"] as policy
import data.org.fairgarden.projects.policies.proposals as standard
import rego.v1

# Example: The concrete path proposal, every section answered
# It answers Description, it answers Sketch, it answers Benefits,
# it answers Challenges, it answers Additional Maintenance,
# it answers Funding & Materials, it answers Tools & Safety,
# it answers Space & History, it answers Timeline, it answers Steward,
# it answers Alternatives, and it answers Details.
# The answer should be yes.

# METADATA
# title: "The concrete path proposal, every section answered"
# custom:
#   example:
#     id: "the-concrete-path"
#     title: "The concrete path proposal, every section answered"
#     facts:
#       "answers-description": true
#       "answers-sketch": true
#       "answers-benefits": true
#       "answers-challenges": true
#       "answers-maintenance": true
#       "answers-funding": true
#       "answers-tools": true
#       "answers-space": true
#       "answers-timeline": true
#       "answers-steward": true
#       "answers-alternatives": true
#       "answers-details": true
#     expect: {allow: true}
test_the_concrete_path if {
	answer := policy.decision with input as {"facts": {
		"answers-description": true,
		"answers-sketch": true,
		"answers-benefits": true,
		"answers-challenges": true,
		"answers-maintenance": true,
		"answers-funding": true,
		"answers-tools": true,
		"answers-space": true,
		"answers-timeline": true,
		"answers-steward": true,
		"answers-alternatives": true,
		"answers-details": true,
	}}
	answer.allow == true
}

# Example: No sketch
# It answers Description, it leaves out Sketch, it answers Benefits,
# it answers Challenges, it answers Additional Maintenance,
# it answers Funding & Materials, it answers Tools & Safety,
# it answers Space & History, it answers Timeline, it answers Steward,
# it answers Alternatives, and it answers Details.
# The answer should be no, because of (b).

# METADATA
# title: "No sketch"
# custom:
#   example:
#     id: "no-sketch"
#     title: "No sketch"
#     facts:
#       "answers-description": true
#       "answers-sketch": false
#       "answers-benefits": true
#       "answers-challenges": true
#       "answers-maintenance": true
#       "answers-funding": true
#       "answers-tools": true
#       "answers-space": true
#       "answers-timeline": true
#       "answers-steward": true
#       "answers-alternatives": true
#       "answers-details": true
#     expect: {allow: false, because: ["sketch"]}
test_no_sketch if {
	answer := policy.decision with input as {"facts": {
		"answers-description": true,
		"answers-sketch": false,
		"answers-benefits": true,
		"answers-challenges": true,
		"answers-maintenance": true,
		"answers-funding": true,
		"answers-tools": true,
		"answers-space": true,
		"answers-timeline": true,
		"answers-steward": true,
		"answers-alternatives": true,
		"answers-details": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"sketch"}
}

# Example: No funding & materials
# It answers Description, it answers Sketch, it answers Benefits,
# it answers Challenges, it answers Additional Maintenance,
# it leaves out Funding & Materials, it answers Tools & Safety,
# it answers Space & History, it answers Timeline, it answers Steward,
# it answers Alternatives, and it answers Details.
# The answer should be no, because of (f).

# METADATA
# title: "No funding & materials"
# custom:
#   example:
#     id: "no-funding"
#     title: "No funding & materials"
#     facts:
#       "answers-description": true
#       "answers-sketch": true
#       "answers-benefits": true
#       "answers-challenges": true
#       "answers-maintenance": true
#       "answers-funding": false
#       "answers-tools": true
#       "answers-space": true
#       "answers-timeline": true
#       "answers-steward": true
#       "answers-alternatives": true
#       "answers-details": true
#     expect: {allow: false, because: ["funding"]}
test_no_funding if {
	answer := policy.decision with input as {"facts": {
		"answers-description": true,
		"answers-sketch": true,
		"answers-benefits": true,
		"answers-challenges": true,
		"answers-maintenance": true,
		"answers-funding": false,
		"answers-tools": true,
		"answers-space": true,
		"answers-timeline": true,
		"answers-steward": true,
		"answers-alternatives": true,
		"answers-details": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"funding"}
}

# Example: No steward
# It answers Description, it answers Sketch, it answers Benefits,
# it answers Challenges, it answers Additional Maintenance,
# it answers Funding & Materials, it answers Tools & Safety,
# it answers Space & History, it answers Timeline, it leaves out Steward,
# it answers Alternatives, and it answers Details.
# The answer should be no, because of (j).

# METADATA
# title: "No steward"
# custom:
#   example:
#     id: "no-steward"
#     title: "No steward"
#     facts:
#       "answers-description": true
#       "answers-sketch": true
#       "answers-benefits": true
#       "answers-challenges": true
#       "answers-maintenance": true
#       "answers-funding": true
#       "answers-tools": true
#       "answers-space": true
#       "answers-timeline": true
#       "answers-steward": false
#       "answers-alternatives": true
#       "answers-details": true
#     expect: {allow: false, because: ["steward"]}
test_no_steward if {
	answer := policy.decision with input as {"facts": {
		"answers-description": true,
		"answers-sketch": true,
		"answers-benefits": true,
		"answers-challenges": true,
		"answers-maintenance": true,
		"answers-funding": true,
		"answers-tools": true,
		"answers-space": true,
		"answers-timeline": true,
		"answers-steward": false,
		"answers-alternatives": true,
		"answers-details": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"steward"}
}

# What it allows in "The concrete path proposal, every section answered",
# nothing these documents follow refuses outright in the standard it answers.
test_the_concrete_path_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"answers-description": true,
		"answers-sketch": true,
		"answers-benefits": true,
		"answers-challenges": true,
		"answers-maintenance": true,
		"answers-funding": true,
		"answers-tools": true,
		"answers-space": true,
		"answers-timeline": true,
		"answers-steward": true,
		"answers-alternatives": true,
		"answers-details": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["a-complete-project-proposal"].decision`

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
