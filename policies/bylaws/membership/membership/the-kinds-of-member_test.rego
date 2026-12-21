# The examples of The kinds of member, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook["11th.garden"].tests["the-kinds-of-member_test"]

import data.handbook["11th.garden"].policies["the-kinds-of-member"] as policy
import rego.v1

# Example: Voted in as a full member last year
# The members voted them a full member, they were never reduced to a key member,
# the members voted them a new member, they began the new membership process,
# and they were never voted a Friend.
# The answer should be a full member.

# METADATA
# title: "Voted in as a full member last year"
# custom:
#   example:
#     id: "a-tree"
#     title: "Voted in as a full member last year"
#     facts:
#       "voted-full": true
#       reduced: false
#       "voted-new": true
#       "on-probation": true
#       "voted-friend": false
#     expect: {outcome: "full"}
test_a_tree if {
	answer := policy.decision with input as {"facts": {
		"voted-full": true,
		"reduced": false,
		"voted-new": true,
		"on-probation": true,
		"voted-friend": false,
	}}
	answer.outcome == "full"
}

# Example: A full member who missed four meetings in a row
# The members voted them a full member, they were reduced to a key member,
# the members voted them a new member, they began the new membership process,
# and they were never voted a Friend.
# The answer should be a key member.

# METADATA
# title: "A full member who missed four meetings in a row"
# custom:
#   example:
#     id: "missed-meetings"
#     title: "A full member who missed four meetings in a row"
#     facts:
#       "voted-full": true
#       reduced: true
#       "voted-new": true
#       "on-probation": true
#       "voted-friend": false
#     expect: {outcome: "key"}
test_missed_meetings if {
	answer := policy.decision with input as {"facts": {
		"voted-full": true,
		"reduced": true,
		"voted-new": true,
		"on-probation": true,
		"voted-friend": false,
	}}
	answer.outcome == "key"
}

# Example: Voted a Sapling in May
# They were never voted a full member, they were never reduced to a key member,
# the members voted them a new member, they began the new membership process,
# and they were never voted a Friend.
# The answer should be a new member, a Sapling.

# METADATA
# title: "Voted a Sapling in May"
# custom:
#   example:
#     id: "a-sapling"
#     title: "Voted a Sapling in May"
#     facts:
#       "voted-full": false
#       reduced: false
#       "voted-new": true
#       "on-probation": true
#       "voted-friend": false
#     expect: {outcome: "new"}
test_a_sapling if {
	answer := policy.decision with input as {"facts": {
		"voted-full": false,
		"reduced": false,
		"voted-new": true,
		"on-probation": true,
		"voted-friend": false,
	}}
	answer.outcome == "new"
}

# Example: Applied last week
# They were never voted a full member, they were never reduced to a key member,
# they were never voted a new member, they began the new membership process,
# and they were never voted a Friend.
# The answer should be a Sprout, on probation.

# METADATA
# title: "Applied last week"
# custom:
#   example:
#     id: "a-sprout"
#     title: "Applied last week"
#     facts:
#       "voted-full": false
#       reduced: false
#       "voted-new": false
#       "on-probation": true
#       "voted-friend": false
#     expect: {outcome: "sprout"}
test_a_sprout if {
	answer := policy.decision with input as {"facts": {
		"voted-full": false,
		"reduced": false,
		"voted-new": false,
		"on-probation": true,
		"voted-friend": false,
	}}
	answer.outcome == "sprout"
}

# Example: A neighbor who donates mulch, voted a Friend
# They were never voted a full member, they were never reduced to a key member,
# they were never voted a new member, they never began the new membership
# process, and the members voted them a Friend of the garden.
# The answer should be a Friend of the garden.

# METADATA
# title: "A neighbor who donates mulch, voted a Friend"
# custom:
#   example:
#     id: "a-friend"
#     title: "A neighbor who donates mulch, voted a Friend"
#     facts:
#       "voted-full": false
#       reduced: false
#       "voted-new": false
#       "on-probation": false
#       "voted-friend": true
#     expect: {outcome: "friend"}
test_a_friend if {
	answer := policy.decision with input as {"facts": {
		"voted-full": false,
		"reduced": false,
		"voted-new": false,
		"on-probation": false,
		"voted-friend": true,
	}}
	answer.outcome == "friend"
}

# Example: Someone passing by during open hours
# They were never voted a full member, they were never reduced to a key member,
# they were never voted a new member, they never began the new membership
# process, and they were never voted a Friend.
# The answer should be a visitor.

# METADATA
# title: "Someone passing by during open hours"
# custom:
#   example:
#     id: "passing-by"
#     title: "Someone passing by during open hours"
#     facts:
#       "voted-full": false
#       reduced: false
#       "voted-new": false
#       "on-probation": false
#       "voted-friend": false
#     expect: {outcome: "visitor"}
test_passing_by if {
	answer := policy.decision with input as {"facts": {
		"voted-full": false,
		"reduced": false,
		"voted-new": false,
		"on-probation": false,
		"voted-friend": false,
	}}
	answer.outcome == "visitor"
}
