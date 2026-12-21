# The examples of The GreenThumb agreement in effect, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["the-greenthumb-agreement-in-effect_test"]

import data.handbook["11th.garden"].policies["the-greenthumb-agreement-in-effect"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: In 2023
# It is before January 1, 2025 and nobody ended it.
# The answer should be yes.

# METADATA
# title: "In 2023"
# custom:
#   example:
#     id: "in-2023"
#     title: "In 2023"
#     facts: {"before-expiry": true, terminated: false}
#     expect: {allow: true}
test_in_2023 if {
	answer := policy.decision with input as {"facts": {"before-expiry": true, "terminated": false}}
	answer.allow == true
}

# Example: In 2026, not renewed
# It is January 1, 2025 or later and nobody ended it.
# The answer should be no, because of (a).

# METADATA
# title: "In 2026, not renewed"
# custom:
#   example:
#     id: "now"
#     title: "In 2026, not renewed"
#     facts: {"before-expiry": false, terminated: false}
#     expect: {allow: false, because: ["in-term"]}
test_now if {
	answer := policy.decision with input as {"facts": {"before-expiry": false, "terminated": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-term"}
}

# Example: Ended by Parks in 2023
# It is before January 1, 2025 and a party ended it.
# The answer should be no, because of (b).

# METADATA
# title: "Ended by Parks in 2023"
# custom:
#   example:
#     id: "ended"
#     title: "Ended by Parks in 2023"
#     facts: {"before-expiry": true, terminated: true}
#     expect: {allow: false, because: ["not-ended"]}
test_ended if {
	answer := policy.decision with input as {"facts": {"before-expiry": true, "terminated": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-ended"}
}

# What it refuses in "In 2026, not renewed", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_now_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"before-expiry": false,
		"terminated": false,
		"clause": "the-greenthumb-agreement-in-effect",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Ended by Parks in 2023", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_ended_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"before-expiry": true,
		"terminated": true,
		"clause": "the-greenthumb-agreement-in-effect",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
