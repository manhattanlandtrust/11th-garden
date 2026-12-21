# METADATA
# title: "A complete incident report"
# description: >-
#   Whoever decides what to do knows what happened, who saw it,
#   and what the reporter thinks would resolve it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-complete-incident-report"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-complete-incident-report"
#     title: "A complete incident report"
#     comments: "file://./comments.md#a-complete-incident-report"
#     kind: "permission"
#     topic: "grievances"
#     subject: "An incident report"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "says-who-when-where"
#         type: "yes-no"
#         label: "it gives the reporter, the date, time and place,
#           and who was involved"
#         negative: "it leaves out who, when or where"
#       - id: "says-what-happened"
#         type: "yes-no"
#         label: "it says what happened, and who else saw it"
#         negative: "it does not say what happened"
#       - id: "says-resolution"
#         type: "yes-no"
#         label: "it says how it should be resolved"
#         negative: "it does not say how it should be resolved"
#     requirements:
#       - id: "everything"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "says-who-when-where", is: true}
#             - {fact: "says-what-happened", is: true}
#             - {fact: "says-resolution", is: true}
#         reason: "It gives the reporter’s name, the date and time, the place,
#           the people involved, what happened, whether there were any
#           uninvolved witnesses, whether there is a recording,
#           photo or other proof, and how the reporter thinks it should
#           be resolved."
#     standard: "operations.fairgarden.org/policies/incident-reports"
package handbook["11th.garden"].policies["a-complete-incident-report"]

import rego.v1

# METADATA
# title: "A complete incident report"
# description: >-
#   An incident report is complete only if all of these are true:
#     (i) it gives the reporter, the date, time and place, and who was involved;
#     (ii) it says what happened, and who else saw it;
#     (iii) it says how it should be resolved.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "says-who-when-where"
#     - "says-what-happened"
#     - "says-resolution"
#   standard: "operations.fairgarden.org/policies/incident-reports"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# says-who-when-where: whether it gives the reporter, the date, time and place,
# and who was involved; true or false
# says-what-happened: whether it says what happened, and who else saw it;
# true or false
# says-resolution: whether it says how it should be resolved; true or false
told_fact("says-who-when-where") := input.facts["says-who-when-where"] if is_boolean(input.facts["says-who-when-where"])

told_fact("says-what-happened") := input.facts["says-what-happened"] if is_boolean(input.facts["says-what-happened"])

told_fact("says-resolution") := input.facts["says-resolution"] if is_boolean(input.facts["says-resolution"])

fact_pairs contains [id, value] if {
	some id in ["says-who-when-where", "says-what-happened", "says-resolution"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["says-who-when-where", "says-what-happened", "says-resolution"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all of these are true:
#       (i) it gives the reporter, the date, time and place,
#           and who was involved;
#       (ii) it says what happened, and who else saw it;
#       (iii) it says how it should be resolved
met contains "everything" if {
	facts["says-who-when-where"] == true
	facts["says-what-happened"] == true
	facts["says-resolution"] == true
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
#     everything: "It gives the reporter’s name, the date and time, the place,
#       the people involved, what happened, whether there were any uninvolved
#       witnesses, whether there is a recording, photo or other proof,
#       and how the reporter thinks it should be resolved."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
