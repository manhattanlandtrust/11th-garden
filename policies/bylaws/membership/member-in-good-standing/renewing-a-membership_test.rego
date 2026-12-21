# The examples of Renewing a membership, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["renewing-a-membership_test"]

import data.handbook["11th.garden"].policies["renewing-a-membership"] as policy
import data.org.fairgarden.membership.policies["good-standing"] as standard
import rego.v1

# Example: Hours done, meetings attended, dues paid
# They keep to the by-laws and they keep up their membership responsibilities.
# The answer should be yes.

# METADATA
# title: "Hours done, meetings attended, dues paid"
# custom:
#   example:
#     id: "all-kept"
#     title: "Hours done, meetings attended, dues paid"
#     facts: {"follows-rules": true, "takes-part": true}
#     expect: {allow: true}
test_all_kept if {
	answer := policy.decision with input as {"facts": {"follows-rules": true, "takes-part": true}}
	answer.allow == true
}

# Example: Expelled for stealing
# They have broken the by-laws and they keep up their
# membership responsibilities.
# The answer should be no, because of (a).

# METADATA
# title: "Expelled for stealing"
# custom:
#   example:
#     id: "expelled"
#     title: "Expelled for stealing"
#     facts: {"follows-rules": false, "takes-part": true}
#     expect: {allow: false, because: ["by-laws"]}
test_expelled if {
	answer := policy.decision with input as {"facts": {"follows-rules": false, "takes-part": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"by-laws"}
}

# Example: No hours and no meetings all year
# They keep to the by-laws and they have not kept up their responsibilities.
# The answer should be no, because of (b).

# METADATA
# title: "No hours and no meetings all year"
# custom:
#   example:
#     id: "gone-quiet"
#     title: "No hours and no meetings all year"
#     facts: {"follows-rules": true, "takes-part": false}
#     expect: {allow: false, because: ["responsibilities"]}
test_gone_quiet if {
	answer := policy.decision with input as {"facts": {"follows-rules": true, "takes-part": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"responsibilities"}
}

# What it allows in "Hours done, meetings attended, dues paid",
# nothing these documents follow refuses outright in the standard it answers.
test_all_kept_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"follows-rules": true,
		"takes-part": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["renewing-a-membership"].decision`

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
