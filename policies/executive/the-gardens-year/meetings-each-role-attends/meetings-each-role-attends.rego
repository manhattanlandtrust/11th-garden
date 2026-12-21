# METADATA
# title: "The meetings each role attends"
# description: >-
#   The meetings are shared out, so no one is at all of them,
#   and every committee has someone from the top.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-meetings-each-role-attends"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "meetings-each-role-attends"
#     title: "The meetings each role attends"
#     comments: "file://./comments.md#the-meetings-each-role-attends"
#     kind: "choice"
#     topic: "meetings"
#     lead: "They attend"
#     facts:
#       - id: "role"
#         type: "choice"
#         label: "their role"
#         choices:
#           - id: "chair"
#             label: "the Chair"
#           - id: "vice-chair"
#             label: "the Vice-Chair"
#           - id: "head"
#             label: "a committee head"
#           - id: "officer"
#             label: "the Secretary or the Treasurer, of the Executive Body"
#           - id: "full"
#             label: "a full member"
#           - id: "new"
#             label: "a new member"
#           - id: "other"
#             label: "a key member, a Friend or a visitor"
#     outcomes:
#       - id: "five"
#         label: "5 meetings: the General Meeting,
#           the Executive Committee Meeting, and half of the committee meetings
#           (about 3)"
#       - id: "three"
#         label: "3 meetings: the General Meeting,
#           the Executive Committee Meeting, and their committee meeting"
#       - id: "two-executive"
#         label: "2 meetings: the General Meeting
#           and the Executive Committee Meeting"
#       - id: "two"
#         label: "2 meetings: the General Meeting and one committee meeting"
#       - id: "one"
#         label: "1 meeting: the General Meeting"
#       - id: "unsaid"
#         label: "whatever meetings they choose,
#           as the meeting load does not say"
#     cases:
#       - id: "chairs"
#         condition:
#           match: "all"
#           tests: [{fact: "role", among: ["chair", "vice-chair"]}]
#         outcome: "five"
#       - id: "heads"
#         condition: {match: "all", tests: [{fact: "role", among: ["head"]}]}
#         outcome: "three"
#       - id: "officers"
#         condition: {match: "all", tests: [{fact: "role", among: ["officer"]}]}
#         outcome: "two-executive"
#       - id: "full"
#         condition: {match: "all", tests: [{fact: "role", among: ["full"]}]}
#         outcome: "two"
#       - id: "new"
#         condition: {match: "all", tests: [{fact: "role", among: ["new"]}]}
#         outcome: "one"
#     otherwise: "unsaid"
#     standard: "meetings.fairgarden.org/policies/attendance-load"
package handbook["11th.garden"].policies["meetings-each-role-attends"]

import rego.v1

# METADATA
# title: "The meetings each role attends"
# description: >-
#   They attend the first of these that applies:
#
#   (a) 5 meetings: the General Meeting, the Executive Committee Meeting,
#   and half of the committee meetings (about 3),
#   if their role is the Chair or the Vice-Chair;
#
#   (b) 3 meetings: the General Meeting, the Executive Committee Meeting,
#   and their committee meeting, if their role is a committee head;
#
#   (c) 2 meetings: the General Meeting and the Executive Committee Meeting,
#   if their role is the Secretary or the Treasurer, of the Executive Body;
#
#   (d) 2 meetings: the General Meeting and one committee meeting,
#   if their role is a full member;
#
#   (e) 1 meeting: the General Meeting, if their role is a new member;
#
#   (f) whatever meetings they choose, as the meeting load does not say,
#   in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "meetings"
#   facts:
#     - "role"
#   standard: "meetings.fairgarden.org/policies/attendance-load"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# role: their role; one of chair, vice-chair, head, officer, full, new, other
told_fact("role") := input.facts.role if {
	is_string(input.facts.role)
	input.facts.role in {"chair", "vice-chair", "head", "officer", "full", "new", "other"}
}

fact_pairs contains ["role", value] if value := told_fact("role")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["role"] if not "role" in told

# (a) 5 meetings: the General Meeting, the Executive Committee Meeting,
#     and half of the committee meetings (about 3),
#     if their role is the Chair or the Vice-Chair
fits contains "chairs" if facts.role in {"chair", "vice-chair"}

# (b) 3 meetings: the General Meeting, the Executive Committee Meeting,
#     and their committee meeting, if their role is a committee head
fits contains "heads" if facts.role == "head"

# (c) 2 meetings: the General Meeting and the Executive Committee Meeting,
#     if their role is the Secretary or the Treasurer, of the Executive Body
fits contains "officers" if facts.role == "officer"

# (d) 2 meetings: the General Meeting and one committee meeting,
#     if their role is a full member
fits contains "full" if facts.role == "full"

# (e) 1 meeting: the General Meeting, if their role is a new member
fits contains "new" if facts.role == "new"

default first_fit := "unsaid"

# The first case that fits is the answer, and otherwise the last.
first_fit := "five" if {
	"chairs" in fits
} else := "three" if {
	"heads" in fits
} else := "two-executive" if {
	"officers" in fits
} else := "two" if {
	"full" in fits
} else := "one" if {
	"new" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
# METADATA
# custom:
#   labels:
#     five: "5 meetings: the General Meeting, the Executive Committee Meeting,
#       and half of the committee meetings (about 3)"
#     three: "3 meetings: the General Meeting, the Executive Committee Meeting,
#       and their committee meeting"
#     "two-executive": "2 meetings: the General Meeting
#       and the Executive Committee Meeting"
#     two: "2 meetings: the General Meeting and one committee meeting"
#     one: "1 meeting: the General Meeting"
#     unsaid: "whatever meetings they choose, as the meeting load does not say"
labels := said.custom.labels if said := rego.metadata.rule()
