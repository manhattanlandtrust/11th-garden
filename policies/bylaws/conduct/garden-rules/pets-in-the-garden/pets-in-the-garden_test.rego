# The examples of Pets in the garden, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook["11th.garden"].tests["pets-in-the-garden_test"]

import data.handbook["11th.garden"].policies["pets-in-the-garden"] as policy
import data.org.fairgarden.operations.policies.animals as standard
import rego.v1

# Example: A dog on a leash, walked to the curb
# It is on a leash and it uses the curb outside the garden.
# The answer should be yes.

# METADATA
# title: "A dog on a leash, walked to the curb"
# custom:
#   example:
#     id: "a-dog"
#     title: "A dog on a leash, walked to the curb"
#     facts: {"on-a-leash": true, "cleans-up": true}
#     expect: {allow: true}
test_a_dog if {
	answer := policy.decision with input as {"facts": {"on-a-leash": true, "cleans-up": true}}
	answer.allow == true
}

# Example: A dog running loose
# It is off its leash and it uses the curb outside the garden.
# The answer should be no, because of (a).

# METADATA
# title: "A dog running loose"
# custom:
#   example:
#     id: "loose"
#     title: "A dog running loose"
#     facts: {"on-a-leash": false, "cleans-up": true}
#     expect: {allow: false, because: ["leash"]}
test_loose if {
	answer := policy.decision with input as {"facts": {"on-a-leash": false, "cleans-up": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"leash"}
}

# Example: A dog in the flower beds
# It is on a leash and it relieves itself in the garden.
# The answer should be no, because of (b).

# METADATA
# title: "A dog in the flower beds"
# custom:
#   example:
#     id: "in-the-beds"
#     title: "A dog in the flower beds"
#     facts: {"on-a-leash": true, "cleans-up": false}
#     expect: {allow: false, because: ["curb"]}
test_in_the_beds if {
	answer := policy.decision with input as {"facts": {"on-a-leash": true, "cleans-up": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"curb"}
}

# What it allows in "A dog on a leash, walked to the curb",
# nothing these documents follow refuses outright in the standard it answers.
test_a_dog_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"on-a-leash": true, "cleans-up": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["pets-in-the-garden"].decision`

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
