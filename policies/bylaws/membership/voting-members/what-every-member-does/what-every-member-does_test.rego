# The examples of What every member does, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["what-every-member-does_test"]

import data.handbook["11th.garden"].policies["what-every-member-does"] as policy
import rego.v1

# Example: A key member who keeps the rules, and whose phone number is current
# They abide by the MLT license agreement, they fulfill the mission statement,
# they comply with the garden by-laws, they act in a courteous manner,
# their contact information is current, and they maintain the security
# and safety of the garden.
# The answer should be yes.

# METADATA
# title: "A key member who keeps the rules, and whose phone number is current"
# custom:
#   example:
#     id: "all-well"
#     title: "A key member who keeps the rules, and
#       whose phone number is current"
#     facts:
#       "keeps-the-license": true
#       "fulfills-the-mission": true
#       "keeps-the-bylaws": true
#       courteous: true
#       "contact-current": true
#       "garden-kept-safe": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-license": true,
		"fulfills-the-mission": true,
		"keeps-the-bylaws": true,
		"courteous": true,
		"contact-current": true,
		"garden-kept-safe": true,
	}}
	answer.allow == true
}

# Example: Beer at a birthday in the garden
# They break the MLT license agreement, they fulfill the mission statement,
# they comply with the garden by-laws, they act in a courteous manner,
# their contact information is current, and they maintain the security
# and safety of the garden.
# The answer should be no, because of (a).

# METADATA
# title: "Beer at a birthday in the garden"
# custom:
#   example:
#     id: "not-keeps-the-license"
#     title: "Beer at a birthday in the garden"
#     facts:
#       "keeps-the-license": false
#       "fulfills-the-mission": true
#       "keeps-the-bylaws": true
#       courteous: true
#       "contact-current": true
#       "garden-kept-safe": true
#     expect: {allow: false, because: ["keeps-the-license"]}
test_not_keeps_the_license if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-license": false,
		"fulfills-the-mission": true,
		"keeps-the-bylaws": true,
		"courteous": true,
		"contact-current": true,
		"garden-kept-safe": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"keeps-the-license"}
}

# Example: Turning newcomers away at the gate
# They abide by the MLT license agreement, they act against the mission
# statement, they comply with the garden by-laws,
# they act in a courteous manner, their contact information is current,
# and they maintain the security and safety of the garden.
# The answer should be no, because of (b).

# METADATA
# title: "Turning newcomers away at the gate"
# custom:
#   example:
#     id: "not-fulfills-the-mission"
#     title: "Turning newcomers away at the gate"
#     facts:
#       "keeps-the-license": true
#       "fulfills-the-mission": false
#       "keeps-the-bylaws": true
#       courteous: true
#       "contact-current": true
#       "garden-kept-safe": true
#     expect: {allow: false, because: ["fulfills-the-mission"]}
test_not_fulfills_the_mission if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-license": true,
		"fulfills-the-mission": false,
		"keeps-the-bylaws": true,
		"courteous": true,
		"contact-current": true,
		"garden-kept-safe": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"fulfills-the-mission"}
}

# Example: Lending a key to a neighbor
# They abide by the MLT license agreement, they fulfill the mission statement,
# they break the garden by-laws, they act in a courteous manner,
# their contact information is current, and they maintain the security
# and safety of the garden.
# The answer should be no, because of (c).

# METADATA
# title: "Lending a key to a neighbor"
# custom:
#   example:
#     id: "not-keeps-the-bylaws"
#     title: "Lending a key to a neighbor"
#     facts:
#       "keeps-the-license": true
#       "fulfills-the-mission": true
#       "keeps-the-bylaws": false
#       courteous: true
#       "contact-current": true
#       "garden-kept-safe": true
#     expect: {allow: false, because: ["keeps-the-bylaws"]}
test_not_keeps_the_bylaws if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-license": true,
		"fulfills-the-mission": true,
		"keeps-the-bylaws": false,
		"courteous": true,
		"contact-current": true,
		"garden-kept-safe": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"keeps-the-bylaws"}
}

# Example: Shouting at a visitor
# They abide by the MLT license agreement, they fulfill the mission statement,
# they comply with the garden by-laws, they are discourteous,
# their contact information is current, and they maintain the security
# and safety of the garden.
# The answer should be no, because of (d).

# METADATA
# title: "Shouting at a visitor"
# custom:
#   example:
#     id: "not-courteous"
#     title: "Shouting at a visitor"
#     facts:
#       "keeps-the-license": true
#       "fulfills-the-mission": true
#       "keeps-the-bylaws": true
#       courteous: false
#       "contact-current": true
#       "garden-kept-safe": true
#     expect: {allow: false, because: ["courteous"]}
test_not_courteous if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-license": true,
		"fulfills-the-mission": true,
		"keeps-the-bylaws": true,
		"courteous": false,
		"contact-current": true,
		"garden-kept-safe": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"courteous"}
}

# Example: A phone number that no longer works
# They abide by the MLT license agreement, they fulfill the mission statement,
# they comply with the garden by-laws, they act in a courteous manner,
# their contact information is out of date, and they maintain the security
# and safety of the garden.
# The answer should be no, because of (e).

# METADATA
# title: "A phone number that no longer works"
# custom:
#   example:
#     id: "not-contact-current"
#     title: "A phone number that no longer works"
#     facts:
#       "keeps-the-license": true
#       "fulfills-the-mission": true
#       "keeps-the-bylaws": true
#       courteous: true
#       "contact-current": false
#       "garden-kept-safe": true
#     expect: {allow: false, because: ["contact-current"]}
test_not_contact_current if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-license": true,
		"fulfills-the-mission": true,
		"keeps-the-bylaws": true,
		"courteous": true,
		"contact-current": false,
		"garden-kept-safe": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"contact-current"}
}

# Example: Leaving a ladder against the fence
# They abide by the MLT license agreement, they fulfill the mission statement,
# they comply with the garden by-laws, they act in a courteous manner,
# their contact information is current, and they leave the garden unsafe,
# or open.
# The answer should be no, because of (f).

# METADATA
# title: "Leaving a ladder against the fence"
# custom:
#   example:
#     id: "not-garden-kept-safe"
#     title: "Leaving a ladder against the fence"
#     facts:
#       "keeps-the-license": true
#       "fulfills-the-mission": true
#       "keeps-the-bylaws": true
#       courteous: true
#       "contact-current": true
#       "garden-kept-safe": false
#     expect: {allow: false, because: ["garden-kept-safe"]}
test_not_garden_kept_safe if {
	answer := policy.decision with input as {"facts": {
		"keeps-the-license": true,
		"fulfills-the-mission": true,
		"keeps-the-bylaws": true,
		"courteous": true,
		"contact-current": true,
		"garden-kept-safe": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"garden-kept-safe"}
}
