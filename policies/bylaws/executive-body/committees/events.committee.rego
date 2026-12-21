# METADATA
# title: "Events Committee"
# custom:
#   committee:
#     id: "events"
#     name: "Events Committee"
#     purpose: "Approves, plans and promotes the garden’s events."
#     handles:
#       - "Approves events outside the normal running of the garden,
#           or of more than 5 invited guests"
#       - "Plans events, and their logistics on the day"
#       - "Hears complaints about noise or cleanup after an event"
#     head: "events-head"
#     setIn: "bylaws/executive-body/committees"
package handbook["11th.garden"].committees.events

import rego.v1

# The committee, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.committee
}

id := record.id
name := record.name
purpose := record.purpose
handles := record.handles
head := record.head
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"approves-events-outside-the-normal-running-of-the": {
		"says": "Approves events outside the normal running of the garden",
		"outcome": "events",
		"label": "the Events Committee",
		"authority": "committee:events",
	},
	"or-of-more-than-5-invited-guests": {
		"says": "Or of more than 5 invited guests",
		"outcome": "events",
		"label": "the Events Committee",
		"authority": "committee:events",
	},
	"plans-events": {
		"says": "Plans events",
		"outcome": "events",
		"label": "the Events Committee",
		"authority": "committee:events",
	},
	"their-logistics-on-the-day": {
		"says": "Their logistics on the day",
		"outcome": "events",
		"label": "the Events Committee",
		"authority": "committee:events",
	},
	"hears-complaints-about-noise-or-cleanup-after-an-e": {
		"says": "Hears complaints about noise or cleanup after an event",
		"outcome": "events",
		"label": "the Events Committee",
		"authority": "committee:events",
	},
	"events-chair": {
		"says": "Chairs the meetings of the Events Committee",
		"outcome": "events-head",
		"label": "the Head of the Events Committee",
		"authority": "position:events-head",
	},
	"events-minutes": {
		"says": "Keeps the minutes and records of the Events Committee",
		"outcome": "events-head",
		"label": "the Head of the Events Committee",
		"authority": "position:events-head",
	},
}
