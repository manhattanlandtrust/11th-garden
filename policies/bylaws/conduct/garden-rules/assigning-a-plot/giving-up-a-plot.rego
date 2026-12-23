# METADATA
# title: "Giving up a plot"
# description: >-
#   A plot is only reassigned once it is clear its gardener has let it go.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#giving-up-a-plot"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "giving-up-a-plot"
#     title: "Giving up a plot"
#     comments: "file://./comments.md#giving-up-a-plot"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A plot that a member gives up"
#     action: "be reassigned"
#     facts:
#       - id: "signed-a-letter"
#         type: "yes-no"
#         label: "they signed a letter giving it up"
#         negative: "they have not signed a letter"
#     requirements:
#       - id: "letter"
#         condition:
#           match: "all"
#           tests: [{fact: "signed-a-letter", is: true}]
#         reason: "Whoever gives up a plot signs a letter before it can
#           be reassigned."
#     standard: "operations.fairgarden.org/policies/resource-return"
package handbook["11th.garden"].policies["giving-up-a-plot"]

import rego.v1

# METADATA
# title: "Giving up a plot"
# description: >-
#   A plot that a member gives up may be reassigned only
#   if they signed a letter giving it up.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "signed-a-letter"
#   standard: "operations.fairgarden.org/policies/resource-return"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# signed-a-letter: whether they signed a letter giving it up; true or false
told_fact("signed-a-letter") := input.facts["signed-a-letter"] if is_boolean(input.facts["signed-a-letter"])

fact_pairs contains ["signed-a-letter", value] if value := told_fact("signed-a-letter")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["signed-a-letter"] if not "signed-a-letter" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they signed a letter giving it up
met contains "letter" if facts["signed-a-letter"] == true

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
#     letter: "Whoever gives up a plot signs a letter before it can
#       be reassigned."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
