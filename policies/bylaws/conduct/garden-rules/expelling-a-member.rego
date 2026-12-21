# METADATA
# title: "Expelling a member"
# description: >-
#   The garden can part with someone who steals, harasses or abuses,
#   or raises money in its name without leave.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#expelling-a-member"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "expelling-a-member"
#     title: "Expelling a member"
#     comments: "file://./comments.md#expelling-a-member"
#     kind: "permission"
#     topic: "conduct"
#     subject: "The members"
#     action: "expel a member"
#     facts:
#       - id: "stole"
#         type: "yes-no"
#         label: "they stole in the garden"
#         negative: "they stole nothing"
#       - id: "harassed"
#         type: "yes-no"
#         label: "they harassed or abused another member"
#         negative: "they harassed nobody"
#       - id: "raised-money-unapproved"
#         type: "yes-no"
#         label: "they raised money in the garden’s name without permission"
#         negative: "they raised no money without permission"
#       - id: "results-unreported"
#         type: "yes-no"
#         label: "they raised money in the garden’s name
#           and did not report the results"
#         negative: "they reported the results of any money they raised"
#       - id: "consensus"
#         type: "yes-no"
#         label: "the membership agreed by consensus"
#         negative: "the membership did not agree"
#     requirements:
#       - id: "cause"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "stole", is: true}
#             - {fact: "harassed", is: true}
#             - {fact: "raised-money-unapproved", is: true}
#             - {fact: "results-unreported", is: true}
#         reason: "Expulsion is for stealing in the garden,
#           harassing or abusing another member,
#           or raising money in the garden’s name without permission
#           or without reporting the results to the Executive Body."
#       - id: "consensus"
#         condition: {match: "all", tests: [{fact: "consensus", is: true}]}
#         unless:
#           match: "any"
#           tests:
#             - {fact: "stole", is: true}
#             - {fact: "raised-money-unapproved", is: true}
#             - {fact: "results-unreported", is: true}
#         reason: "For harassment or abuse, by a consensus vote of
#           the membership."
#     standard: "membership.fairgarden.org/policies/expulsion"
package handbook["11th.garden"].policies["expelling-a-member"]

import rego.v1

# METADATA
# title: "Expelling a member"
# description: "The members may expel a member only
#   if all of these are true:\n(a) at least one of these is true:\n      (i)
#   they stole in the garden;\n      (ii) they harassed
#   or abused another member;\n      (iii) they raised money in the garden’s
#   name without permission;\n      (iv) they raised money in the garden’s name
#   and did not report the results;\n(b) the membership agreed by consensus,
#   unless at least one of these is true:\n      (i) they stole in the
#   garden;\n      (ii) they raised money in the garden’s name without
#   permission;\n      (iii) they raised money in the garden’s name
#   and did not report the results."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "stole"
#     - "harassed"
#     - "raised-money-unapproved"
#     - "results-unreported"
#     - "consensus"
#   standard: "membership.fairgarden.org/policies/expulsion"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# stole: whether they stole in the garden; true or false
# harassed: whether they harassed or abused another member; true or false
# raised-money-unapproved: whether they raised money in the garden’s name
# without permission; true or false
# results-unreported: whether they raised money in the garden’s name
# and did not report the results; true or false
# consensus: whether the membership agreed by consensus; true or false
told_fact("stole") := input.facts.stole if is_boolean(input.facts.stole)

told_fact("harassed") := input.facts.harassed if is_boolean(input.facts.harassed)

told_fact("raised-money-unapproved") := input.facts["raised-money-unapproved"] if {
	is_boolean(input.facts["raised-money-unapproved"])
}

told_fact("results-unreported") := input.facts["results-unreported"] if is_boolean(input.facts["results-unreported"])

told_fact("consensus") := input.facts.consensus if is_boolean(input.facts.consensus)

fact_pairs contains [id, value] if {
	some id in ["stole", "harassed", "raised-money-unapproved", "results-unreported", "consensus"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["stole", "harassed", "raised-money-unapproved", "results-unreported", "consensus"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) they stole in the garden;
#       (ii) they harassed or abused another member;
#       (iii) they raised money in the garden’s name without permission;
#       (iv) they raised money in the garden’s name
#            and did not report the results
met contains "cause" if facts.stole == true

met contains "cause" if facts.harassed == true

met contains "cause" if facts["raised-money-unapproved"] == true

met contains "cause" if facts["results-unreported"] == true

# (b) the membership agreed by consensus, unless at least one of these is true:
#       (i) they stole in the garden;
#       (ii) they raised money in the garden’s name without permission;
#       (iii) they raised money in the garden’s name
#             and did not report the results
met contains "consensus" if facts.consensus == true

# When (b) is not asked.
waived contains "consensus" if facts.stole == true

waived contains "consensus" if facts["raised-money-unapproved"] == true

waived contains "consensus" if facts["results-unreported"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     cause: "Expulsion is for stealing in the garden,
#       harassing or abusing another member, or raising money in the garden’s
#       name without permission or without reporting the results to the
#       Executive Body."
#     consensus: "For harassment or abuse, by a consensus vote of
#       the membership."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"expelling-a-member": {
		"says": "Expel a member",
		"outcome": "membership-2",
		"label": "the members",
		"authority": "membership",
	},
}
