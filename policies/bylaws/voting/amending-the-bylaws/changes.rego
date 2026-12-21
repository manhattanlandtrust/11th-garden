# METADATA
# title: "What it takes to change the bylaws"
# custom:
#   changes:
#     noticeDays: 56
#     votes: {numerator: 3, denominator: 4, atLeast: true}
#     setIn: "bylaws/voting/amending-the-bylaws"
package handbook["11th.garden"].bylaws.changes

import rego.v1

# The changes, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.changes
}

notice_days := record.noticeDays
votes := record.votes
set_in := record.setIn
