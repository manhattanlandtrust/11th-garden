# METADATA
# title: "What every member does"
# description: >-
#   The garden can count on each of its members,
#   whatever kind of member they are.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-every-member-does"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-every-member-does"
#     title: "What every member does"
#     comments: "file://./comments.md#what-every-member-does"
#     kind: "permission"
#     topic: "membership"
#     subject: "A member"
#     verb: "is"
#     action: "doing their part"
#     facts:
#       - id: "keeps-the-license"
#         type: "yes-no"
#         label: "they abide by the MLT license agreement"
#         negative: "they break the MLT license agreement"
#       - id: "fulfills-the-mission"
#         type: "yes-no"
#         label: "they fulfill the mission statement"
#         negative: "they act against the mission statement"
#       - id: "keeps-the-bylaws"
#         type: "yes-no"
#         label: "they comply with the garden by-laws"
#         negative: "they break the garden by-laws"
#       - id: "courteous"
#         type: "yes-no"
#         label: "they act in a courteous manner"
#         negative: "they are discourteous"
#       - id: "contact-current"
#         type: "yes-no"
#         label: "their contact information is current"
#         negative: "their contact information is out of date"
#       - id: "garden-kept-safe"
#         type: "yes-no"
#         label: "they maintain the security and safety of the garden"
#         negative: "they leave the garden unsafe, or open"
#     requirements:
#       - id: "keeps-the-license"
#         condition:
#           match: "all"
#           tests: [{fact: "keeps-the-license", is: true}]
#         reason: "They abide by the MLT license agreement."
#       - id: "fulfills-the-mission"
#         condition:
#           match: "all"
#           tests: [{fact: "fulfills-the-mission", is: true}]
#         reason: "They fulfill the mission statement."
#       - id: "keeps-the-bylaws"
#         condition:
#           match: "all"
#           tests: [{fact: "keeps-the-bylaws", is: true}]
#         reason: "They comply with the garden by-laws."
#       - id: "courteous"
#         condition: {match: "all", tests: [{fact: "courteous", is: true}]}
#         reason: "They act in a courteous manner."
#       - id: "contact-current"
#         condition:
#           match: "all"
#           tests: [{fact: "contact-current", is: true}]
#         reason: "They keep their contact information current."
#       - id: "garden-kept-safe"
#         condition:
#           match: "all"
#           tests: [{fact: "garden-kept-safe", is: true}]
#         reason: "They maintain the security and safety of the garden."
package handbook["11th.garden"].policies["what-every-member-does"]

import rego.v1

# METADATA
# title: "What every member does"
# description: >-
#   A member is doing their part only if all of these are true:
#
#   (a) they abide by the MLT license agreement;
#
#   (b) they fulfill the mission statement;
#
#   (c) they comply with the garden by-laws;
#
#   (d) they act in a courteous manner;
#
#   (e) their contact information is current;
#
#   (f) they maintain the security and safety of the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "keeps-the-license"
#     - "fulfills-the-mission"
#     - "keeps-the-bylaws"
#     - "courteous"
#     - "contact-current"
#     - "garden-kept-safe"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# keeps-the-license: whether they abide by the MLT license agreement;
# true or false
# fulfills-the-mission: whether they fulfill the mission statement;
# true or false
# keeps-the-bylaws: whether they comply with the garden by-laws; true or false
# courteous: whether they act in a courteous manner; true or false
# contact-current: whether their contact information is current; true or false
# garden-kept-safe: whether they maintain the security and safety of the garden;
# true or false
told_fact("keeps-the-license") := input.facts["keeps-the-license"] if is_boolean(input.facts["keeps-the-license"])

told_fact("fulfills-the-mission") := input.facts["fulfills-the-mission"] if {
	is_boolean(input.facts["fulfills-the-mission"])
}

told_fact("keeps-the-bylaws") := input.facts["keeps-the-bylaws"] if is_boolean(input.facts["keeps-the-bylaws"])

told_fact("courteous") := input.facts.courteous if is_boolean(input.facts.courteous)

told_fact("contact-current") := input.facts["contact-current"] if is_boolean(input.facts["contact-current"])

told_fact("garden-kept-safe") := input.facts["garden-kept-safe"] if is_boolean(input.facts["garden-kept-safe"])

fact_pairs contains [id, value] if {
	some id in [
		"keeps-the-license",
		"fulfills-the-mission",
		"keeps-the-bylaws",
		"courteous",
		"contact-current",
		"garden-kept-safe",
	]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"keeps-the-license",
		"fulfills-the-mission",
		"keeps-the-bylaws",
		"courteous",
		"contact-current",
		"garden-kept-safe",
	]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they abide by the MLT license agreement
met contains "keeps-the-license" if facts["keeps-the-license"] == true

# (b) they fulfill the mission statement
met contains "fulfills-the-mission" if facts["fulfills-the-mission"] == true

# (c) they comply with the garden by-laws
met contains "keeps-the-bylaws" if facts["keeps-the-bylaws"] == true

# (d) they act in a courteous manner
met contains "courteous" if facts.courteous == true

# (e) their contact information is current
met contains "contact-current" if facts["contact-current"] == true

# (f) they maintain the security and safety of the garden
met contains "garden-kept-safe" if facts["garden-kept-safe"] == true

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
#     "keeps-the-license": "They abide by the MLT license agreement."
#     "fulfills-the-mission": "They fulfill the mission statement."
#     "keeps-the-bylaws": "They comply with the garden by-laws."
#     courteous: "They act in a courteous manner."
#     "contact-current": "They keep their contact information current."
#     "garden-kept-safe": "They maintain the security and safety of the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
