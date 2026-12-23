# The examples of The next step, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook["11th.garden"].tests["the-next-step_test"]

import data.handbook["11th.garden"].policies["the-next-step"] as policy
import rego.v1

# Example: Litter, the first time
# How serious it is is a minor issue and the last step already taken is
# none yet.
# The answer should be a verbal warning, from the Chair
# or the Grievance Coordinator.

# METADATA
# title: "Litter, the first time"
# custom:
#   example:
#     id: "first-time"
#     title: "Litter, the first time"
#     facts: {severity: "minor", "last-step": "none"}
#     expect: {outcome: "verbal"}
test_first_time if {
	answer := policy.decision with input as {"facts": {"severity": "minor", "last-step": "none"}}
	answer.outcome == "verbal"
}

# Example: Litter again, after a verbal warning
# How serious it is is a minor issue and the last step already taken is a
# verbal warning.
# The answer should be a written warning, from the Chair
# or the Grievance Coordinator.

# METADATA
# title: "Litter again, after a verbal warning"
# custom:
#   example:
#     id: "again"
#     title: "Litter again, after a verbal warning"
#     facts: {severity: "minor", "last-step": "warned"}
#     expect: {outcome: "written"}
test_again if {
	answer := policy.decision with input as {"facts": {"severity": "minor", "last-step": "warned"}}
	answer.outcome == "written"
}

# Example: Litter a third time
# How serious it is is a minor issue and the last step already taken is a
# written warning.
# The answer should be a $20 fine.

# METADATA
# title: "Litter a third time"
# custom:
#   example:
#     id: "third-litter"
#     title: "Litter a third time"
#     facts: {severity: "minor", "last-step": "warned-in-writing"}
#     expect: {outcome: "fine"}
test_third_litter if {
	answer := policy.decision with input as {"facts": {"severity": "minor", "last-step": "warned-in-writing"}}
	answer.outcome == "fine"
}

# Example: Stealing, after a written warning
# How serious it is is a serious issue and the last step already taken is a
# written warning.
# The answer should be suspension of event attendance for 2 weeks.

# METADATA
# title: "Stealing, after a written warning"
# custom:
#   example:
#     id: "stealing"
#     title: "Stealing, after a written warning"
#     facts: {severity: "serious", "last-step": "warned-in-writing"}
#     expect: {outcome: "events-two-weeks"}
test_stealing if {
	answer := policy.decision with input as {"facts": {"severity": "serious", "last-step": "warned-in-writing"}}
	answer.outcome == "events-two-weeks"
}

# Example: Stealing again, after two weeks without events
# How serious it is is a serious issue and the last step already taken is two
# weeks without events.
# The answer should be suspension of event attendance for another month.

# METADATA
# title: "Stealing again, after two weeks without events"
# custom:
#   example:
#     id: "again-serious"
#     title: "Stealing again, after two weeks without events"
#     facts: {severity: "serious", "last-step": "events-two-weeks"}
#     expect: {outcome: "events-a-month"}
test_again_serious if {
	answer := policy.decision with input as {"facts": {"severity": "serious", "last-step": "events-two-weeks"}}
	answer.outcome == "events-a-month"
}

# Example: A gate left open, after a month without events
# How serious it is is a serious issue and the last step already taken is a
# month without events.
# The answer should be suspension of visiting privileges for 2 weeks.

# METADATA
# title: "A gate left open, after a month without events"
# custom:
#   example:
#     id: "visits"
#     title: "A gate left open, after a month without events"
#     facts: {severity: "serious", "last-step": "events-a-month"}
#     expect: {outcome: "visits-two-weeks"}
test_visits if {
	answer := policy.decision with input as {"facts": {"severity": "serious", "last-step": "events-a-month"}}
	answer.outcome == "visits-two-weeks"
}

# Example: Abuse, after every step
# How serious it is is a serious issue and the last step already taken is a
# month without visiting.
# The answer should be suspension of visiting privileges for another month.

# METADATA
# title: "Abuse, after every step"
# custom:
#   example:
#     id: "final"
#     title: "Abuse, after every step"
#     facts: {severity: "serious", "last-step": "visits-a-month"}
#     expect: {outcome: "visits-a-month"}
test_final if {
	answer := policy.decision with input as {"facts": {"severity": "serious", "last-step": "visits-a-month"}}
	answer.outcome == "visits-a-month"
}
