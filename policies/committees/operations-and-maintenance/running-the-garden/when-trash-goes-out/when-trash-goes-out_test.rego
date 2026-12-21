# The examples of When trash goes out, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook["11th.garden"].tests["when-trash-goes-out_test"]

import data.handbook["11th.garden"].policies["when-trash-goes-out"] as policy
import data.org.fairgarden.operations.policies.trash as standard
import rego.v1

# Example: Thursday at 8:30 pm
# The night is Thursday, the hour, on a 24-hour clock is 20.5, and it is trash.
# The answer should be yes.

# METADATA
# title: "Thursday at 8:30 pm"
# custom:
#   example:
#     id: "thursday"
#     title: "Thursday at 8:30 pm"
#     facts: {night: "thursday", hour: 20.5, recycling: false}
#     expect: {allow: true}
test_thursday if {
	answer := policy.decision with input as {"facts": {"night": "thursday", "hour": 20.5, "recycling": false}}
	answer.allow == true
}

# Example: Friday afternoon
# The night is Friday, the hour, on a 24-hour clock is 15, and it is trash.
# The answer should be no, because of (a).

# METADATA
# title: "Friday afternoon"
# custom:
#   example:
#     id: "friday"
#     title: "Friday afternoon"
#     facts: {night: "friday", hour: 15, recycling: false}
#     expect: {allow: false, because: ["collection-night"]}
test_friday if {
	answer := policy.decision with input as {"facts": {"night": "friday", "hour": 15, "recycling": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"collection-night"}
}

# Example: A broken grill, out on Tuesday at 9 pm
# The night is Tuesday, the hour, on a 24-hour clock is 21, and it is recycling.
# The answer should be yes.

# METADATA
# title: "A broken grill, out on Tuesday at 9 pm"
# custom:
#   example:
#     id: "recycling-tuesday"
#     title: "A broken grill, out on Tuesday at 9 pm"
#     facts: {night: "tuesday", hour: 21, recycling: true}
#     expect: {allow: true}
test_recycling_tuesday if {
	answer := policy.decision with input as {"facts": {"night": "tuesday", "hour": 21, "recycling": true}}
	answer.allow == true
}

# Example: Recycling out on Thursday night
# The night is Thursday, the hour, on a 24-hour clock is 20.5,
# and it is recycling.
# The answer should be no, because of (b).

# METADATA
# title: "Recycling out on Thursday night"
# custom:
#   example:
#     id: "recycling-thursday"
#     title: "Recycling out on Thursday night"
#     facts: {night: "thursday", hour: 20.5, recycling: true}
#     expect: {allow: false, because: ["recycling"]}
test_recycling_thursday if {
	answer := policy.decision with input as {"facts": {"night": "thursday", "hour": 20.5, "recycling": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"recycling"}
}

# What it allows in "Thursday at 8:30 pm", nothing these documents follow
# refuses outright in the standard it answers.
test_thursday_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"night": "thursday",
		"hour": 20.5,
		"recycling": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A broken grill, out on Tuesday at 9 pm",
# nothing these documents follow refuses outright in the standard it answers.
test_recycling_tuesday_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"night": "tuesday",
		"hour": 21,
		"recycling": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["when-trash-goes-out"].decision`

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
