# METADATA
# title: "Notices under the GreenThumb agreement"
# description: "Each side hears of anything formal in writing, twice."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#notices-under-the-greenthumb-agreement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "greenthumb-notices"
#     title: "Notices under the GreenThumb agreement"
#     comments: "file://./comments.md#notices-under-the-greenthumb-agreement"
#     kind: "permission"
#     topic: "communications"
#     subject: "A notice under the agreement"
#     action: "count as given"
#     facts:
#       - id: "by-mail"
#         type: "yes-no"
#         label: "it was sent by first class mail"
#         negative: "it was not sent by mail"
#       - id: "by-email"
#         type: "yes-no"
#         label: "it was sent by email"
#         negative: "it was not sent by email"
#     requirements:
#       - id: "both-ways"
#         condition:
#           match: "all"
#           tests: [{fact: "by-mail", is: true}, {fact: "by-email", is: true}]
#         reason: "Notices are in writing, by first class mail and by email,
#           to the contact persons."
package handbook["11th.garden"].policies["greenthumb-notices"]

import rego.v1

# METADATA
# title: "Notices under the GreenThumb agreement"
# description: >-
#   A notice under the agreement may count as given only
#   if all of these are true:
#     (i) it was sent by first class mail;
#     (ii) it was sent by email.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "communications"
#   facts:
#     - "by-mail"
#     - "by-email"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "greenthumb-notices"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# by-mail: whether it was sent by first class mail; true or false
# by-email: whether it was sent by email; true or false
told_fact("by-mail") := input.facts["by-mail"] if is_boolean(input.facts["by-mail"])

told_fact("by-email") := input.facts["by-email"] if is_boolean(input.facts["by-email"])

fact_pairs contains [id, value] if {
	some id in ["by-mail", "by-email"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["by-mail", "by-email"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) it was sent by first class mail;
#       (ii) it was sent by email
met contains "both-ways" if {
	facts["by-mail"] == true
	facts["by-email"] == true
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
#   reason_words:
#     "both-ways": "Notices are in writing, by first class mail and by email,
#       to the contact persons."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
