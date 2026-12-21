# METADATA
# title: "Who decides what"
# description: >-
#   The members decide the garden’s policy; the Executive Body runs it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-decides-what"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-decides-what"
#     title: "Who decides what"
#     comments: "file://./comments.md#who-decides-what"
#     kind: "choice"
#     topic: "voting"
#     lead: "A decision is made by"
#     facts:
#       - id: "decision-kind"
#         type: "choice"
#         label: "what is being decided"
#         choices:
#           - id: "policy"
#             label: "a policy issue"
#           - id: "administration"
#             label: "the running of the garden, within its policies"
#     outcomes:
#       - id: "membership"
#         label: "the members, by vote at a meeting"
#         authority: "membership"
#       - id: "executive"
#         label: "the Executive Body"
#         authority: "executive"
#     cases:
#       - id: "policy"
#         condition:
#           match: "all"
#           tests: [{fact: "decision-kind", among: ["policy"]}]
#         outcome: "membership"
#     otherwise: "executive"
#     standard: "meetings.fairgarden.org/policies/decision-threshold"
package handbook["11th.garden"].policies["who-decides-what"]

import rego.v1

# METADATA
# title: "Who decides what"
# description: >-
#   A decision is made by the first of these that applies:
#
#   (a) the members, by vote at a meeting, if what is being decided is a
#   policy issue;
#
#   (b) the Executive Body, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "voting"
#   facts:
#     - "decision-kind"
#   standard: "meetings.fairgarden.org/policies/decision-threshold"
decision := {"outcome": outcome, "label": label, "missing": missing, "authority": authority}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# decision-kind: what is being decided; one of policy, administration
told_fact("decision-kind") := input.facts["decision-kind"] if {
	is_string(input.facts["decision-kind"])
	input.facts["decision-kind"] in {"policy", "administration"}
}

fact_pairs contains ["decision-kind", value] if value := told_fact("decision-kind")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["decision-kind"] if not "decision-kind" in told

# (a) the members, by vote at a meeting, if what is being decided is a
#     policy issue
fits contains "policy" if facts["decision-kind"] == "policy"

default first_fit := "executive"

# The first case that fits is the answer, and otherwise the last.
first_fit := "membership" if {
	"policy" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"membership": "the members, by vote at a meeting", "executive": "the Executive Body"}

default authority := null

authority := authorities[outcome]

# The role that has the authority, for each that is one:
# the name it is assigned by. Or the policy that says.
authorities := {"membership": "membership", "executive": "executive"}

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"who-decides-what": {
		"says": "Who decides what",
		"outcome": "who-decides-what",
		"label": "whoever “Who decides what” says",
		"authority": "policy:who-decides-what",
	},
}
