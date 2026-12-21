# METADATA
# title: "GreenThumb workshops"
# description: "GreenThumb can teach at the garden, when the garden agrees."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#greenthumb-workshops"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "greenthumb-workshops"
#     title: "GreenThumb workshops"
#     comments: "file://./comments.md#greenthumb-workshops"
#     kind: "permission"
#     topic: "events"
#     subject: "Parks"
#     action: "host a GreenThumb workshop at the garden"
#     facts:
#       - id: "garden-agreed"
#         type: "yes-no"
#         label: "the garden agreed in advance"
#         negative: "the garden has not agreed"
#       - id: "agreement-in-effect"
#         type: "yes-no"
#         label: "the GreenThumb agreement is in effect"
#         negative: "the GreenThumb agreement is not in effect"
#         policy: "the-greenthumb-agreement-in-effect"
#     requirements:
#       - id: "agreed"
#         condition: {match: "all", tests: [{fact: "garden-agreed", is: true}]}
#         reason: "With the garden’s agreement in advance."
#       - id: "in-effect"
#         condition:
#           match: "all"
#           tests: [{fact: "agreement-in-effect", is: true}]
#         reason: "While the agreement is in effect."
package handbook["11th.garden"].policies["greenthumb-workshops"]

import data.handbook["11th.garden"].policies["the-greenthumb-agreement-in-effect"] as the_greenthumb_agreement_in_effect
import rego.v1

# METADATA
# title: "GreenThumb workshops"
# description: >-
#   Parks may host a GreenThumb workshop at the garden only
#   if all of these are true:
#
#   (a) the garden agreed in advance;
#
#   (b) the GreenThumb agreement is in effect.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "events"
#   facts:
#     - "garden-agreed"
#     - "agreement-in-effect"
#   answered_by:
#     agreement-in-effect: "the-greenthumb-agreement-in-effect"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "greenthumb-workshops"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# garden-agreed: whether the garden agreed in advance; true or false
# agreement-in-effect: whether the GreenThumb agreement is in effect;
# true or false
told_fact("garden-agreed") := input.facts["garden-agreed"] if is_boolean(input.facts["garden-agreed"])

told_fact("agreement-in-effect") := input.facts["agreement-in-effect"] if is_boolean(input.facts["agreement-in-effect"])

fact_pairs contains [id, value] if {
	some id in ["garden-agreed", "agreement-in-effect"]
	value := told_fact(id)
}

# Not told: what the-greenthumb-agreement-in-effect answers,
# asked with the same facts, when it has every one it needs.
fact_pairs contains ["agreement-in-effect", the_greenthumb_agreement_in_effect.decision.allow] if {
	not told_yes_no("agreement-in-effect")
	count(the_greenthumb_agreement_in_effect.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["garden-agreed", "agreement-in-effect"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the garden agreed in advance
met contains "agreed" if facts["garden-agreed"] == true

# (b) the GreenThumb agreement is in effect
met contains "in-effect" if facts["agreement-in-effect"] == true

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
#     agreed: "With the garden’s agreement in advance."
#     "in-effect": "While the agreement is in effect."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
