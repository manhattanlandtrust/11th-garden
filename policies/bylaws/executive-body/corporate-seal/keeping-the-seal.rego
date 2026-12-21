# METADATA
# title: "Keeping the seal"
# description: >-
#   The garden’s seal is in the hands of an officer the members elected.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-the-seal"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-the-seal"
#     title: "Keeping the seal"
#     comments: "file://./comments.md#keeping-the-seal"
#     kind: "choice"
#     topic: "records"
#     lead: "The corporate seal is kept by"
#     facts:
#       - id: "secretary-holds-it"
#         type: "yes-no"
#         label: "the Secretary holds it"
#         negative: "the Secretary does not hold it"
#     outcomes:
#       - id: "secretary"
#         label: "the Secretary"
#         authority: "position:secretary"
#       - id: "chair"
#         label: "the Chair, or the Vice-Chair"
#     cases:
#       - id: "secretary"
#         condition:
#           match: "all"
#           tests: [{fact: "secretary-holds-it", is: true}]
#         outcome: "secretary"
#     otherwise: "chair"
#     standard: "documents.fairgarden.org/policies/seal"
package handbook["11th.garden"].policies["keeping-the-seal"]

import rego.v1

# METADATA
# title: "Keeping the seal"
# description: >-
#   The corporate seal is kept by the first of these that applies:
#
#   (a) the Secretary, if the Secretary holds it;
#
#   (b) the Chair, or the Vice-Chair, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "records"
#   facts:
#     - "secretary-holds-it"
#   standard: "documents.fairgarden.org/policies/seal"
decision := {"outcome": outcome, "label": label, "missing": missing, "authority": authority}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# secretary-holds-it: whether the Secretary holds it; true or false
told_fact("secretary-holds-it") := input.facts["secretary-holds-it"] if is_boolean(input.facts["secretary-holds-it"])

fact_pairs contains ["secretary-holds-it", value] if value := told_fact("secretary-holds-it")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["secretary-holds-it"] if not "secretary-holds-it" in told

# (a) the Secretary, if the Secretary holds it
fits contains "secretary" if facts["secretary-holds-it"] == true

default first_fit := "chair"

# The first case that fits is the answer, and otherwise the last.
first_fit := "secretary" if {
	"secretary" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"secretary": "the Secretary", "chair": "the Chair, or the Vice-Chair"}

default authority := null

authority := authorities[outcome]

# The role that has the authority, for each that is one:
# the name it is assigned by. Or the policy that says.
authorities := {"secretary": "position:secretary"}

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"keeping-the-seal": {
		"says": "Keeping the seal",
		"outcome": "keeping-the-seal",
		"label": "whoever “Keeping the seal” says",
		"authority": "policy:keeping-the-seal",
	},
}
