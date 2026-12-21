# METADATA
# title: "Taking on a project"
# description: "The garden changes only in ways a committee has thought about."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#taking-on-a-project"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "taking-on-a-project"
#     title: "Taking on a project"
#     comments: "file://./comments.md#taking-on-a-project"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A project"
#     action: "go ahead"
#     facts:
#       - id: "regular-upkeep"
#         type: "yes-no"
#         label: "it is part of the normal running of the garden"
#         negative: "it is outside the normal running of the garden"
#       - id: "project-approved"
#         type: "yes-no"
#         label: "Special Projects, or the committee it belongs to, approved it"
#         negative: "no committee has approved it"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests: [{fact: "project-approved", is: true}]
#         unless: {match: "all", tests: [{fact: "regular-upkeep", is: true}]}
#         reason: "A project outside the normal running of the garden is first
#           approved by Special Projects, or the committee it belongs to."
#     standard: "projects.fairgarden.org/policies/project-approval"
package handbook["11th.garden"].policies["taking-on-a-project"]

import rego.v1

# METADATA
# title: "Taking on a project"
# description: >-
#   A project may go ahead only if Special Projects,
#   or the committee it belongs to, approved it,
#   unless it is part of the normal running of the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "regular-upkeep"
#     - "project-approved"
#   standard: "projects.fairgarden.org/policies/project-approval"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# regular-upkeep: whether it is part of the normal running of the garden;
# true or false
# project-approved: whether Special Projects, or the committee it belongs to,
# approved it; true or false
told_fact("regular-upkeep") := input.facts["regular-upkeep"] if is_boolean(input.facts["regular-upkeep"])

told_fact("project-approved") := input.facts["project-approved"] if is_boolean(input.facts["project-approved"])

fact_pairs contains [id, value] if {
	some id in ["regular-upkeep", "project-approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["regular-upkeep", "project-approved"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) Special Projects, or the committee it belongs to, approved it,
#     unless it is part of the normal running of the garden
met contains "approved" if facts["project-approved"] == true

# When (a) is not asked.
waived contains "approved" if facts["regular-upkeep"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     approved: "A project outside the normal running of the garden is first
#       approved by Special Projects, or the committee it belongs to."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
