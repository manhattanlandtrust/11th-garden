# METADATA
# title: "Where the documents disagree with themselves, still to be settled"
# custom:
#   inconsistencies:
#     list:
#       - id: "absentee-ballots"
#         title: "Voting by absentee ballot"
#         question: "Are absentee ballots never accepted,
#           or accepted on an amendment to the by-laws?"
#         says: "Section 6.1 says no absentee or proxy votes shall be accepted.
#           Section 6.3 says those unable to attend the meeting
#           that votes on an amendment to the by-laws will be allowed to vote by
#           absentee ballot."
#         reading: "Who may vote accepts an absentee ballot on an amendment,
#           as Section 6.3 says, and on nothing else. It never accepts a proxy."
#         policies: ["who-may-vote", "amending-the-bylaws"]
#       - id: "when-the-garden-is-empty"
#         title: "When the garden has to be locked and empty"
#         question: "From Sunday to Thursday, is a member
#           who stays after 9 pm breaking a rule,
#           or only one who stays after 10 pm?"
#         says: "Item 26 of the Garden Rules (Section 7.1) has the garden locked
#           and empty by 9 pm from Sunday to Thursday,
#           and by 10 pm on Friday and Saturday.
#           The grievance procedure (Chapter 4 of the P&P) makes it a serious
#           issue to be in the garden, open, after 10 pm, on any day,
#           and names nothing for the hour before."
#         reading: "The garden’s hours have it locked at 9 pm from Sunday to
#           Thursday, as the Garden Rules say. How serious an offense is counts
#           it as a serious issue only after 10 pm,
#           as the grievance procedure says."
#         policies: ["the-gardens-hours", "how-serious-it-is"]
#       - id: "open-hours-a-month"
#         title: "Open hours a month"
#         question: "Does a full member do about four open hours a month,
#           or two?"
#         says: "Section 3.2 has full members share open hour duties of about
#           four hours a month. Item 28 of the Garden Rules (Section 7.1) has
#           members commit to 2 scheduled open hours a month from April to
#           October, and item 30 to 25 a year."
#         reading: "Open hours each month asks for two from April to October,
#           and open hours each year for 25, as the Garden Rules say."
#         policies: ["this-months-hours", "a-members-share"]
#       - id: "who-approves-a-project"
#         title: "Who approves a project"
#         question: "Is a project approved by the Special Projects Committee,
#           or by the members at a general meeting?"
#         says: "Item 14 of the Garden Rules (Section 7.1)
#           and Procedure 12.1 have Special Projects,
#           or the appropriate committee, approve a project.
#           The garden’s year (Policy 6.1) has approving the spring, summer,
#           and fall projects at the general meetings of April, June,
#           and September, and the budget (Policy 3.1) is spent on construction
#           only on plans the members approve."
#         reading: "A project needs the committee first.
#           The committee then brings it before the members, who vote on it."
#         policies: ["taking-on-a-project", "the-gardens-year", "the-budget"]
package handbook["11th.garden"].inconsistencies

import rego.v1

# The inconsistencies, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.inconsistencies
}

list := record.list
