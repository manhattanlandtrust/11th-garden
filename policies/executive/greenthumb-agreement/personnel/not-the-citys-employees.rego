# METADATA
# title: "Not the City’s employees"
# description: >-
#   The garden’s members volunteer for the garden, and are not the City’s staff.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#not-the-citys-employees"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "not-the-citys-employees"
#     title: "Not the City’s employees"
#     comments: "file://./comments.md#not-the-citys-employees"
#     kind: "permission"
#     topic: "volunteers"
#     subject: "A member of the garden"
#     action: "speak or act for the City"
#     facts:
#       - id: "city-officer"
#         type: "yes-no"
#         label: "they are a City officer or employee in their own right"
#         negative: "they are a volunteer of the garden"
#     requirements:
#       - id: "never"
#         condition: {match: "all", tests: [{fact: "city-officer", is: true}]}
#         reason: "Members are not employees of Parks or the City,
#           and never claim to be, or to have their rights."
package handbook["11th.garden"].policies["not-the-citys-employees"]

import rego.v1

# METADATA
# title: "Not the City’s employees"
# description: >-
#   A member of the garden may speak or act for the City only
#   if they are a City officer or employee in their own right.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "volunteers"
#   facts:
#     - "city-officer"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "not-the-citys-employees"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# city-officer: whether they are a City officer or employee in their own right;
# true or false
told_fact("city-officer") := input.facts["city-officer"] if is_boolean(input.facts["city-officer"])

fact_pairs contains ["city-officer", value] if value := told_fact("city-officer")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["city-officer"] if not "city-officer" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are a City officer or employee in their own right
met contains "never" if facts["city-officer"] == true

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
#     never: "Members are not employees of Parks or the City,
#       and never claim to be, or to have their rights."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
