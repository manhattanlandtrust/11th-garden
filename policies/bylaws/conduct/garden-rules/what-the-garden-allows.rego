# METADATA
# title: "What the garden allows"
# description: >-
#   The garden is clean, safe, quiet and kind, for its members
#   and for the neighbors.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-the-garden-allows"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-the-garden-allows"
#     title: "What the garden allows"
#     comments: "file://./comments.md#what-the-garden-allows"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Something done in the garden"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "litter"
#         type: "yes-no"
#         label: "it leaves refuse or litter"
#         negative: "it leaves no trash behind"
#       - id: "stealing"
#         type: "yes-no"
#         label: "it takes what is not theirs"
#         negative: "it takes nothing that is not theirs"
#       - id: "alcohol"
#         type: "yes-no"
#         label: "it involves alcohol or an illegal substance"
#         negative: "it involves no alcohol or illegal substance"
#       - id: "loud"
#         type: "yes-no"
#         label: "it is loud music or unnecessary noise"
#         negative: "it is quiet"
#       - id: "respectful"
#         type: "yes-no"
#         label: "it is cordial and respectful"
#         negative: "it is rude or harmful"
#     requirements:
#       - id: "no-litter"
#         condition: {match: "all", tests: [{fact: "litter", is: false}]}
#         reason: "No dumping of refuse or littering of any kind.
#           Leave no trash behind."
#       - id: "no-stealing"
#         condition: {match: "all", tests: [{fact: "stealing", is: false}]}
#         reason: "Stealing in the garden is prohibited,
#           and cause for expulsion."
#       - id: "no-alcohol"
#         condition: {match: "all", tests: [{fact: "alcohol", is: false}]}
#         reason: "No alcoholic beverages or illegal substances are allowed in
#           the garden."
#       - id: "no-noise"
#         condition: {match: "all", tests: [{fact: "loud", is: false}]}
#         reason: "No loud music or unnecessary noise."
#       - id: "respect"
#         condition: {match: "all", tests: [{fact: "respectful", is: true}]}
#         reason: "All ye who enter here: be cordial
#           and respectful to your fellow human beings
#           and all other life forms."
#     standard: "operations.fairgarden.org/policies/space-use"
package handbook["11th.garden"].policies["what-the-garden-allows"]

import rego.v1

# METADATA
# title: "What the garden allows"
# description: >-
#   Something done in the garden is allowed only if all of these are true:
#
#   (a) it leaves no trash behind;
#
#   (b) it takes nothing that is not theirs;
#
#   (c) it involves no alcohol or illegal substance;
#
#   (d) it is quiet;
#
#   (e) it is cordial and respectful.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "litter"
#     - "stealing"
#     - "alcohol"
#     - "loud"
#     - "respectful"
#   standard: "operations.fairgarden.org/policies/space-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# litter: whether it leaves refuse or litter; true or false
# stealing: whether it takes what is not theirs; true or false
# alcohol: whether it involves alcohol or an illegal substance; true or false
# loud: whether it is loud music or unnecessary noise; true or false
# respectful: whether it is cordial and respectful; true or false
told_fact("litter") := input.facts.litter if is_boolean(input.facts.litter)

told_fact("stealing") := input.facts.stealing if is_boolean(input.facts.stealing)

told_fact("alcohol") := input.facts.alcohol if is_boolean(input.facts.alcohol)

told_fact("loud") := input.facts.loud if is_boolean(input.facts.loud)

told_fact("respectful") := input.facts.respectful if is_boolean(input.facts.respectful)

fact_pairs contains [id, value] if {
	some id in ["litter", "stealing", "alcohol", "loud", "respectful"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["litter", "stealing", "alcohol", "loud", "respectful"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it leaves no trash behind
met contains "no-litter" if facts.litter == false

# (b) it takes nothing that is not theirs
met contains "no-stealing" if facts.stealing == false

# (c) it involves no alcohol or illegal substance
met contains "no-alcohol" if facts.alcohol == false

# (d) it is quiet
met contains "no-noise" if facts.loud == false

# (e) it is cordial and respectful
met contains "respect" if facts.respectful == true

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
#     "no-litter": "No dumping of refuse or littering of any kind.
#       Leave no trash behind."
#     "no-stealing": "Stealing in the garden is prohibited,
#       and cause for expulsion."
#     "no-alcohol": "No alcoholic beverages or illegal substances are allowed in
#       the garden."
#     "no-noise": "No loud music or unnecessary noise."
#     respect: "All ye who enter here: be cordial
#       and respectful to your fellow human beings and all other life forms."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
