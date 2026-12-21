# METADATA
# title: "No claims against the City’s people"
# description: >-
#   The City’s staff and volunteers are not personally answerable to the garden.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-claims-against-the-citys-people"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-claims-against-the-citys-people"
#     title: "No claims against the City’s people"
#     comments: "file://./comments.md#no-claims-against-the-citys-people"
#     kind: "permission"
#     topic: "other"
#     subject: "The garden"
#     action: "make a claim against one of the City’s people"
#     facts:
#       - id: "about-this-agreement"
#         type: "yes-no"
#         label: "it is about something done or not done under the agreement"
#         negative: "it has nothing to do with the agreement"
#     requirements:
#       - id: "never"
#         condition:
#           match: "all"
#           tests: [{fact: "about-this-agreement", is: false}]
#         reason: "No claim is made against any of the City’s officers, members,
#           agents, employees or volunteers for anything under this agreement."
package handbook["11th.garden"].policies["no-claims-against-the-citys-people"]

import rego.v1

# METADATA
# title: "No claims against the City’s people"
# description: >-
#   The garden may make a claim against one of the City’s people only
#   if it has nothing to do with the agreement.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "about-this-agreement"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "no-claims-against-the-citys-people"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# about-this-agreement: whether it is about something done
# or not done under the agreement; true or false
told_fact("about-this-agreement") := input.facts["about-this-agreement"] if {
	is_boolean(input.facts["about-this-agreement"])
}

fact_pairs contains ["about-this-agreement", value] if value := told_fact("about-this-agreement")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["about-this-agreement"] if not "about-this-agreement" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it has nothing to do with the agreement
met contains "never" if facts["about-this-agreement"] == false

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
#     never: "No claim is made against any of the City’s officers, members,
#       agents, employees or volunteers for anything under this agreement."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
