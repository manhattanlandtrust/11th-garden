# The examples of Borrowing a tool, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["borrowing-a-tool_test"]

import data.handbook["11th.garden"].policies["borrowing-a-tool"] as policy
import data.org.fairgarden.operations.policies["resource-lending"] as standard
import rego.v1

# Example: The drill, cleared, used in the garden
# It stays in the garden and the head of Operations and Maintenance cleared it.
# The answer should be yes.

# METADATA
# title: "The drill, cleared, used in the garden"
# custom:
#   example:
#     id: "cleared"
#     title: "The drill, cleared, used in the garden"
#     facts: {"leaves-the-space": false, cleared: true}
#     expect: {allow: true}
test_cleared if {
	answer := policy.decision with input as {"facts": {"leaves-the-space": false, "cleared": true}}
	answer.allow == true
}

# Example: Taking the loppers home
# They would take it out of the garden and the head of Operations
# and Maintenance cleared it.
# The answer should be no, because of (a).

# METADATA
# title: "Taking the loppers home"
# custom:
#   example:
#     id: "home"
#     title: "Taking the loppers home"
#     facts: {"leaves-the-space": true, cleared: true}
#     expect: {allow: false, because: ["stays"]}
test_home if {
	answer := policy.decision with input as {"facts": {"leaves-the-space": true, "cleared": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"stays"}
}

# Example: Took the drill without asking
# It stays in the garden and nobody cleared it.
# The answer should be no, because of (b).

# METADATA
# title: "Took the drill without asking"
# custom:
#   example:
#     id: "took-it"
#     title: "Took the drill without asking"
#     facts: {"leaves-the-space": false, cleared: false}
#     expect: {allow: false, because: ["cleared"]}
test_took_it if {
	answer := policy.decision with input as {"facts": {"leaves-the-space": false, "cleared": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cleared"}
}

# What it allows in "The drill, cleared, used in the garden",
# nothing these documents follow refuses outright in the standard it answers.
test_cleared_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"leaves-the-space": false,
		"cleared": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["borrowing-a-tool"].decision`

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
