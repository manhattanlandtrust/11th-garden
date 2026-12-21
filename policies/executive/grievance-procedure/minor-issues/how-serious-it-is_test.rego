# The examples of How serious an offense is, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["how-serious-it-is_test"]

import data.handbook["11th.garden"].policies["how-serious-it-is"] as policy
import rego.v1

# Example: Cups left on the benches
# What they did is littering, or not cleaning correctly before closing.
# The answer should be a minor issue.

# METADATA
# title: "Cups left on the benches"
# custom:
#   example:
#     id: "litter"
#     title: "Cups left on the benches"
#     facts: {offense: "littering"}
#     expect: {outcome: "minor"}
test_litter if {
	answer := policy.decision with input as {"facts": {"offense": "littering"}}
	answer.outcome == "minor"
}

# Example: A key lent to a friend
# What they did is giving away the garden key.
# The answer should be a serious issue.

# METADATA
# title: "A key lent to a friend"
# custom:
#   example:
#     id: "key"
#     title: "A key lent to a friend"
#     facts: {offense: "giving-away-a-key"}
#     expect: {outcome: "serious"}
test_key if {
	answer := policy.decision with input as {"facts": {"offense": "giving-away-a-key"}}
	answer.outcome == "serious"
}

# Example: Still there, the garden open, at 10:30 pm
# What they did is being in the garden open after 10 pm.
# The answer should be a serious issue.

# METADATA
# title: "Still there, the garden open, at 10:30 pm"
# custom:
#   example:
#     id: "late"
#     title: "Still there, the garden open, at 10:30 pm"
#     facts: {offense: "after-ten"}
#     expect: {outcome: "serious"}
test_late if {
	answer := policy.decision with input as {"facts": {"offense": "after-ten"}}
	answer.outcome == "serious"
}

# Example: Something neither list names
# What they did is something else.
# The answer should be neither: the procedure does not list it.

# METADATA
# title: "Something neither list names"
# custom:
#   example:
#     id: "other"
#     title: "Something neither list names"
#     facts: {offense: "other"}
#     expect: {outcome: "unlisted"}
test_other if {
	answer := policy.decision with input as {"facts": {"offense": "other"}}
	answer.outcome == "unlisted"
}
