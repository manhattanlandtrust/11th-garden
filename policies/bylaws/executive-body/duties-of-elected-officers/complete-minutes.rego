# METADATA
# title: "Complete minutes"
# description: "Anyone can see who was there and what was decided."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#complete-minutes"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "complete-minutes"
#     title: "Complete minutes"
#     comments: "file://./comments.md#complete-minutes"
#     kind: "permission"
#     topic: "records"
#     subject: "The minutes of a meeting"
#     verb: "are"
#     action: "complete"
#     facts:
#       - id: "lists-who-came"
#         type: "yes-no"
#         label: "they list the members present"
#         negative: "they do not list who came"
#       - id: "lists-motions"
#         type: "yes-no"
#         label: "they list every motion and what became of it"
#         negative: "they leave out a motion"
#       - id: "minutes-posted"
#         type: "yes-no"
#         label: "they are posted in the garden and online"
#         negative: "they are not posted"
#     requirements:
#       - id: "present"
#         condition: {match: "all", tests: [{fact: "lists-who-came", is: true}]}
#         reason: "Minutes list the members present."
#       - id: "motions"
#         condition: {match: "all", tests: [{fact: "lists-motions", is: true}]}
#         reason: "Minutes list every motion, carried, not carried, or tabled."
#       - id: "posted"
#         condition: {match: "all", tests: [{fact: "minutes-posted", is: true}]}
#         reason: "Minutes are posted in the garden and electronically."
#     standard: "documents.fairgarden.org/policies/minutes"
package handbook["11th.garden"].policies["complete-minutes"]

import rego.v1

# METADATA
# title: "Complete minutes"
# description: >-
#   The minutes of a meeting are complete only if all of these are true:
#
#   (a) they list the members present;
#
#   (b) they list every motion and what became of it;
#
#   (c) they are posted in the garden and online.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "records"
#   facts:
#     - "lists-who-came"
#     - "lists-motions"
#     - "minutes-posted"
#   standard: "documents.fairgarden.org/policies/minutes"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# lists-who-came: whether they list the members present; true or false
# lists-motions: whether they list every motion and what became of it;
# true or false
# minutes-posted: whether they are posted in the garden and online;
# true or false
told_fact("lists-who-came") := input.facts["lists-who-came"] if is_boolean(input.facts["lists-who-came"])

told_fact("lists-motions") := input.facts["lists-motions"] if is_boolean(input.facts["lists-motions"])

told_fact("minutes-posted") := input.facts["minutes-posted"] if is_boolean(input.facts["minutes-posted"])

fact_pairs contains [id, value] if {
	some id in ["lists-who-came", "lists-motions", "minutes-posted"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["lists-who-came", "lists-motions", "minutes-posted"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they list the members present
met contains "present" if facts["lists-who-came"] == true

# (b) they list every motion and what became of it
met contains "motions" if facts["lists-motions"] == true

# (c) they are posted in the garden and online
met contains "posted" if facts["minutes-posted"] == true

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
#     present: "Minutes list the members present."
#     motions: "Minutes list every motion, carried, not carried, or tabled."
#     posted: "Minutes are posted in the garden and electronically."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
