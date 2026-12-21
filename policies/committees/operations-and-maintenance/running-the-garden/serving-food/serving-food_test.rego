# The examples of Serving food, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook["11th.garden"].tests["serving-food_test"]

import data.handbook["11th.garden"].policies["serving-food"] as policy
import data.org.fairgarden.operations.policies.food as standard
import rego.v1

# Example: A food stall at the fall fair, permitted
# The garden has a temporary food service establishment permit for it
# and it is not such a food.
# The answer should be yes.

# METADATA
# title: "A food stall at the fall fair, permitted"
# custom:
#   example:
#     id: "permitted-fair"
#     title: "A food stall at the fall fair, permitted"
#     facts: {"temporary-food-permit": true, "home-processed-safe": false}
#     expect: {allow: true}
test_permitted_fair if {
	answer := policy.decision with input as {"facts": {"temporary-food-permit": true, "home-processed-safe": false}}
	answer.allow == true
}

# Example: Brownies from a registered home baker
# The garden has no food permit and it is a “safe” food,
# made by a registered home processor and labeled.
# The answer should be yes.

# METADATA
# title: "Brownies from a registered home baker"
# custom:
#   example:
#     id: "brownies"
#     title: "Brownies from a registered home baker"
#     facts: {"temporary-food-permit": false, "home-processed-safe": true}
#     expect: {allow: true}
test_brownies if {
	answer := policy.decision with input as {"facts": {"temporary-food-permit": false, "home-processed-safe": true}}
	answer.allow == true
}

# Example: Burgers grilled for the public, with no permit
# The garden has no food permit and it is not such a food.
# The answer should be no.

# METADATA
# title: "Burgers grilled for the public, with no permit"
# custom:
#   example:
#     id: "grill"
#     title: "Burgers grilled for the public, with no permit"
#     facts: {"temporary-food-permit": false, "home-processed-safe": false}
#     expect: {allow: false, because: ["permitted"]}
test_grill if {
	answer := policy.decision with input as {"facts": {"temporary-food-permit": false, "home-processed-safe": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"permitted"}
}

# What it allows in "A food stall at the fall fair, permitted",
# nothing these documents follow refuses outright in the standard it answers.
test_permitted_fair_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"temporary-food-permit": true,
		"home-processed-safe": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Brownies from a registered home baker",
# nothing these documents follow refuses outright in the standard it answers.
test_brownies_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"temporary-food-permit": false,
		"home-processed-safe": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["serving-food"].decision`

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
