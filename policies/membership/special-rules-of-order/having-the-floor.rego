# METADATA
# title: "Having the floor"
# description: >-
#   Anyone can ask to speak without ceremony, and one person speaks at a time.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#having-the-floor"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "having-the-floor"
#     title: "Having the floor"
#     comments: "file://./comments.md#having-the-floor"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A member"
#     action: "speak"
#     facts:
#       - id: "given-the-floor"
#         type: "yes-no"
#         label: "the Chair gave them the floor"
#         negative: "the Chair has not given them the floor"
#     requirements:
#       - id: "given"
#         condition:
#           match: "all"
#           tests: [{fact: "given-the-floor", is: true}]
#         reason: "A member seeks the floor by raising their hand
#           or making eye contact with the Chair;
#           the Chair gives the floor by saying the member’s name, nodding at,
#           or gesturing towards them. Nobody has to stand."
#     standard: "meetings.fairgarden.org/policies/floor"
package handbook["11th.garden"].policies["having-the-floor"]

import rego.v1

# METADATA
# title: "Having the floor"
# description: "A member may speak only if the Chair gave them the floor."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "given-the-floor"
#   standard: "meetings.fairgarden.org/policies/floor"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# given-the-floor: whether the Chair gave them the floor; true or false
told_fact("given-the-floor") := input.facts["given-the-floor"] if is_boolean(input.facts["given-the-floor"])

fact_pairs contains ["given-the-floor", value] if value := told_fact("given-the-floor")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["given-the-floor"] if not "given-the-floor" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Chair gave them the floor
met contains "given" if facts["given-the-floor"] == true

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
#     given: "A member seeks the floor by raising their hand
#       or making eye contact with the Chair; the Chair gives the floor by
#       saying the member’s name, nodding at, or gesturing towards them.
#       Nobody has to stand."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
