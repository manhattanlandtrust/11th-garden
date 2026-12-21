# METADATA
# title: "Serving food"
# description: >-
#   Providing food to the public is taken very seriously by the city of New
#   York. Not only does the garden not have a properly cleaned kitchen,
#   its members are not trained or permitted to prepare food.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#serving-food"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "serving-food"
#     title: "Serving food"
#     comments: "file://./comments.md#serving-food"
#     kind: "permission"
#     topic: "safety"
#     subject: "Food"
#     action: "be served to the public in the garden"
#     terms:
#       - id: "permit-fee"
#         label: "What a temporary food permit costs a year"
#         type: "money"
#         value: 70
#     facts:
#       - id: "temporary-food-permit"
#         type: "yes-no"
#         label: "the garden has a temporary food service establishment permit
#           for it"
#         negative: "the garden has no food permit"
#       - id: "home-processed-safe"
#         type: "yes-no"
#         label: "it is a “safe” food, made by a registered home processor
#           and labeled"
#         negative: "it is not such a food"
#     requirements:
#       - id: "permitted"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "temporary-food-permit", is: true}
#             - {fact: "home-processed-safe", is: true}
#         reason: "Food prepared or handled and served to the public needs the
#           Department of Health’s temporary food service establishment permit;
#           “safe” foods, as baked goods, can be made at home by a registered
#           home processor, with a label."
#     standard: "operations.fairgarden.org/policies/food"
package handbook["11th.garden"].policies["serving-food"]

import rego.v1

# METADATA
# title: "Serving food"
# description: >-
#   Food may be served to the public in the garden only
#   if at least one of these is true:
#     (i) the garden has a temporary food service establishment permit for it;
#     (ii) it is a “safe” food, made by a registered home processor and labeled.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "temporary-food-permit"
#     - "home-processed-safe"
#   terms:
#     - "permit-fee"
#   standard: "operations.fairgarden.org/policies/food"
decision := {"allow": allow, "reasons": reasons, "missing": missing, "terms": terms}

# What it settles.
terms := {
	# What a temporary food permit costs a year
	"permit-fee": 70,
}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# temporary-food-permit: whether the garden has a temporary food service
# establishment permit for it; true or false
# home-processed-safe: whether it is a “safe” food,
# made by a registered home processor and labeled; true or false
told_fact("temporary-food-permit") := input.facts["temporary-food-permit"] if {
	is_boolean(input.facts["temporary-food-permit"])
}

told_fact("home-processed-safe") := input.facts["home-processed-safe"] if is_boolean(input.facts["home-processed-safe"])

fact_pairs contains [id, value] if {
	some id in ["temporary-food-permit", "home-processed-safe"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["temporary-food-permit", "home-processed-safe"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) the garden has a temporary food service establishment permit for it;
#       (ii) it is a “safe” food, made by a registered home processor
#            and labeled
met contains "permitted" if facts["temporary-food-permit"] == true

met contains "permitted" if facts["home-processed-safe"] == true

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
#     permitted: "Food prepared or handled and served to the public needs the
#       Department of Health’s temporary food service establishment permit;
#       “safe” foods, as baked goods, can be made at home by a registered home
#       processor, with a label."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
