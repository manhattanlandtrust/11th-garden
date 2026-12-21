# The examples of Notices under the GreenThumb agreement, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["greenthumb-notices_test"]

import data.handbook["11th.garden"].policies["greenthumb-notices"] as policy
import data.org.fairgarden.procedure.policies["partnership-agreement"] as agreement
import rego.v1

# Example: A letter and an email
# It was sent by first class mail and it was sent by email.
# The answer should be yes.

# METADATA
# title: "A letter and an email"
# custom:
#   example:
#     id: "both"
#     title: "A letter and an email"
#     facts: {"by-mail": true, "by-email": true}
#     expect: {allow: true}
test_both if {
	answer := policy.decision with input as {"facts": {"by-mail": true, "by-email": true}}
	answer.allow == true
}

# Example: An email alone
# It was not sent by mail and it was sent by email.
# The answer should be no.

# METADATA
# title: "An email alone"
# custom:
#   example:
#     id: "email-only"
#     title: "An email alone"
#     facts: {"by-mail": false, "by-email": true}
#     expect: {allow: false, because: ["both-ways"]}
test_email_only if {
	answer := policy.decision with input as {"facts": {"by-mail": false, "by-email": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"both-ways"}
}

# What it refuses in "An email alone", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_email_only_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"by-mail": false,
		"by-email": true,
		"clause": "greenthumb-notices",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
