# The examples of Ending the GreenThumb agreement, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["ending-the-greenthumb-agreement_test"]

import data.handbook["11th.garden"].policies["ending-the-greenthumb-agreement"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: A letter a month ahead
# The notice is in writing and the time between the notice
# and the end is 30 days.
# The answer should be yes.

# METADATA
# title: "A letter a month ahead"
# custom:
#   example:
#     id: "a-month"
#     title: "A letter a month ahead"
#     facts: {"in-writing": true, "notice-days": 30}
#     expect: {allow: true}
test_a_month if {
	answer := policy.decision with input as {"facts": {"in-writing": true, "notice-days": 30}}
	answer.allow == true
}

# Example: A week’s notice
# The notice is in writing and the time between the notice
# and the end is 7 days.
# The answer should be no.

# METADATA
# title: "A week’s notice"
# custom:
#   example:
#     id: "a-week"
#     title: "A week’s notice"
#     facts: {"in-writing": true, "notice-days": 7}
#     expect: {allow: false, because: ["notice"]}
test_a_week if {
	answer := policy.decision with input as {"facts": {"in-writing": true, "notice-days": 7}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# What it refuses in "A week’s notice", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_a_week_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"in-writing": true,
		"notice-days": 7,
		"clause": "ending-the-greenthumb-agreement",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
