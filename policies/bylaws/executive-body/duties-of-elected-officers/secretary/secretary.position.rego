# METADATA
# title: "Secretary"
# custom:
#   position:
#     id: "secretary"
#     title: "Secretary"
#     duties: "Posts the agenda before each meeting,
#       keeps the minutes of the general and executive body meetings
#       and posts them, sends the draft minutes less than a week after the
#       meeting and the meeting notice one week before it,
#       calls or texts members who need reminders about the meeting,
#       responds to emails and to Instagram messages,
#       posts on Instagram or Facebook, and holds the corporate seal."
#     chosen: "elected"
#     "on": ["officers", "executive"]
#     setIn: "bylaws/executive-body/duties-of-elected-officers/secretary"
package handbook["11th.garden"].positions.secretary

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
duties := record.duties
chosen := record.chosen
on := record.on
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"posts-the-agenda-before-each-meeting": {
		"says": "Posts the agenda before each meeting",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"keeps-the-minutes-of-the-general-and-executive-bod": {
		"says": "Keeps the minutes of the general and executive body meetings and posts them",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"sends-the-draft-minutes-less-than-a-week-after-the": {
		"says": "Sends the draft minutes less than a week after the meeting and the meeting notice one week before it",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"calls-or-texts-members-who-need-reminders-about-th": {
		"says": "Calls or texts members who need reminders about the meeting",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"responds-to-emails-and-to-instagram-messages": {
		"says": "Responds to emails and to Instagram messages",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"posts-on-instagram-or-facebook": {
		"says": "Posts on Instagram or Facebook",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"holds-the-corporate-seal": {
		"says": "Holds the corporate seal",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
}
