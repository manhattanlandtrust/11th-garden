# The examples of GreenThumb workshops, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["greenthumb-workshops_test"]

import data.handbook["11th.garden"].policies["greenthumb-workshops"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: A composting workshop the garden agreed to
# The garden agreed in advance and the GreenThumb agreement is in effect.
# The answer should be yes.

# METADATA
# title: "A composting workshop the garden agreed to"
# custom:
#   example:
#     id: "composting"
#     title: "A composting workshop the garden agreed to"
#     facts: {"garden-agreed": true, "agreement-in-effect": true}
#     expect: {allow: true}
test_composting if {
	answer := policy.decision with input as {"facts": {"garden-agreed": true, "agreement-in-effect": true}}
	answer.allow == true
}

# Example: Arranged without asking the garden
# The garden has not agreed and the GreenThumb agreement is in effect.
# The answer should be no, because of (a).

# METADATA
# title: "Arranged without asking the garden"
# custom:
#   example:
#     id: "unannounced"
#     title: "Arranged without asking the garden"
#     facts: {"garden-agreed": false, "agreement-in-effect": true}
#     expect: {allow: false, because: ["agreed"]}
test_unannounced if {
	answer := policy.decision with input as {"facts": {"garden-agreed": false, "agreement-in-effect": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"agreed"}
}

# Example: A workshop since the agreement expired
# The garden agreed in advance and the GreenThumb agreement is not in effect.
# The answer should be no, because of (b).

# METADATA
# title: "A workshop since the agreement expired"
# custom:
#   example:
#     id: "expired"
#     title: "A workshop since the agreement expired"
#     facts: {"garden-agreed": true, "agreement-in-effect": false}
#     expect: {allow: false, because: ["in-effect"]}
test_expired if {
	answer := policy.decision with input as {"facts": {"garden-agreed": true, "agreement-in-effect": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-effect"}
}

# What it refuses in "Arranged without asking the garden",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_unannounced_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"garden-agreed": false,
		"agreement-in-effect": true,
		"clause": "greenthumb-workshops",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A workshop since the agreement expired",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_expired_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"garden-agreed": true,
		"agreement-in-effect": false,
		"clause": "greenthumb-workshops",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
