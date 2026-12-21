# The examples of Raising money in the garden’s name, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["raising-money-in-the-gardens-name_test"]

import data.handbook["11th.garden"].policies["raising-money-in-the-gardens-name"] as policy
import data.org.fairgarden.events.policies.fundraising as standard
import rego.v1

# Example: An approved plant sale, reported after
# They have permission and they report the results to the Executive Body.
# The answer should be yes.

# METADATA
# title: "An approved plant sale, reported after"
# custom:
#   example:
#     id: "plant-sale"
#     title: "An approved plant sale, reported after"
#     facts: {approved: true, "results-reported": true}
#     expect: {allow: true}
test_plant_sale if {
	answer := policy.decision with input as {"facts": {"approved": true, "results-reported": true}}
	answer.allow == true
}

# Example: A bake sale nobody approved
# They have no permission and they report the results to the Executive Body.
# The answer should be no, because of (a).

# METADATA
# title: "A bake sale nobody approved"
# custom:
#   example:
#     id: "own-idea"
#     title: "A bake sale nobody approved"
#     facts: {approved: false, "results-reported": true}
#     expect: {allow: false, because: ["permission"]}
test_own_idea if {
	answer := policy.decision with input as {"facts": {"approved": false, "results-reported": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"permission"}
}

# Example: Raised, and never reported
# They have permission and they do not report the results.
# The answer should be no, because of (b).

# METADATA
# title: "Raised, and never reported"
# custom:
#   example:
#     id: "unreported"
#     title: "Raised, and never reported"
#     facts: {approved: true, "results-reported": false}
#     expect: {allow: false, because: ["reported"]}
test_unreported if {
	answer := policy.decision with input as {"facts": {"approved": true, "results-reported": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reported"}
}

# What it allows in "An approved plant sale, reported after",
# nothing these documents follow refuses outright in the standard it answers.
test_plant_sale_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"approved": true,
		"results-reported": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["raising-money-in-the-gardens-name"].decision`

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
