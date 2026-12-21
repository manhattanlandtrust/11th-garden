# METADATA
# title: "A flyer"
# description: >-
#   Every flyer looks like the garden’s, is cheap to print,
#   and anyone can change its date.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-flyer"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-flyer"
#     title: "A flyer"
#     comments: "file://./comments.md#a-flyer"
#     kind: "permission"
#     topic: "communications"
#     subject: "A flyer for an event"
#     verb: "is"
#     action: "ready to print"
#     facts:
#       - id: "name-written-right"
#         type: "yes-no"
#         label: "it writes the name as 11th Street Community Garden"
#         negative: "it writes the name some other way"
#       - id: "serif"
#         type: "yes-no"
#         label: "it is in a serif font"
#         negative: "it is in a sans-serif font"
#       - id: "black-ink"
#         type: "yes-no"
#         label: "it prints in black ink only"
#         negative: "it needs color ink"
#       - id: "text-editable"
#         type: "yes-no"
#         label: "its words can be changed in Google Drawings"
#         negative: "its words are part of the image"
#       - id: "margin-inches"
#         type: "number"
#         label: "its margins, in inches"
#     requirements:
#       - id: "name"
#         condition:
#           match: "all"
#           tests: [{fact: "name-written-right", is: true}]
#         reason: "The garden’s name is always written “11th Street
#           Community Garden”."
#       - id: "serif"
#         condition: {match: "all", tests: [{fact: "serif", is: true}]}
#         reason: "In a serif font: EB Garamond, which Google Docs has,
#           otherwise Arvo."
#       - id: "black-ink"
#         condition: {match: "all", tests: [{fact: "black-ink", is: true}]}
#         reason: "In black ink only, the cheapest to print:
#           since the paper is colored, it is still noticeable."
#       - id: "editable"
#         condition: {match: "all", tests: [{fact: "text-editable", is: true}]}
#         reason: "The design is exported without any text,
#           and its words added again in Google Drawings,
#           so it is easy for anyone to change the date or details."
#       - id: "margins"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "margin-inches", compare: "at-least", to: {number: 0.5}}
#         reason: "On paper, ½ inch margins usually work well,
#           otherwise 1 inch."
#     standard: "www.fairgarden.org/policies/flyers"
package handbook["11th.garden"].policies["a-flyer"]

import rego.v1

# METADATA
# title: "A flyer"
# description: >-
#   A flyer for an event is ready to print only if all of these are true:
#
#   (a) it writes the name as 11th Street Community Garden;
#
#   (b) it is in a serif font;
#
#   (c) it prints in black ink only;
#
#   (d) its words can be changed in Google Drawings;
#
#   (e) its margins, in inches is at least 0.5.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "communications"
#   facts:
#     - "name-written-right"
#     - "serif"
#     - "black-ink"
#     - "text-editable"
#     - "margin-inches"
#   standard: "www.fairgarden.org/policies/flyers"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# name-written-right: whether it writes the name as 11th Street Community
# Garden; true or false
# serif: whether it is in a serif font; true or false
# black-ink: whether it prints in black ink only; true or false
# text-editable: whether its words can be changed in Google Drawings;
# true or false
# margin-inches: its margins, in inches; a number
told_fact("name-written-right") := input.facts["name-written-right"] if is_boolean(input.facts["name-written-right"])

told_fact("serif") := input.facts.serif if is_boolean(input.facts.serif)

told_fact("black-ink") := input.facts["black-ink"] if is_boolean(input.facts["black-ink"])

told_fact("text-editable") := input.facts["text-editable"] if is_boolean(input.facts["text-editable"])

told_fact("margin-inches") := input.facts["margin-inches"] if is_number(input.facts["margin-inches"])

fact_pairs contains [id, value] if {
	some id in ["name-written-right", "serif", "black-ink", "text-editable", "margin-inches"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["name-written-right", "serif", "black-ink", "text-editable", "margin-inches"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it writes the name as 11th Street Community Garden
met contains "name" if facts["name-written-right"] == true

# (b) it is in a serif font
met contains "serif" if facts.serif == true

# (c) it prints in black ink only
met contains "black-ink" if facts["black-ink"] == true

# (d) its words can be changed in Google Drawings
met contains "editable" if facts["text-editable"] == true

# (e) its margins, in inches is at least 0.5
met contains "margins" if facts["margin-inches"] >= 0.5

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
#     name: "The garden’s name is always written “11th Street
#       Community Garden”."
#     serif: "In a serif font: EB Garamond, which Google Docs has,
#       otherwise Arvo."
#     "black-ink": "In black ink only, the cheapest to print:
#       since the paper is colored, it is still noticeable."
#     editable: "The design is exported without any text,
#       and its words added again in Google Drawings,
#       so it is easy for anyone to change the date or details."
#     margins: "On paper, ½ inch margins usually work well, otherwise 1 inch."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
