# METADATA
# title: "A photo to post"
# description: >-
#   The garden’s photos show it full of plants and people enjoying it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-photo-to-post"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-photo-to-post"
#     title: "A photo to post"
#     comments: "file://./comments.md#a-photo-to-post"
#     kind: "permission"
#     topic: "communications"
#     subject: "A photo of an event"
#     verb: "is"
#     action: "one to post"
#     facts:
#       - id: "awkward-faces"
#         type: "yes-no"
#         label: "someone’s face is caught awkwardly"
#         negative: "nobody is caught awkwardly"
#       - id: "clutter-in-frame"
#         type: "yes-no"
#         label: "there are cups, trash, phones, signs or clutter in it"
#         negative: "it is tidy"
#       - id: "empty-audience"
#         type: "yes-no"
#         label: "the audience looks empty, or it is the same people again"
#         negative: "the garden looks full"
#       - id: "plants-in-frame"
#         type: "yes-no"
#         label: "it shows the garden surrounded by plants"
#         negative: "it shows no plants"
#     requirements:
#       - id: "flattering"
#         condition: {match: "all", tests: [{fact: "awkward-faces", is: false}]}
#         reason: "No awkward faces: better a back turned, or a plant in front."
#       - id: "tidy"
#         condition:
#           match: "all"
#           tests: [{fact: "clutter-in-frame", is: false}]
#         reason: "No cups, food trash, phones, piles of signs,
#           clutter or unswept ground, nor anything questionable about
#           handling food."
#       - id: "full"
#         condition:
#           match: "all"
#           tests: [{fact: "empty-audience", is: false}]
#         reason: "Not an empty audience, nor the same people over and over."
#       - id: "green"
#         condition:
#           match: "all"
#           tests: [{fact: "plants-in-frame", is: true}]
#         reason: "It makes it obvious the garden is surrounded by plants,
#           even in a photo of the neighbor’s ugly metal wall."
#     standard: "www.fairgarden.org/policies/photos"
package handbook["11th.garden"].policies["a-photo-to-post"]

import rego.v1

# METADATA
# title: "A photo to post"
# description: >-
#   A photo of an event is one to post only if all of these are true:
#
#   (a) nobody is caught awkwardly;
#
#   (b) it is tidy;
#
#   (c) the garden looks full;
#
#   (d) it shows the garden surrounded by plants.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "communications"
#   facts:
#     - "awkward-faces"
#     - "clutter-in-frame"
#     - "empty-audience"
#     - "plants-in-frame"
#   standard: "www.fairgarden.org/policies/photos"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# awkward-faces: whether someone’s face is caught awkwardly; true or false
# clutter-in-frame: whether there are cups, trash, phones,
# signs or clutter in it; true or false
# empty-audience: whether the audience looks empty,
# or it is the same people again; true or false
# plants-in-frame: whether it shows the garden surrounded by plants;
# true or false
told_fact("awkward-faces") := input.facts["awkward-faces"] if is_boolean(input.facts["awkward-faces"])

told_fact("clutter-in-frame") := input.facts["clutter-in-frame"] if is_boolean(input.facts["clutter-in-frame"])

told_fact("empty-audience") := input.facts["empty-audience"] if is_boolean(input.facts["empty-audience"])

told_fact("plants-in-frame") := input.facts["plants-in-frame"] if is_boolean(input.facts["plants-in-frame"])

fact_pairs contains [id, value] if {
	some id in ["awkward-faces", "clutter-in-frame", "empty-audience", "plants-in-frame"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["awkward-faces", "clutter-in-frame", "empty-audience", "plants-in-frame"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) nobody is caught awkwardly
met contains "flattering" if facts["awkward-faces"] == false

# (b) it is tidy
met contains "tidy" if facts["clutter-in-frame"] == false

# (c) the garden looks full
met contains "full" if facts["empty-audience"] == false

# (d) it shows the garden surrounded by plants
met contains "green" if facts["plants-in-frame"] == true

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
#     flattering: "No awkward faces: better a back turned, or a plant in front."
#     tidy: "No cups, food trash, phones, piles of signs,
#       clutter or unswept ground, nor anything questionable about
#       handling food."
#     full: "Not an empty audience, nor the same people over and over."
#     green: "It makes it obvious the garden is surrounded by plants,
#       even in a photo of the neighbor’s ugly metal wall."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
