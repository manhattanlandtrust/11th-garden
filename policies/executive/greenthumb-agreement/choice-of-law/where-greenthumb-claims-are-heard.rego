# METADATA
# title: "Where claims under the GreenThumb agreement are heard"
# description: "Both sides know which law and which courts a claim comes to."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#where-claims-under-the-greenthumb-agreement-are-heard"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "where-greenthumb-claims-are-heard"
#     title: "Where claims under the GreenThumb agreement are heard"
#     comments: "file://./comments.md#where-claims-under-the-greenthumb-agreement-are-heard"
#     kind: "permission"
#     topic: "other"
#     subject: "A claim by or against the City under the agreement"
#     action: "be heard in a court"
#     facts:
#       - id: "court"
#         type: "choice"
#         label: "the court"
#         choices:
#           - id: "federal-new-york-city"
#             label: "a court of the United States in New York City"
#           - id: "state-new-york-county"
#             label: "a court of the State of New York in the City
#               and County of New York"
#           - id: "elsewhere"
#             label: "a court anywhere else"
#     requirements:
#       - id: "in-new-york"
#         condition:
#           match: "all"
#           tests:
#             - fact: "court"
#               among: ["federal-new-york-city", "state-new-york-county"]
#         reason: "The laws of the State of New York govern the agreement,
#           and claims are heard in the federal courts in New York City,
#           or the State’s courts in the City and County of New York."
package handbook["11th.garden"].policies["where-greenthumb-claims-are-heard"]

import rego.v1

# METADATA
# title: "Where claims under the GreenThumb agreement are heard"
# description: >-
#   A claim by or against the City under the agreement may be heard in a court
#   only if the court is a court of the United States in New York City
#   or a court of the State of New York in the City and County of New York.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "court"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "where-greenthumb-claims-are-heard"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# court: the court; one of federal-new-york-city,
# state-new-york-county, elsewhere
told_fact("court") := input.facts.court if {
	is_string(input.facts.court)
	input.facts.court in {"federal-new-york-city", "state-new-york-county", "elsewhere"}
}

fact_pairs contains ["court", value] if value := told_fact("court")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["court"] if not "court" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the court is a court of the United States in New York City
#     or a court of the State of New York in the City and County of New York
met contains "in-new-york" if facts.court in {"federal-new-york-city", "state-new-york-county"}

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
#     "in-new-york": "The laws of the State of New York govern the agreement,
#       and claims are heard in the federal courts in New York City,
#       or the State’s courts in the City and County of New York."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
