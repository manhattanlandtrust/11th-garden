# The examples of Garden chat room types, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["where-a-message-goes_test"]

import data.handbook["11th.garden"].policies["where-a-message-goes"] as policy
import rego.v1

# Example: About day to day
# What it is about is day-to-day communication, invitations for volunteer days
# (planting, sweeping, watering, cleaning, etc.), or something broken.
# The answer should be Operations and Maintenance.

# METADATA
# title: "About day to day"
# custom:
#   example:
#     id: "about-day-to-day"
#     title: "About day to day"
#     facts: {topic: "day-to-day"}
#     expect: {outcome: "operations-and-maintenance"}
test_about_day_to_day if {
	answer := policy.decision with input as {"facts": {"topic": "day-to-day"}}
	answer.outcome == "operations-and-maintenance"
}

# Example: About maintenance
# What it is about is discussion and planning about maintenance work
# (restoration, repair, demolition, etc.), or violations of garden rules (food
# in the trash, tools not put away, etc.).
# The answer should be Operations and Maintenance.

# METADATA
# title: "About maintenance"
# custom:
#   example:
#     id: "about-maintenance"
#     title: "About maintenance"
#     facts: {topic: "maintenance"}
#     expect: {outcome: "operations-and-maintenance"}
test_about_maintenance if {
	answer := policy.decision with input as {"facts": {"topic": "maintenance"}}
	answer.outcome == "operations-and-maintenance"
}

# Example: About requests
# What it is about is requests to borrow a tool, or to remind members of a
# policy (like throwing food away outside the garden).
# The answer should be Operations and Maintenance.

# METADATA
# title: "About requests"
# custom:
#   example:
#     id: "about-requests"
#     title: "About requests"
#     facts: {topic: "requests"}
#     expect: {outcome: "operations-and-maintenance"}
test_about_requests if {
	answer := policy.decision with input as {"facts": {"topic": "requests"}}
	answer.outcome == "operations-and-maintenance"
}

# Example: About approved project
# What it is about is work for an approved project stewarded by the Special
# Projects Committee, or planning work days for an approved plan.
# The answer should be Special Projects.

# METADATA
# title: "About approved project"
# custom:
#   example:
#     id: "about-approved-project"
#     title: "About approved project"
#     facts: {topic: "approved-project"}
#     expect: {outcome: "special-projects"}
test_about_approved_project if {
	answer := policy.decision with input as {"facts": {"topic": "approved-project"}}
	answer.outcome == "special-projects"
}

# Example: About draft project
# What it is about is planning a draft project document stewarded by the Special
# Projects Committee (new construction, improvements),
# or ideas for new projects.
# The answer should be Special Projects.

# METADATA
# title: "About draft project"
# custom:
#   example:
#     id: "about-draft-project"
#     title: "About draft project"
#     facts: {topic: "draft-project"}
#     expect: {outcome: "special-projects"}
test_about_draft_project if {
	answer := policy.decision with input as {"facts": {"topic": "draft-project"}}
	answer.outcome == "special-projects"
}

# Example: About new event
# What it is about is ideas for new events, or requests to hold an event.
# The answer should be Events.

# METADATA
# title: "About new event"
# custom:
#   example:
#     id: "about-new-event"
#     title: "About new event"
#     facts: {topic: "new-event"}
#     expect: {outcome: "events"}
test_about_new_event if {
	answer := policy.decision with input as {"facts": {"topic": "new-event"}}
	answer.outcome == "events"
}

# Example: About upcoming event
# What it is about is planning around an upcoming event,
# logistics on the day of an event, or complaints about noise
# or improper cleanup from an event.
# The answer should be Events.

# METADATA
# title: "About upcoming event"
# custom:
#   example:
#     id: "about-upcoming-event"
#     title: "About upcoming event"
#     facts: {topic: "upcoming-event"}
#     expect: {outcome: "events"}
test_about_upcoming_event if {
	answer := policy.decision with input as {"facts": {"topic": "upcoming-event"}}
	answer.outcome == "events"
}

# Example: About membership
# What it is about is questions about membership requirements
# or the recruiting process, or adding items to the monthly newsletter
# or meeting agenda.
# The answer should be Membership.

# METADATA
# title: "About membership"
# custom:
#   example:
#     id: "about-membership"
#     title: "About membership"
#     facts: {topic: "membership"}
#     expect: {outcome: "membership"}
test_about_membership if {
	answer := policy.decision with input as {"facts": {"topic": "membership"}}
	answer.outcome == "membership"
}

# Example: About members
# What it is about is coordinating open hours, assigning a mentor to a new
# member, lost keys, or resignations.
# The answer should be Membership.

# METADATA
# title: "About members"
# custom:
#   example:
#     id: "about-members"
#     title: "About members"
#     facts: {topic: "members"}
#     expect: {outcome: "membership"}
test_about_members if {
	answer := policy.decision with input as {"facts": {"topic": "members"}}
	answer.outcome == "membership"
}

# Example: About media
# What it is about is photos and videos of the garden to share on social media
# or the website.
# The answer should be Media.

# METADATA
# title: "About media"
# custom:
#   example:
#     id: "about-media"
#     title: "About media"
#     facts: {topic: "media"}
#     expect: {outcome: "media"}
test_about_media if {
	answer := policy.decision with input as {"facts": {"topic": "media"}}
	answer.outcome == "media"
}

# Example: About decluttering
# What it is about is discussion about removing items from the garden,
# or organization.
# The answer should be Decluttering.

# METADATA
# title: "About decluttering"
# custom:
#   example:
#     id: "about-decluttering"
#     title: "About decluttering"
#     facts: {topic: "decluttering"}
#     expect: {outcome: "decluttering"}
test_about_decluttering if {
	answer := policy.decision with input as {"facts": {"topic": "decluttering"}}
	answer.outcome == "decluttering"
}

# Example: About treasury
# What it is about is receipts and reimbursement requests,
# discussion and questions about the annual budget, tax and accounting,
# or member dues.
# The answer should be Treasury.

# METADATA
# title: "About treasury"
# custom:
#   example:
#     id: "about-treasury"
#     title: "About treasury"
#     facts: {topic: "treasury"}
#     expect: {outcome: "treasury"}
test_about_treasury if {
	answer := policy.decision with input as {"facts": {"topic": "treasury"}}
	answer.outcome == "treasury"
}

# Example: About fundraising
# What it is about is ideas to raise money for the garden.
# The answer should be Fundraising.

# METADATA
# title: "About fundraising"
# custom:
#   example:
#     id: "about-fundraising"
#     title: "About fundraising"
#     facts: {topic: "fundraising"}
#     expect: {outcome: "fundraising"}
test_about_fundraising if {
	answer := policy.decision with input as {"facts": {"topic": "fundraising"}}
	answer.outcome == "fundraising"
}

# Example: About volunteers
# What it is about is invitations to volunteer and work days, to non-members.
# The answer should be Friends of the Garden / Volunteers.

# METADATA
# title: "About volunteers"
# custom:
#   example:
#     id: "about-volunteers"
#     title: "About volunteers"
#     facts: {topic: "volunteers"}
#     expect: {outcome: "friends"}
test_about_volunteers if {
	answer := policy.decision with input as {"facts": {"topic": "volunteers"}}
	answer.outcome == "friends"
}

# Example: About potential members
# What it is about is invitations to volunteer and work days,
# for potential members to gain their hours, or any questions
# or discussion from a new member.
# The answer should be Sprouts / Potential Members.

# METADATA
# title: "About potential members"
# custom:
#   example:
#     id: "about-potential-members"
#     title: "About potential members"
#     facts: {topic: "potential-members"}
#     expect: {outcome: "sprouts"}
test_about_potential_members if {
	answer := policy.decision with input as {"facts": {"topic": "potential-members"}}
	answer.outcome == "sprouts"
}

# Example: About key members
# What it is about is any questions or discussion from key members about opening
# or membership requirements.
# The answer should be Saplings / Key Members.

# METADATA
# title: "About key members"
# custom:
#   example:
#     id: "about-key-members"
#     title: "About key members"
#     facts: {topic: "key-members"}
#     expect: {outcome: "saplings"}
test_about_key_members if {
	answer := policy.decision with input as {"facts": {"topic": "key-members"}}
	answer.outcome == "saplings"
}

# Example: About agenda and newsletter
# What it is about is the meeting agenda and minutes,
# or newsletter items as soon as they are added, instead of waiting for the
# monthly email (asked for in the Membership room).
# The answer should be Announcements.

# METADATA
# title: "About agenda and newsletter"
# custom:
#   example:
#     id: "about-agenda-and-newsletter"
#     title: "About agenda and newsletter"
#     facts: {topic: "agenda-and-newsletter"}
#     expect: {outcome: "announcements"}
test_about_agenda_and_newsletter if {
	answer := policy.decision with input as {"facts": {"topic": "agenda-and-newsletter"}}
	answer.outcome == "announcements"
}

# Example: About upcoming
# What it is about is upcoming events (asked for in the Events room),
# upcoming work days (scheduled in the Special Projects or the Operations
# and Maintenance room), or policy reminders.
# The answer should be Announcements.

# METADATA
# title: "About upcoming"
# custom:
#   example:
#     id: "about-upcoming"
#     title: "About upcoming"
#     facts: {topic: "upcoming"}
#     expect: {outcome: "announcements"}
test_about_upcoming if {
	answer := policy.decision with input as {"facts": {"topic": "upcoming"}}
	answer.outcome == "announcements"
}

# Example: About executive
# What it is about is discussion about policy and enforcement,
# disciplinary discussion about individual members, or administrative work.
# The answer should be Executive Body.

# METADATA
# title: "About executive"
# custom:
#   example:
#     id: "about-executive"
#     title: "About executive"
#     facts: {topic: "executive"}
#     expect: {outcome: "executive"}
test_about_executive if {
	answer := policy.decision with input as {"facts": {"topic": "executive"}}
	answer.outcome == "executive"
}
