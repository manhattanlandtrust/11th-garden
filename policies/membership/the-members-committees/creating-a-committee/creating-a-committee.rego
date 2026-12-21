# METADATA
# title: "Creating a committee"
# description: >-
#   The members can take on new work by giving it a committee of its own.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#creating-a-committee"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "creating-a-committee"
#     title: "Creating a committee"
#     comments: "file://./comments.md#creating-a-committee"
#     kind: "permission"
#     topic: "meetings"
#     subject: "The members"
#     action: "create a committee"
#     facts:
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for it"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast"
#       - id: "head-on-the-executive"
#         type: "yes-no"
#         label: "its head would sit on the Executive Body"
#         negative: "its head would not sit on the Executive Body"
#     requirements:
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "votes-cast"}}
#         reason: "By a majority vote."
#       - id: "not-on-the-executive"
#         condition:
#           match: "all"
#           tests: [{fact: "head-on-the-executive", is: false}]
#         reason: "Its head is not a member of the Executive Body,
#           which the by-laws make of the officers
#           and the heads of their four committees."
#     standard: "procedure.fairgarden.org/policies/committee-creation"
package handbook["11th.garden"].policies["creating-a-committee"]

import rego.v1

# METADATA
# title: "Creating a committee"
# description: >-
#   The members may create a committee only if all of these are true:
#
#   (a) the number of votes for it is more than 50% of the votes cast;
#
#   (b) its head would not sit on the Executive Body.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "votes-for"
#     - "votes-cast"
#     - "head-on-the-executive"
#   standard: "procedure.fairgarden.org/policies/committee-creation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# votes-for: the number of votes for it; a number
# votes-cast: the number of votes cast; a number
# head-on-the-executive: whether its head would sit on the Executive Body;
# true or false
told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

told_fact("head-on-the-executive") := input.facts["head-on-the-executive"] if {
	is_boolean(input.facts["head-on-the-executive"])
}

fact_pairs contains [id, value] if {
	some id in ["votes-for", "votes-cast", "head-on-the-executive"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["votes-for", "votes-cast", "head-on-the-executive"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of votes for it is more than 50% of the votes cast
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["votes-cast"])

# (b) its head would not sit on the Executive Body
met contains "not-on-the-executive" if facts["head-on-the-executive"] == false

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
#     majority: "By a majority vote."
#     "not-on-the-executive": "Its head is not a member of the Executive Body,
#       which the by-laws make of the officers and the heads of their
#       four committees."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"creating-a-committee": {
		"says": "Create a committee",
		"outcome": "membership-2",
		"label": "the members",
		"authority": "membership",
	},
}
