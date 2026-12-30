# METADATA
# title: "Membership Committee"
# custom:
#   committee:
#     id: "membership"
#     name: "Membership Committee"
#     purpose: "Welcomes, trains and keeps track of members,
#       from a visitor’s first meeting to full membership."
#     handles:
#       - "Contacts everyone who asks to join, and assigns each Sprout
#           a sponsor"
#       - "Runs membership training"
#       - "Keeps the membership list, the newsletter
#           and the agenda items members send"
#       - "Coordinates open hours, and lost keys and resignations"
#     head: "membership-head"
#     meets: {often: "monthly", week: "third", day: "tuesday"}
#     setIn: "bylaws/executive-body/committees"
package handbook["11th.garden"].committees.membership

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
meets := record.meets
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"contacts-everyone-who-asks-to-join": {
		"says": "Contacts everyone who asks to join",
		"outcome": "membership",
		"label": "the Membership Committee",
		"authority": "committee:membership",
	},
	"assigns-each-sprout-a-sponsor": {
		"says": "Assigns each Sprout a sponsor",
		"outcome": "membership",
		"label": "the Membership Committee",
		"authority": "committee:membership",
	},
	"runs-membership-training": {
		"says": "Runs membership training",
		"outcome": "membership",
		"label": "the Membership Committee",
		"authority": "committee:membership",
	},
	"keeps-the-membership-list": {
		"says": "Keeps the membership list",
		"outcome": "membership",
		"label": "the Membership Committee",
		"authority": "committee:membership",
	},
	"the-newsletter-and-the-agenda-items-members-send": {
		"says": "The newsletter and the agenda items members send",
		"outcome": "membership",
		"label": "the Membership Committee",
		"authority": "committee:membership",
	},
	"coordinates-open-hours": {
		"says": "Coordinates open hours",
		"outcome": "membership",
		"label": "the Membership Committee",
		"authority": "committee:membership",
	},
	"lost-keys-and-resignations": {
		"says": "Lost keys and resignations",
		"outcome": "membership",
		"label": "the Membership Committee",
		"authority": "committee:membership",
	},
	"membership-chair": {
		"says": "Chairs the meetings of the Membership Committee",
		"outcome": "membership-head",
		"label": "the Head of the Membership Committee",
		"authority": "position:membership-head",
	},
	"membership-minutes": {
		"says": "Keeps the minutes and records of the Membership Committee",
		"outcome": "membership-head",
		"label": "the Head of the Membership Committee",
		"authority": "position:membership-head",
	},
}
