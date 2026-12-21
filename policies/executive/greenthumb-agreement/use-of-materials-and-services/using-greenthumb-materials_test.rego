# The examples of Using GreenThumb’s materials, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["using-greenthumb-materials_test"]

import data.handbook["11th.garden"].policies["using-greenthumb-materials"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: GreenThumb lumber for the raised beds
# They are used for the garden, as the agreement describes
# and the GreenThumb agreement is in effect.
# The answer should be yes.

# METADATA
# title: "GreenThumb lumber for the raised beds"
# custom:
#   example:
#     id: "raised-beds"
#     title: "GreenThumb lumber for the raised beds"
#     facts: {"for-agreement-purposes": true, "agreement-in-effect": true}
#     expect: {allow: true}
test_raised_beds if {
	answer := policy.decision with input as {"facts": {"for-agreement-purposes": true, "agreement-in-effect": true}}
	answer.allow == true
}

# Example: Lumber used for a member’s own deck
# They are used for something else and the GreenThumb agreement is in effect.
# The answer should be no.

# METADATA
# title: "Lumber used for a member’s own deck"
# custom:
#   example:
#     id: "resold"
#     title: "Lumber used for a member’s own deck"
#     facts: {"for-agreement-purposes": false, "agreement-in-effect": true}
#     expect: {allow: false, because: ["for-the-garden"]}
test_resold if {
	answer := policy.decision with input as {"facts": {"for-agreement-purposes": false, "agreement-in-effect": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"for-the-garden"}
}

# Example: Leftover lumber, with no agreement in effect
# They are used for something else and the GreenThumb agreement is not
# in effect.
# The answer should be yes.

# METADATA
# title: "Leftover lumber, with no agreement in effect"
# custom:
#   example:
#     id: "expired"
#     title: "Leftover lumber, with no agreement in effect"
#     facts: {"for-agreement-purposes": false, "agreement-in-effect": false}
#     expect: {allow: true}
test_expired if {
	answer := policy.decision with input as {"facts": {"for-agreement-purposes": false, "agreement-in-effect": false}}
	answer.allow == true
}

# What it refuses in "Lumber used for a member’s own deck",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_resold_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"for-agreement-purposes": false,
		"agreement-in-effect": true,
		"clause": "using-greenthumb-materials",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
