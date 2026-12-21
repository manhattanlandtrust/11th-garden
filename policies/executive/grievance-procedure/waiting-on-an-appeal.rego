# METADATA
# title: "Waiting on an appeal"
# description: >-
#   A suspension that may not be needed can wait for the Executive Body
#   to decide.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#waiting-on-an-appeal"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "waiting-on-an-appeal"
#     title: "Waiting on an appeal"
#     comments: "file://./comments.md#waiting-on-an-appeal"
#     kind: "permission"
#     topic: "grievances"
#     subject: "A suspension"
#     action: "wait until the Executive Body decides"
#     facts:
#       - id: "chair-agrees"
#         type: "yes-no"
#         label: "the Chair agrees to wait"
#         negative: "the Chair does not agree to wait"
#       - id: "coordinator-agrees"
#         type: "yes-no"
#         label: "the Grievance Coordinator agrees to wait"
#         negative: "the Grievance Coordinator does not agree to wait"
#       - id: "members-agreeing"
#         type: "number"
#         label: "the number of voting members who agree to wait"
#       - id: "voting-members"
#         type: "number"
#         label: "the number of voting members"
#     requirements:
#       - id: "agreed"
#         condition:
#           match: "any"
#           tests:
#             - fact: "chair-agrees"
#               is: true
#             - fact: "coordinator-agrees"
#               is: true
#             - fact: "members-agreeing"
#               compare: "at-least"
#               to:
#                 share: {numerator: 1, denominator: 4, of: "voting-members"}
#         reason: "25% of the voting members, the Chair,
#           or the Grievance Coordinator agree to wait."
#     standard: "membership.fairgarden.org/policies/appeal-waiting"
package handbook["11th.garden"].policies["waiting-on-an-appeal"]

import rego.v1

# METADATA
# title: "Waiting on an appeal"
# description: "A suspension may wait until the Executive Body decides only
#   if at least one of these is true:\n  (i) the Chair agrees to wait;\n  (ii)
#   the Grievance Coordinator agrees to wait;\n  (iii) the number of voting
#   members who agree to wait is at least 25% of the voting members."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "chair-agrees"
#     - "coordinator-agrees"
#     - "members-agreeing"
#     - "voting-members"
#   standard: "membership.fairgarden.org/policies/appeal-waiting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# chair-agrees: whether the Chair agrees to wait; true or false
# coordinator-agrees: whether the Grievance Coordinator agrees to wait;
# true or false
# members-agreeing: the number of voting members who agree to wait; a number
# voting-members: the number of voting members; a number
told_fact("chair-agrees") := input.facts["chair-agrees"] if is_boolean(input.facts["chair-agrees"])

told_fact("coordinator-agrees") := input.facts["coordinator-agrees"] if is_boolean(input.facts["coordinator-agrees"])

told_fact("members-agreeing") := input.facts["members-agreeing"] if is_number(input.facts["members-agreeing"])

told_fact("voting-members") := input.facts["voting-members"] if is_number(input.facts["voting-members"])

fact_pairs contains [id, value] if {
	some id in ["chair-agrees", "coordinator-agrees", "members-agreeing", "voting-members"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["chair-agrees", "coordinator-agrees", "members-agreeing", "voting-members"]
	not id in told
]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) the Chair agrees to wait;
#       (ii) the Grievance Coordinator agrees to wait;
#       (iii) the number of voting members who agree to wait is at least 25% of
#             the voting members
met contains "agreed" if facts["chair-agrees"] == true

met contains "agreed" if facts["coordinator-agrees"] == true

met contains "agreed" if hundredths(facts["members-agreeing"]) * 4 >= 1 * hundredths(facts["voting-members"])

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     agreed: "25% of the voting members, the Chair,
#       or the Grievance Coordinator agree to wait."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
