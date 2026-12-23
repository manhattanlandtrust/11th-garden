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
#       - id: "clean"
#         type: "yes-no"
#         label: "it leaves no trash behind"
#         negative: "it leaves refuse or litter"
#         policy: "no-litter"
#       - id: "honest"
#         type: "yes-no"
#         label: "it takes nothing that is not theirs"
#         negative: "it takes what is not theirs"
#         policy: "no-stealing"
#       - id: "sober"
#         type: "yes-no"
#         label: "it involves no alcohol or illegal substance"
#         negative: "it involves alcohol or an illegal substance"
#         policy: "no-alcohol-or-illegal-substances"
#       - id: "quiet"
#         type: "yes-no"
#         label: "it is quiet"
#         negative: "it is loud music or unnecessary noise"
#         policy: "no-noise"
#       - id: "kind"
#         type: "yes-no"
#         label: "it is cordial and respectful"
#         negative: "it is rude or harmful"
#         policy: "being-respectful"
#     requirements:
#       - id: "clean"
#         condition: {match: "all", tests: [{fact: "clean", is: true}]}
#         reason: "No dumping of refuse, or littering of any kind."
#       - id: "honest"
#         condition: {match: "all", tests: [{fact: "honest", is: true}]}
#         reason: "No stealing."
#       - id: "sober"
#         condition: {match: "all", tests: [{fact: "sober", is: true}]}
#         reason: "No alcoholic beverages or illegal substances."
#       - id: "quiet"
#         condition: {match: "all", tests: [{fact: "quiet", is: true}]}
#         reason: "No loud music or unnecessary noise."
#       - id: "kind"
#         condition: {match: "all", tests: [{fact: "kind", is: true}]}
#         reason: "Be cordial and respectful."
#     standard: "operations.fairgarden.org/policies/space-use"
package handbook["11th.garden"].policies["what-the-garden-allows"]

import data.handbook["11th.garden"].policies["being-respectful"] as being_respectful
import data.handbook["11th.garden"].policies["no-alcohol-or-illegal-substances"] as no_alcohol_or_illegal_substances
import data.handbook["11th.garden"].policies["no-litter"] as no_litter
import data.handbook["11th.garden"].policies["no-noise"] as no_noise
import data.handbook["11th.garden"].policies["no-stealing"] as no_stealing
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
#     - "clean"
#     - "honest"
#     - "sober"
#     - "quiet"
#     - "kind"
#   answered_by:
#     clean: "no-litter"
#     honest: "no-stealing"
#     sober: "no-alcohol-or-illegal-substances"
#     quiet: "no-noise"
#     kind: "being-respectful"
#   standard: "operations.fairgarden.org/policies/space-use"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# clean: whether it leaves no trash behind; true or false
# honest: whether it takes nothing that is not theirs; true or false
# sober: whether it involves no alcohol or illegal substance; true or false
# quiet: whether it is quiet; true or false
# kind: whether it is cordial and respectful; true or false
told_fact("clean") := input.facts.clean if is_boolean(input.facts.clean)

told_fact("honest") := input.facts.honest if is_boolean(input.facts.honest)

told_fact("sober") := input.facts.sober if is_boolean(input.facts.sober)

told_fact("quiet") := input.facts.quiet if is_boolean(input.facts.quiet)

told_fact("kind") := input.facts.kind if is_boolean(input.facts.kind)

fact_pairs contains [id, value] if {
	some id in ["clean", "honest", "sober", "quiet", "kind"]
	value := told_fact(id)
}

# Not told: what no-litter answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["clean", no_litter.decision.allow] if {
	not told_yes_no("clean")
	count(no_litter.decision.missing) == 0
}

# Not told: what no-stealing answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["honest", no_stealing.decision.allow] if {
	not told_yes_no("honest")
	count(no_stealing.decision.missing) == 0
}

# Not told: what no-alcohol-or-illegal-substances answers,
# asked with the same facts, when it has every one it needs.
fact_pairs contains ["sober", no_alcohol_or_illegal_substances.decision.allow] if {
	not told_yes_no("sober")
	count(no_alcohol_or_illegal_substances.decision.missing) == 0
}

# Not told: what no-noise answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["quiet", no_noise.decision.allow] if {
	not told_yes_no("quiet")
	count(no_noise.decision.missing) == 0
}

# Not told: what being-respectful answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["kind", being_respectful.decision.allow] if {
	not told_yes_no("kind")
	count(being_respectful.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["clean", "honest", "sober", "quiet", "kind"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it leaves no trash behind
met contains "clean" if facts.clean == true

# (b) it takes nothing that is not theirs
met contains "honest" if facts.honest == true

# (c) it involves no alcohol or illegal substance
met contains "sober" if facts.sober == true

# (d) it is quiet
met contains "quiet" if facts.quiet == true

# (e) it is cordial and respectful
met contains "kind" if facts.kind == true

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
#     clean: "No dumping of refuse, or littering of any kind."
#     honest: "No stealing."
#     sober: "No alcoholic beverages or illegal substances."
#     quiet: "No loud music or unnecessary noise."
#     kind: "Be cordial and respectful."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
