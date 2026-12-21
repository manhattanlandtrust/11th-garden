# METADATA
# title: "A complete project proposal"
# description: >-
#   A project that is fully thought through avoids confusion and conflict,
#   and never stops halfway.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-complete-project-proposal"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-complete-project-proposal"
#     title: "A complete project proposal"
#     comments: "file://./comments.md#a-complete-project-proposal"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A project proposal"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "answers-description"
#         type: "yes-no"
#         label: "it answers Description"
#         negative: "it leaves out Description"
#       - id: "answers-sketch"
#         type: "yes-no"
#         label: "it answers Sketch"
#         negative: "it leaves out Sketch"
#       - id: "answers-benefits"
#         type: "yes-no"
#         label: "it answers Benefits"
#         negative: "it leaves out Benefits"
#       - id: "answers-challenges"
#         type: "yes-no"
#         label: "it answers Challenges"
#         negative: "it leaves out Challenges"
#       - id: "answers-maintenance"
#         type: "yes-no"
#         label: "it answers Additional Maintenance"
#         negative: "it leaves out Additional Maintenance"
#       - id: "answers-funding"
#         type: "yes-no"
#         label: "it answers Funding & Materials"
#         negative: "it leaves out Funding & Materials"
#       - id: "answers-tools"
#         type: "yes-no"
#         label: "it answers Tools & Safety"
#         negative: "it leaves out Tools & Safety"
#       - id: "answers-space"
#         type: "yes-no"
#         label: "it answers Space & History"
#         negative: "it leaves out Space & History"
#       - id: "answers-timeline"
#         type: "yes-no"
#         label: "it answers Timeline"
#         negative: "it leaves out Timeline"
#       - id: "answers-steward"
#         type: "yes-no"
#         label: "it answers Steward"
#         negative: "it leaves out Steward"
#       - id: "answers-alternatives"
#         type: "yes-no"
#         label: "it answers Alternatives"
#         negative: "it leaves out Alternatives"
#       - id: "answers-details"
#         type: "yes-no"
#         label: "it answers Details"
#         negative: "it leaves out Details"
#     requirements:
#       - id: "description"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-description", is: true}]
#         reason: "It summarizes the project."
#       - id: "sketch"
#         condition: {match: "all", tests: [{fact: "answers-sketch", is: true}]}
#         reason: "It attaches a single rough sketch of the completed project."
#       - id: "benefits"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-benefits", is: true}]
#         reason: "It says why the project will benefit the garden,
#           the community, and the membership."
#       - id: "challenges"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-challenges", is: true}]
#         reason: "It gives the project’s challenges
#           and how they will be remedied: for example, permanent damage,
#           spills of paint, concrete or wood stain, weather during the work,
#           weather after the work is done, and mistakes."
#       - id: "maintenance"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-maintenance", is: true}]
#         reason: "It says what the project adds
#           that the membership will have to maintain,
#           and any cost of that maintenance."
#       - id: "funding"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-funding", is: true}]
#         reason: "It says how much funding is required,
#           detailing every supply with its cost and quantity,
#           all in stock at a New York location,
#           as the MLT’s tax exempt number does not work in New Jersey;
#           and whether grants or garden funds will be required.
#           A project that runs out of funding cannot pause work
#           or disturb regular garden operations;
#           smaller projects have less risk of going over budget."
#       - id: "tools"
#         condition: {match: "all", tests: [{fact: "answers-tools", is: true}]}
#         reason: "It says what tools are needed,
#           whether anything new must be bought,
#           and any safety concerns with the tools."
#       - id: "space"
#         condition: {match: "all", tests: [{fact: "answers-space", is: true}]}
#         reason: "It attaches a photo of the space where the project will be,
#           and says whether it needs extra space,
#           whether something existing must be removed,
#           any significant change to the look and feel of the garden,
#           and the efforts to maintain the history of the garden."
#       - id: "timeline"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-timeline", is: true}]
#         reason: "It says how long the project and the delivery of its
#           materials will take, and outlines each step,
#           especially if volunteers will work over multiple days."
#       - id: "steward"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-steward", is: true}]
#         reason: "It says whether a committee will oversee the project
#           and a person lead it: someone to make minor adjustments to the plan
#           when new challenges arise, on which a committee can vote,
#           if desired. Such small changes are carefully considered
#           and do not deviate from the original description,
#           as replacing one type of screw with another,
#           or reinforcing a sagging portion of a deck."
#       - id: "alternatives"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-alternatives", is: true}]
#         reason: "It gives other ways of accomplishing the project,
#           their flaws, and how the plan differs."
#       - id: "details"
#         condition:
#           match: "all"
#           tests: [{fact: "answers-details", is: true}]
#         reason: "It describes the project as clearly as possible:
#           with schematics with all measurements defined,
#           if it includes construction, and any special care a volunteer must
#           take assembling materials, so that a replacement could fill in on a
#           day the steward cannot lead. Carefully detailed projects can avoid
#           confusion and conflict."
#     standard: "projects.fairgarden.org/policies/proposals"
package handbook["11th.garden"].policies["a-complete-project-proposal"]

import rego.v1

# METADATA
# title: "A complete project proposal"
# description: >-
#   A project proposal is complete only if all of these are true:
#
#   (a) it answers Description;
#
#   (b) it answers Sketch;
#
#   (c) it answers Benefits;
#
#   (d) it answers Challenges;
#
#   (e) it answers Additional Maintenance;
#
#   (f) it answers Funding & Materials;
#
#   (g) it answers Tools & Safety;
#
#   (h) it answers Space & History;
#
#   (i) it answers Timeline;
#
#   (j) it answers Steward;
#
#   (k) it answers Alternatives;
#
#   (l) it answers Details.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "answers-description"
#     - "answers-sketch"
#     - "answers-benefits"
#     - "answers-challenges"
#     - "answers-maintenance"
#     - "answers-funding"
#     - "answers-tools"
#     - "answers-space"
#     - "answers-timeline"
#     - "answers-steward"
#     - "answers-alternatives"
#     - "answers-details"
#   standard: "projects.fairgarden.org/policies/proposals"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# answers-description: whether it answers Description; true or false
# answers-sketch: whether it answers Sketch; true or false
# answers-benefits: whether it answers Benefits; true or false
# answers-challenges: whether it answers Challenges; true or false
# answers-maintenance: whether it answers Additional Maintenance; true or false
# answers-funding: whether it answers Funding & Materials; true or false
# answers-tools: whether it answers Tools & Safety; true or false
# answers-space: whether it answers Space & History; true or false
# answers-timeline: whether it answers Timeline; true or false
# answers-steward: whether it answers Steward; true or false
# answers-alternatives: whether it answers Alternatives; true or false
# answers-details: whether it answers Details; true or false
told_fact("answers-description") := input.facts["answers-description"] if is_boolean(input.facts["answers-description"])

told_fact("answers-sketch") := input.facts["answers-sketch"] if is_boolean(input.facts["answers-sketch"])

told_fact("answers-benefits") := input.facts["answers-benefits"] if is_boolean(input.facts["answers-benefits"])

told_fact("answers-challenges") := input.facts["answers-challenges"] if is_boolean(input.facts["answers-challenges"])

told_fact("answers-maintenance") := input.facts["answers-maintenance"] if is_boolean(input.facts["answers-maintenance"])

told_fact("answers-funding") := input.facts["answers-funding"] if is_boolean(input.facts["answers-funding"])

told_fact("answers-tools") := input.facts["answers-tools"] if is_boolean(input.facts["answers-tools"])

told_fact("answers-space") := input.facts["answers-space"] if is_boolean(input.facts["answers-space"])

told_fact("answers-timeline") := input.facts["answers-timeline"] if is_boolean(input.facts["answers-timeline"])

told_fact("answers-steward") := input.facts["answers-steward"] if is_boolean(input.facts["answers-steward"])

told_fact("answers-alternatives") := input.facts["answers-alternatives"] if {
	is_boolean(input.facts["answers-alternatives"])
}

told_fact("answers-details") := input.facts["answers-details"] if is_boolean(input.facts["answers-details"])

fact_pairs contains [id, value] if {
	some id in [
		"answers-description",
		"answers-sketch",
		"answers-benefits",
		"answers-challenges",
		"answers-maintenance",
		"answers-funding",
		"answers-tools",
		"answers-space",
		"answers-timeline",
		"answers-steward",
		"answers-alternatives",
		"answers-details",
	]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"answers-description",
		"answers-sketch",
		"answers-benefits",
		"answers-challenges",
		"answers-maintenance",
		"answers-funding",
		"answers-tools",
		"answers-space",
		"answers-timeline",
		"answers-steward",
		"answers-alternatives",
		"answers-details",
	]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it answers Description
met contains "description" if facts["answers-description"] == true

# (b) it answers Sketch
met contains "sketch" if facts["answers-sketch"] == true

# (c) it answers Benefits
met contains "benefits" if facts["answers-benefits"] == true

# (d) it answers Challenges
met contains "challenges" if facts["answers-challenges"] == true

# (e) it answers Additional Maintenance
met contains "maintenance" if facts["answers-maintenance"] == true

# (f) it answers Funding & Materials
met contains "funding" if facts["answers-funding"] == true

# (g) it answers Tools & Safety
met contains "tools" if facts["answers-tools"] == true

# (h) it answers Space & History
met contains "space" if facts["answers-space"] == true

# (i) it answers Timeline
met contains "timeline" if facts["answers-timeline"] == true

# (j) it answers Steward
met contains "steward" if facts["answers-steward"] == true

# (k) it answers Alternatives
met contains "alternatives" if facts["answers-alternatives"] == true

# (l) it answers Details
met contains "details" if facts["answers-details"] == true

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
#     description: "It summarizes the project."
#     sketch: "It attaches a single rough sketch of the completed project."
#     benefits: "It says why the project will benefit the garden, the community,
#       and the membership."
#     challenges: "It gives the project’s challenges
#       and how they will be remedied: for example, permanent damage,
#       spills of paint, concrete or wood stain, weather during the work,
#       weather after the work is done, and mistakes."
#     maintenance: "It says what the project adds
#       that the membership will have to maintain,
#       and any cost of that maintenance."
#     funding: "It says how much funding is required,
#       detailing every supply with its cost and quantity,
#       all in stock at a New York location, as the MLT’s tax exempt number does
#       not work in New Jersey; and whether grants
#       or garden funds will be required. A project
#       that runs out of funding cannot pause work
#       or disturb regular garden operations; smaller projects have less risk of
#       going over budget."
#     tools: "It says what tools are needed, whether anything new must be
#       bought, and any safety concerns with the tools."
#     space: "It attaches a photo of the space where the project will be,
#       and says whether it needs extra space, whether something existing must
#       be removed, any significant change to the look and feel of the garden,
#       and the efforts to maintain the history of the garden."
#     timeline: "It says how long the project and the delivery of its materials
#       will take, and outlines each step, especially
#       if volunteers will work over multiple days."
#     steward: "It says whether a committee will oversee the project
#       and a person lead it: someone to make minor adjustments to the plan
#       when new challenges arise, on which a committee can vote, if desired.
#       Such small changes are carefully considered
#       and do not deviate from the original description,
#       as replacing one type of screw with another,
#       or reinforcing a sagging portion of a deck."
#     alternatives: "It gives other ways of accomplishing the project,
#       their flaws, and how the plan differs."
#     details: "It describes the project as clearly as possible:
#       with schematics with all measurements defined,
#       if it includes construction, and any special care a volunteer must take
#       assembling materials, so that a replacement could fill in on a day the
#       steward cannot lead. Carefully detailed projects can avoid confusion
#       and conflict."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
