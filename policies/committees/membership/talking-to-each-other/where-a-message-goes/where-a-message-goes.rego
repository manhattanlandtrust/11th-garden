# METADATA
# title: "Garden chat room types"
# description: >-
#   Everyone reads the rooms they need, and nothing is lost in one long chat.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#garden-chat-room-types"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "where-a-message-goes"
#     title: "Garden chat room types"
#     comments: "file://./comments.md#garden-chat-room-types"
#     kind: "choice"
#     topic: "communications"
#     lead: "In the garden chat, it goes in the room for"
#     facts:
#       - id: "topic"
#         type: "choice"
#         label: "what it is about"
#         choices:
#           - id: "day-to-day"
#             label: "day-to-day communication, invitations for volunteer days
#               (planting, sweeping, watering, cleaning, etc.),
#               or something broken"
#           - id: "maintenance"
#             label: "discussion and planning about maintenance work
#               (restoration, repair, demolition, etc.),
#               or violations of garden rules (food in the trash,
#               tools not put away, etc.)"
#           - id: "requests"
#             label: "requests to borrow a tool,
#               or to remind members of a policy (like throwing food away
#               outside the garden)"
#           - id: "approved-project"
#             label: "work for an approved project stewarded by the Special
#               Projects Committee, or planning work days for an approved plan"
#           - id: "draft-project"
#             label: "planning a draft project document stewarded by the Special
#               Projects Committee (new construction, improvements),
#               or ideas for new projects"
#           - id: "new-event"
#             label: "ideas for new events, or requests to hold an event"
#           - id: "upcoming-event"
#             label: "planning around an upcoming event,
#               logistics on the day of an event,
#               or complaints about noise or improper cleanup from an event"
#           - id: "membership"
#             label: "questions about membership requirements
#               or the recruiting process, or adding items to the monthly
#               newsletter or meeting agenda"
#           - id: "members"
#             label: "coordinating open hours, assigning a mentor to a new
#               member, lost keys, or resignations"
#           - id: "media"
#             label: "photos and videos of the garden to share on social media
#               or the website"
#           - id: "decluttering"
#             label: "discussion about removing items from the garden,
#               or organization"
#           - id: "treasury"
#             label: "receipts and reimbursement requests,
#               discussion and questions about the annual budget,
#               tax and accounting, or member dues"
#           - id: "fundraising"
#             label: "ideas to raise money for the garden"
#           - id: "volunteers"
#             label: "invitations to volunteer and work days, to non-members"
#           - id: "potential-members"
#             label: "invitations to volunteer and work days,
#               for potential members to gain their hours,
#               or any questions or discussion from a new member"
#           - id: "key-members"
#             label: "any questions or discussion from key members about opening
#               or membership requirements"
#           - id: "agenda-and-newsletter"
#             label: "the meeting agenda and minutes,
#               or newsletter items as soon as they are added,
#               instead of waiting for the monthly email (asked for in the
#               Membership room)"
#           - id: "upcoming"
#             label: "upcoming events (asked for in the Events room),
#               upcoming work days (scheduled in the Special Projects
#               or the Operations and Maintenance room), or policy reminders"
#           - id: "executive"
#             label: "discussion about policy and enforcement,
#               disciplinary discussion about individual members,
#               or administrative work"
#     outcomes:
#       - id: "operations-and-maintenance"
#         label: "Operations and Maintenance"
#       - id: "special-projects"
#         label: "Special Projects"
#       - id: "events"
#         label: "Events"
#       - id: "membership"
#         label: "Membership"
#       - id: "media"
#         label: "Media"
#       - id: "decluttering"
#         label: "Decluttering"
#       - id: "treasury"
#         label: "Treasury"
#       - id: "fundraising"
#         label: "Fundraising"
#       - id: "friends"
#         label: "Friends of the Garden / Volunteers"
#       - id: "sprouts"
#         label: "Sprouts / Potential Members"
#       - id: "saplings"
#         label: "Saplings / Key Members"
#       - id: "announcements"
#         label: "Announcements"
#       - id: "executive"
#         label: "Executive Body"
#     cases:
#       - id: "special-projects"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "topic", among: ["approved-project", "draft-project"]}
#         outcome: "special-projects"
#       - id: "events"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["new-event", "upcoming-event"]}]
#         outcome: "events"
#       - id: "membership"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["membership", "members"]}]
#         outcome: "membership"
#       - id: "media"
#         condition: {match: "all", tests: [{fact: "topic", among: ["media"]}]}
#         outcome: "media"
#       - id: "decluttering"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["decluttering"]}]
#         outcome: "decluttering"
#       - id: "treasury"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["treasury"]}]
#         outcome: "treasury"
#       - id: "fundraising"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["fundraising"]}]
#         outcome: "fundraising"
#       - id: "friends"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["volunteers"]}]
#         outcome: "friends"
#       - id: "sprouts"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["potential-members"]}]
#         outcome: "sprouts"
#       - id: "saplings"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["key-members"]}]
#         outcome: "saplings"
#       - id: "announcements"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "topic", among: ["agenda-and-newsletter", "upcoming"]}
#         outcome: "announcements"
#       - id: "executive"
#         condition:
#           match: "all"
#           tests: [{fact: "topic", among: ["executive"]}]
#         outcome: "executive"
#     otherwise: "operations-and-maintenance"
#     standard: "www.fairgarden.org/policies/chat-rooms"
package handbook["11th.garden"].policies["where-a-message-goes"]

import rego.v1

# METADATA
# title: "Garden chat room types"
# description: >-
#   In the garden chat, it goes in the room for the first of these that applies:
#
#   (a) Special Projects, if what it is about is work for an approved project
#   stewarded by the Special Projects Committee,
#   or planning work days for an approved plan or planning a draft project
#   document stewarded by the Special Projects Committee (new construction,
#   improvements), or ideas for new projects;
#
#   (b) Events, if what it is about is ideas for new events,
#   or requests to hold an event or planning around an upcoming event,
#   logistics on the day of an event, or complaints about noise
#   or improper cleanup from an event;
#
#   (c) Membership, if what it is about is questions about membership
#   requirements or the recruiting process, or adding items to the monthly
#   newsletter or meeting agenda or coordinating open hours,
#   assigning a mentor to a new member, lost keys, or resignations;
#
#   (d) Media, if what it is about is photos and videos of the garden to share
#   on social media or the website;
#
#   (e) Decluttering, if what it is about is discussion about removing items
#   from the garden, or organization;
#
#   (f) Treasury, if what it is about is receipts and reimbursement requests,
#   discussion and questions about the annual budget, tax and accounting,
#   or member dues;
#
#   (g) Fundraising, if what it is about is ideas to raise money for the garden;
#
#   (h) Friends of the Garden / Volunteers, if what it is about is invitations
#   to volunteer and work days, to non-members;
#
#   (i) Sprouts / Potential Members, if what it is about is invitations to
#   volunteer and work days, for potential members to gain their hours,
#   or any questions or discussion from a new member;
#
#   (j) Saplings / Key Members, if what it is about is any questions
#   or discussion from key members about opening or membership requirements;
#
#   (k) Announcements, if what it is about is the meeting agenda and minutes,
#   or newsletter items as soon as they are added,
#   instead of waiting for the monthly email (asked for in the Membership room)
#   or upcoming events (asked for in the Events room),
#   upcoming work days (scheduled in the Special Projects or the Operations
#   and Maintenance room), or policy reminders;
#
#   (l) Executive Body, if what it is about is discussion about policy
#   and enforcement, disciplinary discussion about individual members,
#   or administrative work;
#
#   (m) Operations and Maintenance, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "communications"
#   facts:
#     - "topic"
#   standard: "www.fairgarden.org/policies/chat-rooms"
decision := {"outcome": outcome, "label": label, "missing": missing, "authority": authority}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# topic: what it is about; one of day-to-day, maintenance, requests,
# approved-project, draft-project, new-event, upcoming-event, membership,
# members, media, decluttering, treasury, fundraising, volunteers,
# potential-members, key-members, agenda-and-newsletter, upcoming, executive
told_fact("topic") := input.facts.topic if {
	is_string(input.facts.topic)
	input.facts.topic in {
		"day-to-day",
		"maintenance",
		"requests",
		"approved-project",
		"draft-project",
		"new-event",
		"upcoming-event",
		"membership",
		"members",
		"media",
		"decluttering",
		"treasury",
		"fundraising",
		"volunteers",
		"potential-members",
		"key-members",
		"agenda-and-newsletter",
		"upcoming",
		"executive",
	}
}

fact_pairs contains ["topic", value] if value := told_fact("topic")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["topic"] if not "topic" in told

# (a) Special Projects, if what it is about is work for an approved project
#     stewarded by the Special Projects Committee,
#     or planning work days for an approved plan or planning a draft project
#     document stewarded by the Special Projects Committee (new construction,
#     improvements), or ideas for new projects
fits contains "special-projects" if facts.topic in {"approved-project", "draft-project"}

# (b) Events, if what it is about is ideas for new events,
#     or requests to hold an event or planning around an upcoming event,
#     logistics on the day of an event, or complaints about noise
#     or improper cleanup from an event
fits contains "events" if facts.topic in {"new-event", "upcoming-event"}

# (c) Membership, if what it is about is questions about membership requirements
#     or the recruiting process, or adding items to the monthly newsletter
#     or meeting agenda or coordinating open hours,
#     assigning a mentor to a new member, lost keys, or resignations
fits contains "membership" if facts.topic in {"membership", "members"}

# (d) Media, if what it is about is photos and videos of the garden to share on
#     social media or the website
fits contains "media" if facts.topic == "media"

# (e) Decluttering, if what it is about is discussion about removing items from
#     the garden, or organization
fits contains "decluttering" if facts.topic == "decluttering"

# (f) Treasury, if what it is about is receipts and reimbursement requests,
#     discussion and questions about the annual budget, tax and accounting,
#     or member dues
fits contains "treasury" if facts.topic == "treasury"

# (g) Fundraising, if what it is about is ideas to raise money for the garden
fits contains "fundraising" if facts.topic == "fundraising"

# (h) Friends of the Garden / Volunteers, if what it is about is invitations to
#     volunteer and work days, to non-members
fits contains "friends" if facts.topic == "volunteers"

# (i) Sprouts / Potential Members, if what it is about is invitations to
#     volunteer and work days, for potential members to gain their hours,
#     or any questions or discussion from a new member
fits contains "sprouts" if facts.topic == "potential-members"

# (j) Saplings / Key Members, if what it is about is any questions
#     or discussion from key members about opening or membership requirements
fits contains "saplings" if facts.topic == "key-members"

# (k) Announcements, if what it is about is the meeting agenda and minutes,
#     or newsletter items as soon as they are added,
#     instead of waiting for the monthly email (asked for in the Membership
#     room) or upcoming events (asked for in the Events room),
#     upcoming work days (scheduled in the Special Projects or the Operations
#     and Maintenance room), or policy reminders
fits contains "announcements" if facts.topic in {"agenda-and-newsletter", "upcoming"}

# (l) Executive Body, if what it is about is discussion about policy
#     and enforcement, disciplinary discussion about individual members,
#     or administrative work
fits contains "executive" if facts.topic == "executive"

default first_fit := "operations-and-maintenance"

# The first case that fits is the answer, and otherwise the last.
first_fit := "special-projects" if {
	"special-projects" in fits
} else := "events" if {
	"events" in fits
} else := "membership" if {
	"membership" in fits
} else := "media" if {
	"media" in fits
} else := "decluttering" if {
	"decluttering" in fits
} else := "treasury" if {
	"treasury" in fits
} else := "fundraising" if {
	"fundraising" in fits
} else := "friends" if {
	"friends" in fits
} else := "sprouts" if {
	"sprouts" in fits
} else := "saplings" if {
	"saplings" in fits
} else := "announcements" if {
	"announcements" in fits
} else := "executive" if {
	"executive" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"operations-and-maintenance": "Operations and Maintenance",
	"special-projects": "Special Projects",
	"events": "Events",
	"membership": "Membership",
	"media": "Media",
	"decluttering": "Decluttering",
	"treasury": "Treasury",
	"fundraising": "Fundraising",
	"friends": "Friends of the Garden / Volunteers",
	"sprouts": "Sprouts / Potential Members",
	"saplings": "Saplings / Key Members",
	"announcements": "Announcements",
	"executive": "Executive Body",
}

default authority := null

authority := authorities[outcome]

# The role that has the authority, for each that is one:
# the name it is assigned by. Or the policy that says.
authorities := {"executive": "executive"}

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"where-a-message-goes": {
		"says": "Garden chat room types",
		"outcome": "where-a-message-goes",
		"label": "whoever “Garden chat room types” says",
		"authority": "policy:where-a-message-goes",
	},
}
