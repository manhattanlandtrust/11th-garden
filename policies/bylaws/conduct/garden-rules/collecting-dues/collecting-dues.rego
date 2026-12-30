# METADATA
# title: "Collecting dues"
# description: >-
#   Dues come in at the start of the season, when memberships are renewed.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#collecting-dues"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "collecting-dues"
#     title: "Collecting dues"
#     comments: "file://./comments.md#collecting-dues"
#     kind: "permission"
#     topic: "money"
#     subject: "A member’s dues"
#     verb: "are"
#     action: "collected as they should be"
#     terms:
#       - id: "month"
#         label: "The month the dues are collected in"
#         type: "months"
#         value: ["march"]
#     facts:
#       - id: "in-collection-month"
#         type: "yes-no"
#         label: "they are collected in March"
#         negative: "they are collected in another month"
#       - id: "arranged-otherwise"
#         type: "yes-no"
#         label: "other arrangements were made"
#         negative: "no other arrangements were made"
#     requirements:
#       - id: "march"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "in-collection-month", is: true}
#             - {fact: "arranged-otherwise", is: true}
#         reason: "Dues are collected during March
#           unless other arrangements are made."
#     standard: "membership.fairgarden.org/policies/dues-collection"
package handbook["11th.garden"].policies["collecting-dues"]

import rego.v1

# METADATA
# title: "Collecting dues"
# description: >-
#   A member’s dues are collected as they should be only
#   if at least one of these is true:
#     (i) they are collected in March;
#     (ii) other arrangements were made.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "in-collection-month"
#     - "arranged-otherwise"
#   terms:
#     - "month"
#   standard: "membership.fairgarden.org/policies/dues-collection"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# The month the dues are collected in
	"month": ["march"],
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-collection-month: whether they are collected in March; true or false
# arranged-otherwise: whether other arrangements were made; true or false
told_fact("in-collection-month") := input.facts["in-collection-month"] if is_boolean(input.facts["in-collection-month"])

told_fact("arranged-otherwise") := input.facts["arranged-otherwise"] if is_boolean(input.facts["arranged-otherwise"])

fact_pairs contains [id, value] if {
	some id in ["in-collection-month", "arranged-otherwise"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-collection-month", "arranged-otherwise"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) they are collected in March;
#       (ii) other arrangements were made
met contains "march" if facts["in-collection-month"] == true

met contains "march" if facts["arranged-otherwise"] == true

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
#     march: "Dues are collected during March unless other arrangements
#       are made."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
