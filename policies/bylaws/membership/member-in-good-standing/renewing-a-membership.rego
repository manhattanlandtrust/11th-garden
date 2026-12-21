# METADATA
# title: "Renewing a membership"
# description: >-
#   A member who keeps to the by-laws and their responsibilities stays a member,
#   year after year, without asking.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#renewing-a-membership"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "renewing-a-membership"
#     title: "Renewing a membership"
#     comments: "file://./comments.md#renewing-a-membership"
#     kind: "permission"
#     topic: "membership"
#     subject: "A membership"
#     verb: "is"
#     action: "renewed for the next year, by itself"
#     facts:
#       - id: "follows-rules"
#         type: "yes-no"
#         label: "they keep to the by-laws"
#         negative: "they have broken the by-laws"
#       - id: "takes-part"
#         type: "yes-no"
#         label: "they keep up their membership responsibilities"
#         negative: "they have not kept up their responsibilities"
#     requirements:
#       - id: "by-laws"
#         condition: {match: "all", tests: [{fact: "follows-rules", is: true}]}
#         reason: "They keep to the by-laws."
#       - id: "responsibilities"
#         condition: {match: "all", tests: [{fact: "takes-part", is: true}]}
#         reason: "They keep up their membership responsibilities."
#     standard: "membership.fairgarden.org/policies/good-standing"
package handbook["11th.garden"].policies["renewing-a-membership"]

import rego.v1

# METADATA
# title: "Renewing a membership"
# description: >-
#   A membership is renewed for the next year, by itself only
#   if all of these are true:
#
#   (a) they keep to the by-laws;
#
#   (b) they keep up their membership responsibilities.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "follows-rules"
#     - "takes-part"
#   standard: "membership.fairgarden.org/policies/good-standing"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# follows-rules: whether they keep to the by-laws; true or false
# takes-part: whether they keep up their membership responsibilities;
# true or false
told_fact("follows-rules") := input.facts["follows-rules"] if is_boolean(input.facts["follows-rules"])

told_fact("takes-part") := input.facts["takes-part"] if is_boolean(input.facts["takes-part"])

fact_pairs contains [id, value] if {
	some id in ["follows-rules", "takes-part"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["follows-rules", "takes-part"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they keep to the by-laws
met contains "by-laws" if facts["follows-rules"] == true

# (b) they keep up their membership responsibilities
met contains "responsibilities" if facts["takes-part"] == true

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
#     "by-laws": "They keep to the by-laws."
#     responsibilities: "They keep up their membership responsibilities."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
