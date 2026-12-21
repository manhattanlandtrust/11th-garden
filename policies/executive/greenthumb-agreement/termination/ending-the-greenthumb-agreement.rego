# METADATA
# title: "Ending the GreenThumb agreement"
# description: "Either side can walk away, with a month’s warning."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#ending-the-greenthumb-agreement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "ending-the-greenthumb-agreement"
#     title: "Ending the GreenThumb agreement"
#     comments: "file://./comments.md#ending-the-greenthumb-agreement"
#     kind: "permission"
#     topic: "other"
#     subject: "Either party"
#     action: "end the GreenThumb agreement"
#     facts:
#       - id: "in-writing"
#         type: "yes-no"
#         label: "the notice is in writing"
#         negative: "the notice is not in writing"
#       - id: "notice-days"
#         type: "number"
#         label: "the time between the notice and the end"
#         unit: "days"
#     requirements:
#       - id: "notice"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "in-writing", is: true}
#             - {fact: "notice-days", compare: "at-least", to: {number: 30}}
#         reason: "On thirty days’ written notice to the other."
package handbook["11th.garden"].policies["ending-the-greenthumb-agreement"]

import rego.v1

# METADATA
# title: "Ending the GreenThumb agreement"
# description: >-
#   Either party may end the GreenThumb agreement only if all of these are true:
#     (i) the notice is in writing;
#     (ii) the time between the notice and the end is at least 30 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "in-writing"
#     - "notice-days"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "ending-the-greenthumb-agreement"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-writing: whether the notice is in writing; true or false
# notice-days: the time between the notice and the end; a number of days
told_fact("in-writing") := input.facts["in-writing"] if is_boolean(input.facts["in-writing"])

told_fact("notice-days") := input.facts["notice-days"] if is_number(input.facts["notice-days"])

fact_pairs contains [id, value] if {
	some id in ["in-writing", "notice-days"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-writing", "notice-days"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) the notice is in writing;
#       (ii) the time between the notice and the end is at least 30 days
met contains "notice" if {
	facts["in-writing"] == true
	facts["notice-days"] >= 30
}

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
#   reason_words: {notice: "On thirty days’ written notice to the other."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
