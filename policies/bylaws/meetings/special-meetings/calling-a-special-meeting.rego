# METADATA
# title: "Calling a special meeting"
# description: >-
#   Something that cannot wait for the next general meeting can be brought to
#   the members.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#calling-a-special-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "calling-a-special-meeting"
#     title: "Calling a special meeting"
#     comments: "file://./comments.md#calling-a-special-meeting"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A special meeting"
#     action: "be called"
#     facts:
#       - id: "officer-calling"
#         type: "yes-no"
#         label: "an officer or a committee head calls it,
#           or the Chair for an unsettled grievance"
#         negative: "no officer or committee head calls it"
#       - id: "members-demanding"
#         type: "number"
#         label: "the number of members asking for it"
#       - id: "voting-members"
#         type: "number"
#         label: "the number of members"
#     requirements:
#       - id: "called-by"
#         condition:
#           match: "any"
#           tests:
#             - fact: "officer-calling"
#               is: true
#             - fact: "members-demanding"
#               compare: "at-least"
#               to:
#                 share: {numerator: 1, denominator: 4, of: "voting-members"}
#         reason: "An officer or a committee head calls it,
#           or 25% of the members do; the Chair calls one for a grievance not
#           settled in three days."
#     standard: "meetings.fairgarden.org/policies/special-meetings"
package handbook["11th.garden"].policies["calling-a-special-meeting"]

import rego.v1

# METADATA
# title: "Calling a special meeting"
# description: "A special meeting may be called only
#   if at least one of these is true:\n  (i) an officer
#   or a committee head calls it, or the Chair for an unsettled
#   grievance;\n  (ii) the number of members asking for it is at least 25% of
#   the members."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "officer-calling"
#     - "members-demanding"
#     - "voting-members"
#   standard: "meetings.fairgarden.org/policies/special-meetings"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# officer-calling: whether an officer or a committee head calls it,
# or the Chair for an unsettled grievance; true or false
# members-demanding: the number of members asking for it; a number
# voting-members: the number of members; a number
told_fact("officer-calling") := input.facts["officer-calling"] if is_boolean(input.facts["officer-calling"])

told_fact("members-demanding") := input.facts["members-demanding"] if is_number(input.facts["members-demanding"])

told_fact("voting-members") := input.facts["voting-members"] if is_number(input.facts["voting-members"])

fact_pairs contains [id, value] if {
	some id in ["officer-calling", "members-demanding", "voting-members"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["officer-calling", "members-demanding", "voting-members"]; not id in told]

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
#       (i) an officer or a committee head calls it,
#           or the Chair for an unsettled grievance;
#       (ii) the number of members asking for it is at least 25% of the members
met contains "called-by" if facts["officer-calling"] == true

met contains "called-by" if hundredths(facts["members-demanding"]) * 4 >= 1 * hundredths(facts["voting-members"])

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
#     "called-by": "An officer or a committee head calls it,
#       or 25% of the members do; the Chair calls one for a grievance not
#       settled in three days."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
