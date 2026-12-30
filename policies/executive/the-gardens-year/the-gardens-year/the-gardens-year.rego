# METADATA
# title: "The garden’s year"
# description: >-
#   Everyone knows what comes next, and nothing is forgotten from one year to
#   the next.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-gardens-year"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-gardens-year"
#     title: "The garden’s year"
#     comments: "file://./comments.md#the-gardens-year"
#     kind: "statement"
#     topic: "meetings"
#     terms:
#       - id: "board-documents"
#         label: "The General Meeting documents, sent on the 1st Monday"
#         type: "schedule"
#         value: {every: 1, unit: "month"}
#       - id: "general-meeting"
#         label: "The General Meeting, on the 2nd Monday"
#         type: "schedule"
#         value:
#           every: 1
#           unit: "month"
#           months:
#             - "march"
#             - "april"
#             - "may"
#             - "june"
#             - "july"
#             - "august"
#             - "september"
#             - "october"
#       - id: "meeting-notes"
#         label: "The General Meeting Notes, by the 15th"
#         type: "schedule"
#         value: {every: 1, unit: "month"}
#       - id: "hour-reminders"
#         label: "Volunteer and open hours reminders, on the 20th"
#         type: "schedule"
#         value: {every: 1, unit: "month"}
#       - id: "membership-meeting"
#         label: "The Membership Committee’s meeting, on the 3rd Tuesday"
#         type: "schedule"
#         value: {every: 1, unit: "month"}
#       - id: "executive-meeting"
#         label: "The Executive Body’s meeting, on the 4th Monday"
#         type: "schedule"
#         value: {every: 1, unit: "month"}
#       - id: "training"
#         label: "Membership training, on the 4th Tuesday"
#         type: "schedule"
#         value: {every: 1, unit: "month"}
#       - id: "newsletter"
#         label: "The Monthly Newsletter, on the 28th"
#         type: "schedule"
#         value: {every: 1, unit: "month"}
#       - id: "budget"
#         label: "Approving the annual budget"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["march"]}
#         agenda:
#           - id: "budget"
#             title: "The annual budget"
#             as: "motion"
#             about: "finances.fairgarden.org/policies/budget"
#             body: "membership"
#             from: "position:treasurer"
#             motion: "That the annual budget be adopted as presented."
#       - id: "renewals"
#         label: "Renewing memberships, and paying dues"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["march"]}
#         agenda:
#           - id: "renewals"
#             title: "Renewing memberships, and paying dues"
#             as: "discussion"
#             about: "membership.fairgarden.org/policies/dues-payment"
#             body: "membership"
#       - id: "hydrant"
#         label: "The hydrant permit"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["march"]}
#         agenda:
#           - id: "hydrant"
#             title: "Applying for the hydrant permit"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#       - id: "plant-order"
#         label: "The plant order"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["march"]}
#         agenda:
#           - id: "plant-order"
#             title: "The plant order"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#       - id: "spring-approvals"
#         label: "Approving the spring planting and spring projects,
#           and cleaning the shed"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["april"]}
#         agenda:
#           - id: "spring-planting"
#             title: "The spring planting"
#             as: "motion"
#             body: "membership"
#           - id: "spring-projects"
#             title: "The spring projects"
#             as: "motion"
#             body: "membership"
#             from: "committee:special-projects"
#           - id: "shed"
#             title: "Cleaning the shed"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#       - id: "spring-planting"
#         label: "The spring planting"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["may"]}
#         agenda:
#           - id: "planting"
#             title: "The spring planting"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#       - id: "quarterly-reports"
#         label: "The quarterly financial report"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["may", "august"]}
#         agenda:
#           - id: "report"
#             title: "The quarterly financial report"
#             as: "report"
#             about: "finances.fairgarden.org/policies/reports"
#             body: "membership"
#             from: "position:treasurer"
#       - id: "off-season-reports"
#         label: "The quarterly financial report, in the off-season"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["november", "february"]}
#         by: "the Executive Body"
#         agenda:
#           - id: "report"
#             title: "The quarterly financial report"
#             as: "report"
#             body: "executive"
#             from: "position:treasurer"
#             for: "membership"
#       - id: "summer"
#         label: "Approving the summer projects"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["june"]}
#         agenda:
#           - id: "summer-projects"
#             title: "The summer projects"
#             as: "motion"
#             body: "membership"
#             from: "committee:special-projects"
#       - id: "engagement"
#         label: "The membership engagement report"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["july"]}
#         agenda:
#           - id: "engagement"
#             title: "The membership engagement report"
#             as: "report"
#             body: "membership"
#             from: "committee:membership"
#       - id: "fall"
#         label: "Approving the fall planting and fall projects,
#           nominating the Executive Body, and confirming the potluck’s date"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["september"]}
#         agenda:
#           - id: "nominations"
#             title: "Nominations for the Executive Body"
#             as: "nominations"
#             about: "meetings.fairgarden.org/policies/nominations"
#             body: "membership"
#           - id: "fall-planting"
#             title: "The fall planting"
#             as: "motion"
#             body: "membership"
#           - id: "fall-projects"
#             title: "The fall projects"
#             as: "motion"
#             body: "membership"
#             from: "committee:special-projects"
#           - id: "potluck-date"
#             title: "The date of the annual member potluck"
#             as: "discussion"
#             body: "membership"
#             from: "committee:events"
#       - id: "elections"
#         label: "Electing the Executive Body, discussing next year’s budget,
#           the annual barbecue and group photo"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["october"]}
#         agenda:
#           - id: "election"
#             title: "The election of the Executive Body"
#             as: "election"
#             about: "meetings.fairgarden.org/policies/elections"
#             body: "membership"
#           - id: "next-budget"
#             title: "Next year’s budget"
#             as: "discussion"
#             body: "membership"
#             from: "position:treasurer"
#           - id: "barbecue"
#             title: "The annual barbecue"
#             as: "discussion"
#             body: "membership"
#             from: "committee:events"
#           - id: "photo"
#             title: "The annual group photo"
#             as: "discussion"
#             body: "membership"
#       - id: "winter-plants"
#         label: "Bringing plants in, getting compost,
#           and planning the holiday decorations"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["november"]}
#         agenda:
#           - id: "plants-in"
#             title: "Bringing plants in before the first frost"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#           - id: "compost"
#             title: "Getting compost for next season"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#           - id: "decorations"
#             title: "Planning the holiday decorations"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#       - id: "shed-roof"
#         label: "Cleaning the shed roof and gutters,
#           and dumping out the rain barrels"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["december"]}
#         agenda:
#           - id: "roof"
#             title: "Cleaning the shed roof and gutters"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#           - id: "barrels"
#             title: "Dumping out the rain barrels"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#       - id: "leaves"
#         label: "Raking the leaves out of all beds"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["january"]}
#         agenda:
#           - id: "leaves"
#             title: "Raking the leaves out of all beds"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
#       - id: "grapevines"
#         label: "Trimming back the grapevines"
#         type: "schedule"
#         value: {every: 1, unit: "year", months: ["february"]}
#         agenda:
#           - id: "grapevines"
#             title: "Trimming back the grapevines"
#             as: "task"
#             body: "membership"
#             to: "committee:operations-and-maintenance"
package handbook["11th.garden"].policies["the-gardens-year"] # regal ignore:file-length

import rego.v1

# METADATA
# title: "The garden’s year"
# description: >-
#   Monthly:
#
#   - On the 1st Monday, the Manhattan Land Trust’s board meets,
#   and the General Meeting documents are sent: every month.
#
#   - On the 2nd Monday, the General Meeting, for all official voting,
#   introducing and voting on new members, and hearing from the public:
#   every month from March to October.
#
#   - By the 15th, the deadline for notes, the General Meeting Notes,
#   which include a proposed agenda and the upcoming work days,
#   are posted in the garden, asking members to sign up for 2 hours of opening:
#   every month.
#
#   - On the 20th, volunteer and open hours reminders go to those not yet at the
#   requirement: every month.
#
#   - On the 3rd Tuesday, the Membership Committee meets: every month.
#
#   - On the 4th Monday, the Executive Body meets,
#   to get last-minute additions added to the agenda,
#   and the topics to bring to the land trust’s board meeting: every month.
#
#   - On the 4th Tuesday, membership training: every month.
#
#   - On the 28th, the deadline for the agenda, roughly 2 weeks before the next
#   General Meeting, the Monthly Newsletter, with the new Sprouts and Saplings;
#   items are added to the agenda before then, and the next meeting’s agenda is
#   posted in the garden: every month.
#
#
#   Yearly:
#
#   - Approving the annual budget: every year in March.
#
#   - Renewing memberships and paying dues: every year in March.
#
#   - The hydrant permit: every year in March.
#
#   - The plant order: every year in March.
#
#   - Approving the spring planting, cleaning the shed,
#   and approving the spring projects: every year in April.
#   The spring planting: every year in May.
#
#   - The quarterly financial report: every year in May and August;
#   and in the off-season, handled by the Executive Body:
#   every year in February and November.
#
#   - Approving the summer projects: every year in June.
#
#   - The membership engagement report: every year in July.
#
#   - Approving the fall planting, nominating Executive Body members,
#   approving the fall projects, and confirming the date of the annual member
#   potluck: every year in September.
#
#   - Electing the Executive Body, discussing next year’s budget,
#   the annual barbecue, and the annual group photo: every year in October.
#
#   - In the off-season, bringing plants in before the first frost,
#   getting compost for next season, and planning the holiday decorations:
#   every year in November.
#
#   - In the off-season, cleaning the shed roof and gutters,
#   and dumping out the rain barrels: every year in December.
#
#   - In the off-season, raking the leaves out of all beds:
#   every year in January.
#
#   - In the off-season, trimming back the grapevines: every year in February.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   terms:
#     - "board-documents"
#     - "general-meeting"
#     - "meeting-notes"
#     - "hour-reminders"
#     - "membership-meeting"
#     - "executive-meeting"
#     - "training"
#     - "newsletter"
#     - "budget"
#     - "renewals"
#     - "hydrant"
#     - "plant-order"
#     - "spring-approvals"
#     - "spring-planting"
#     - "quarterly-reports"
#     - "off-season-reports"
#     - "summer"
#     - "engagement"
#     - "fall"
#     - "elections"
#     - "winter-plants"
#     - "shed-roof"
#     - "leaves"
#     - "grapevines"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Monthly:
#
#   - On the 1st Monday, the Manhattan Land Trust’s board meets,
#   and the General Meeting documents are sent: every month.
#
#   - On the 2nd Monday, the General Meeting, for all official voting,
#   introducing and voting on new members, and hearing from the public:
#   every month from March to October.
#
#   - By the 15th, the deadline for notes, the General Meeting Notes,
#   which include a proposed agenda and the upcoming work days,
#   are posted in the garden, asking members to sign up for 2 hours of opening:
#   every month.
#
#   - On the 20th, volunteer and open hours reminders go to those not yet at the
#   requirement: every month.
#
#   - On the 3rd Tuesday, the Membership Committee meets: every month.
#
#   - On the 4th Monday, the Executive Body meets,
#   to get last-minute additions added to the agenda,
#   and the topics to bring to the land trust’s board meeting: every month.
#
#   - On the 4th Tuesday, membership training: every month.
#
#   - On the 28th, the deadline for the agenda, roughly 2 weeks before the next
#   General Meeting, the Monthly Newsletter, with the new Sprouts and Saplings;
#   items are added to the agenda before then, and the next meeting’s agenda is
#   posted in the garden: every month.
#
#
#   Yearly:
#
#   - Approving the annual budget: every year in March.
#
#   - Renewing memberships and paying dues: every year in March.
#
#   - The hydrant permit: every year in March.
#
#   - The plant order: every year in March.
#
#   - Approving the spring planting, cleaning the shed,
#   and approving the spring projects: every year in April.
#   The spring planting: every year in May.
#
#   - The quarterly financial report: every year in May and August;
#   and in the off-season, handled by the Executive Body:
#   every year in February and November.
#
#   - Approving the summer projects: every year in June.
#
#   - The membership engagement report: every year in July.
#
#   - Approving the fall planting, nominating Executive Body members,
#   approving the fall projects, and confirming the date of the annual member
#   potluck: every year in September.
#
#   - Electing the Executive Body, discussing next year’s budget,
#   the annual barbecue, and the annual group photo: every year in October.
#
#   - In the off-season, bringing plants in before the first frost,
#   getting compost for next season, and planning the holiday decorations:
#   every year in November.
#
#   - In the off-season, cleaning the shed roof and gutters,
#   and dumping out the rain barrels: every year in December.
#
#   - In the off-season, raking the leaves out of all beds:
#   every year in January.
#
#   - In the off-season, trimming back the grapevines: every year in February.
statement := said.description if said := rego.metadata.rule()

# What it settles.
# METADATA
# custom:
#   terms:
#     "board-documents": {every: 1, unit: "month"}
#     "general-meeting":
#       every: 1
#       unit: "month"
#       months:
#         - "march"
#         - "april"
#         - "may"
#         - "june"
#         - "july"
#         - "august"
#         - "september"
#         - "october"
#     "meeting-notes": {every: 1, unit: "month"}
#     "hour-reminders": {every: 1, unit: "month"}
#     "membership-meeting": {every: 1, unit: "month"}
#     "executive-meeting": {every: 1, unit: "month"}
#     training: {every: 1, unit: "month"}
#     newsletter: {every: 1, unit: "month"}
#     budget: {every: 1, unit: "year", months: ["march"]}
#     renewals: {every: 1, unit: "year", months: ["march"]}
#     hydrant: {every: 1, unit: "year", months: ["march"]}
#     "plant-order": {every: 1, unit: "year", months: ["march"]}
#     "spring-approvals": {every: 1, unit: "year", months: ["april"]}
#     "spring-planting": {every: 1, unit: "year", months: ["may"]}
#     "quarterly-reports": {every: 1, unit: "year", months: ["may", "august"]}
#     "off-season-reports":
#       every: 1
#       unit: "year"
#       months: ["november", "february"]
#     summer: {every: 1, unit: "year", months: ["june"]}
#     engagement: {every: 1, unit: "year", months: ["july"]}
#     fall: {every: 1, unit: "year", months: ["september"]}
#     elections: {every: 1, unit: "year", months: ["october"]}
#     "winter-plants": {every: 1, unit: "year", months: ["november"]}
#     "shed-roof": {every: 1, unit: "year", months: ["december"]}
#     leaves: {every: 1, unit: "year", months: ["january"]}
#     grapevines: {every: 1, unit: "year", months: ["february"]}
terms := said.custom.terms if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"off-season-reports": {
		"says": "Sees that the quarterly financial report, in the off-season is done",
		"outcome": "executive",
		"label": "the Executive Body",
		"authority": "executive",
	},
}

# What it puts before a meeting by itself:
# see org.fairgarden.meetings.policies["recurring-business"].
agenda := {
	"title": "The garden’s year",
	"lines": [
		{
			"routine": "budget",
			"id": "budget",
			"title": "The annual budget",
			"as": "motion",
			"body": "membership",
			"from": "position:treasurer",
			"about": "finances.fairgarden.org/policies/budget",
			"motion": "That the annual budget be adopted as presented.",
			"every": 1,
			"unit": "year",
			"months": ["march"],
		},
		{
			"routine": "renewals",
			"id": "renewals",
			"title": "Renewing memberships, and paying dues",
			"as": "discussion",
			"body": "membership",
			"about": "membership.fairgarden.org/policies/dues-payment",
			"every": 1,
			"unit": "year",
			"months": ["march"],
		},
		{
			"routine": "hydrant",
			"id": "hydrant",
			"title": "Applying for the hydrant permit",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["march"],
			"to": "committee:operations-and-maintenance",
			"standing": true,
		},
		{
			"routine": "plant-order",
			"id": "plant-order",
			"title": "The plant order",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["march"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "spring-approvals",
			"id": "spring-planting",
			"title": "The spring planting",
			"as": "motion",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["april"],
		},
		{
			"routine": "spring-approvals",
			"id": "spring-projects",
			"title": "The spring projects",
			"as": "motion",
			"body": "membership",
			"from": "committee:special-projects",
			"every": 1,
			"unit": "year",
			"months": ["april"],
		},
		{
			"routine": "spring-approvals",
			"id": "shed",
			"title": "Cleaning the shed",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["april"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "spring-planting",
			"id": "planting",
			"title": "The spring planting",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["may"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "quarterly-reports",
			"id": "report",
			"title": "The quarterly financial report",
			"as": "report",
			"body": "membership",
			"from": "position:treasurer",
			"about": "finances.fairgarden.org/policies/reports",
			"every": 1,
			"unit": "year",
			"months": ["may", "august"],
		},
		{
			"routine": "off-season-reports",
			"id": "report",
			"title": "The quarterly financial report",
			"as": "report",
			"body": "executive",
			"from": "position:treasurer",
			"for": "membership",
			"every": 1,
			"unit": "year",
			"months": ["november", "february"],
		},
		{
			"routine": "summer",
			"id": "summer-projects",
			"title": "The summer projects",
			"as": "motion",
			"body": "membership",
			"from": "committee:special-projects",
			"every": 1,
			"unit": "year",
			"months": ["june"],
		},
		{
			"routine": "engagement",
			"id": "engagement",
			"title": "The membership engagement report",
			"as": "report",
			"body": "membership",
			"from": "committee:membership",
			"every": 1,
			"unit": "year",
			"months": ["july"],
		},
		{
			"routine": "fall",
			"id": "nominations",
			"title": "Nominations for the Executive Body",
			"as": "nominations",
			"body": "membership",
			"about": "meetings.fairgarden.org/policies/nominations",
			"every": 1,
			"unit": "year",
			"months": ["september"],
		},
		{
			"routine": "fall",
			"id": "fall-planting",
			"title": "The fall planting",
			"as": "motion",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["september"],
		},
		{
			"routine": "fall",
			"id": "fall-projects",
			"title": "The fall projects",
			"as": "motion",
			"body": "membership",
			"from": "committee:special-projects",
			"every": 1,
			"unit": "year",
			"months": ["september"],
		},
		{
			"routine": "fall",
			"id": "potluck-date",
			"title": "The date of the annual member potluck",
			"as": "discussion",
			"body": "membership",
			"from": "committee:events",
			"every": 1,
			"unit": "year",
			"months": ["september"],
		},
		{
			"routine": "elections",
			"id": "election",
			"title": "The election of the Executive Body",
			"as": "election",
			"body": "membership",
			"about": "meetings.fairgarden.org/policies/elections",
			"every": 1,
			"unit": "year",
			"months": ["october"],
		},
		{
			"routine": "elections",
			"id": "next-budget",
			"title": "Next year’s budget",
			"as": "discussion",
			"body": "membership",
			"from": "position:treasurer",
			"every": 1,
			"unit": "year",
			"months": ["october"],
		},
		{
			"routine": "elections",
			"id": "barbecue",
			"title": "The annual barbecue",
			"as": "discussion",
			"body": "membership",
			"from": "committee:events",
			"every": 1,
			"unit": "year",
			"months": ["october"],
		},
		{
			"routine": "elections",
			"id": "photo",
			"title": "The annual group photo",
			"as": "discussion",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["october"],
		},
		{
			"routine": "winter-plants",
			"id": "plants-in",
			"title": "Bringing plants in before the first frost",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["november"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "winter-plants",
			"id": "compost",
			"title": "Getting compost for next season",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["november"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "winter-plants",
			"id": "decorations",
			"title": "Planning the holiday decorations",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["november"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "shed-roof",
			"id": "roof",
			"title": "Cleaning the shed roof and gutters",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["december"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "shed-roof",
			"id": "barrels",
			"title": "Dumping out the rain barrels",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["december"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "leaves",
			"id": "leaves",
			"title": "Raking the leaves out of all beds",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["january"],
			"to": "committee:operations-and-maintenance",
		},
		{
			"routine": "grapevines",
			"id": "grapevines",
			"title": "Trimming back the grapevines",
			"as": "task",
			"body": "membership",
			"every": 1,
			"unit": "year",
			"months": ["february"],
			"to": "committee:operations-and-maintenance",
		},
	],
}
