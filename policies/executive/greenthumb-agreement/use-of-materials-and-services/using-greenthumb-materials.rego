# METADATA
# title: "Using GreenThumb’s materials"
# description: "What GreenThumb gives is for the community garden, as it is."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-greenthumbs-materials"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-greenthumb-materials"
#     title: "Using GreenThumb’s materials"
#     comments: "file://./comments.md#using-greenthumbs-materials"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Materials or services from Parks"
#     action: "be used"
#     facts:
#       - id: "for-agreement-purposes"
#         type: "yes-no"
#         label: "they are used for the garden, as the agreement describes"
#         negative: "they are used for something else"
#       - id: "agreement-in-effect"
#         type: "yes-no"
#         label: "the GreenThumb agreement is in effect"
#         negative: "the GreenThumb agreement is not in effect"
#         policy: "the-greenthumb-agreement-in-effect"
#     requirements:
#       - id: "for-the-garden"
#         condition:
#           match: "all"
#           tests: [{fact: "for-agreement-purposes", is: true}]
#         unless:
#           match: "any"
#           tests: [{fact: "agreement-in-effect", is: false}]
#         reason: "Only for what the agreement describes, accepted as they are."
package handbook["11th.garden"].policies["using-greenthumb-materials"]

import data.handbook["11th.garden"].policies["the-greenthumb-agreement-in-effect"] as the_greenthumb_agreement_in_effect
import rego.v1

# METADATA
# title: "Using GreenThumb’s materials"
# description: >-
#   Materials or services from Parks may be used only
#   if they are used for the garden, as the agreement describes,
#   unless the GreenThumb agreement is not in effect.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "for-agreement-purposes"
#     - "agreement-in-effect"
#   answered_by:
#     agreement-in-effect: "the-greenthumb-agreement-in-effect"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "using-greenthumb-materials"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# for-agreement-purposes: whether they are used for the garden,
# as the agreement describes; true or false
# agreement-in-effect: whether the GreenThumb agreement is in effect;
# true or false
told_fact("for-agreement-purposes") := input.facts["for-agreement-purposes"] if {
	is_boolean(input.facts["for-agreement-purposes"])
}

told_fact("agreement-in-effect") := input.facts["agreement-in-effect"] if is_boolean(input.facts["agreement-in-effect"])

fact_pairs contains [id, value] if {
	some id in ["for-agreement-purposes", "agreement-in-effect"]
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
missing := [id | some id in ["for-agreement-purposes", "agreement-in-effect"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are used for the garden, as the agreement describes,
#     unless the GreenThumb agreement is not in effect
met contains "for-the-garden" if facts["for-agreement-purposes"] == true

# When (a) is not asked.
waived contains "for-the-garden" if facts["agreement-in-effect"] == false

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
#     "for-the-garden": "Only for what the agreement describes,
#       accepted as they are."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
