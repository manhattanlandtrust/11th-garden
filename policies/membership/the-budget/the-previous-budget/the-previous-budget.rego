# METADATA
# title: "The budget for 2025–26"
# description: >-
#   The budget before the newest, kept for the record of what the
#   garden planned.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-budget-for-202526"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-previous-budget"
#     title: "The budget for 2025–26"
#     comments: "file://./comments.md#the-budget-for-202526"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "fiscal-year"
#         label: "The fiscal year it was for"
#         type: "fiscal-year"
#         value: "2025-05-01"
#       - id: "dues"
#         label: "Dues"
#         type: "budget-line"
#         value: 900
#         flow: "income"
#         category: "Revenue"
#         reason: "Twelve active members at $75,
#           collected in March to retain their keys."
#       - id: "music-event-donations"
#         label: "Music Events"
#         type: "budget-line"
#         value: 600
#         flow: "income"
#         category: "Revenue"
#         reason: "Six events, May to October, with anticipated donations of
#           $100 each."
#       - id: "donations"
#         label: "Donations"
#         type: "budget-line"
#         value: 400
#         flow: "income"
#         category: "Revenue"
#         reason: "General donations during open hours,
#           and from other generous neighbors: $25 in April,
#           $50 a month May to August, $100 in September, $50 in October,
#           and $25 in November."
#       - id: "dues-to-mlt"
#         label: "Dues to Manhattan Land Trust"
#         type: "budget-line"
#         value: 100
#         flow: "expense"
#         category: "Non Discretionary"
#         reason: "In May; the commentary says $60,
#           due at the start of the season in March."
#       - id: "power"
#         label: "Power"
#         type: "budget-line"
#         value: 425
#         flow: "expense"
#         category: "Non Discretionary"
#         reason: "$30 a month in December, January and February;
#           $35 in March, April, May, October and November;
#           $40 a month June to September."
#       - id: "pest-control"
#         label: "Pest Control"
#         type: "budget-line"
#         value: 600
#         flow: "expense"
#         category: "Non Discretionary"
#         reason: "Four sessions at $150: April, June, August and October."
#       - id: "operations-and-maintenance"
#         label: "Operations & Maintenance"
#         type: "budget-line"
#         value: 350
#         flow: "expense"
#         category: "Discretionary"
#         reason: "$25 for each of the eight months of the open season,
#           March to October, and a $150 plant purchase in April."
#       - id: "special-projects"
#         label: "Special Projects"
#         type: "budget-line"
#         value: 400
#         flow: "expense"
#         category: "Discretionary"
#         reason: "The concrete project, approved with a $400 budget,
#           to be completed in June."
#       - id: "events"
#         label: "Events"
#         type: "budget-line"
#         value: 450
#         flow: "expense"
#         category: "Discretionary"
#         reason: "Six music events, May to October, at $75 each:
#           $50 for the permit and $25 for water;
#           food to be donated as available."
#       - id: "membership"
#         label: "Membership"
#         type: "budget-line"
#         value: 100
#         flow: "expense"
#         category: "Discretionary"
#         reason: "One large membership-boosting event in July."
package handbook["11th.garden"].policies["the-previous-budget"]

import rego.v1

# METADATA
# title: "The budget for 2025–26"
# description: >-
#   The members adopted this budget, the 2025 Garden Budget,
#   for the fiscal year from May 1, 2025 to April 30, 2026.
#
#
#   It expected to take in:
#
#   - Dues, for revenue: $900. Twelve active members at $75,
#   collected in March to retain their keys.
#
#   - Music Events, for revenue: $600. Six events, May to October,
#   with anticipated donations of $100 each.
#
#   - Donations, for revenue: $400. General donations during open hours,
#   and from other generous neighbors: $25 in April, $50 a month May to August,
#   $100 in September, $50 in October, and $25 in November.
#
#
#   It expected to spend, as non-discretionary expenses:
#
#   - Dues to Manhattan Land Trust, for non Discretionary: $100.
#   In May; the commentary says $60, due at the start of the season in March.
#
#   - Power, for non Discretionary: $425. $30 a month in December,
#   January and February; $35 in March, April, May, October and November;
#   $40 a month June to September.
#
#   - Pest Control, for non Discretionary: $600.
#   Four sessions at $150: April, June, August and October.
#
#
#   And as discretionary expenses:
#
#   - Operations & Maintenance, for discretionary: $350.
#   $25 for each of the eight months of the open season, March to October,
#   and a $150 plant purchase in April.
#
#   - Special Projects, for discretionary: $400.
#   The concrete project, approved with a $400 budget, to be completed in June.
#
#   - Events, for discretionary: $450. Six music events, May to October,
#   at $75 each: $50 for the permit and $25 for water;
#   food to be donated as available.
#
#   - Membership, for discretionary: $100. One large membership-boosting event
#   in July.
#
#
#   With $1,900 of revenue and $2,425 of expenses,
#   it expected a deficit of $525: from the $1,000 the garden had,
#   ending the year with $475. It also pre-approved electricity and operations
#   and maintenance expenses of $120 for January, February and March of 2026.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "fiscal-year"
#     - "dues"
#     - "music-event-donations"
#     - "donations"
#     - "dues-to-mlt"
#     - "power"
#     - "pest-control"
#     - "operations-and-maintenance"
#     - "special-projects"
#     - "events"
#     - "membership"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The members adopted this budget, the 2025 Garden Budget,
#   for the fiscal year from May 1, 2025 to April 30, 2026.
#
#
#   It expected to take in:
#
#   - Dues, for revenue: $900. Twelve active members at $75,
#   collected in March to retain their keys.
#
#   - Music Events, for revenue: $600. Six events, May to October,
#   with anticipated donations of $100 each.
#
#   - Donations, for revenue: $400. General donations during open hours,
#   and from other generous neighbors: $25 in April, $50 a month May to August,
#   $100 in September, $50 in October, and $25 in November.
#
#
#   It expected to spend, as non-discretionary expenses:
#
#   - Dues to Manhattan Land Trust, for non Discretionary: $100.
#   In May; the commentary says $60, due at the start of the season in March.
#
#   - Power, for non Discretionary: $425. $30 a month in December,
#   January and February; $35 in March, April, May, October and November;
#   $40 a month June to September.
#
#   - Pest Control, for non Discretionary: $600.
#   Four sessions at $150: April, June, August and October.
#
#
#   And as discretionary expenses:
#
#   - Operations & Maintenance, for discretionary: $350.
#   $25 for each of the eight months of the open season, March to October,
#   and a $150 plant purchase in April.
#
#   - Special Projects, for discretionary: $400.
#   The concrete project, approved with a $400 budget, to be completed in June.
#
#   - Events, for discretionary: $450. Six music events, May to October,
#   at $75 each: $50 for the permit and $25 for water;
#   food to be donated as available.
#
#   - Membership, for discretionary: $100. One large membership-boosting event
#   in July.
#
#
#   With $1,900 of revenue and $2,425 of expenses,
#   it expected a deficit of $525: from the $1,000 the garden had,
#   ending the year with $475. It also pre-approved electricity and operations
#   and maintenance expenses of $120 for January, February and March of 2026.
statement := said.description if said := rego.metadata.rule()

# What it settles.
# METADATA
# custom:
#   terms:
#     "fiscal-year": {starts: "2025-05-01", ends: "2026-04-30"}
#     dues:
#       amount: 900
#       flow: "income"
#       category: "Revenue"
#       reason: "Twelve active members at $75, collected in March to retain
#         their keys."
#     "music-event-donations":
#       amount: 600
#       flow: "income"
#       category: "Revenue"
#       reason: "Six events, May to October, with anticipated donations of
#         $100 each."
#     donations:
#       amount: 400
#       flow: "income"
#       category: "Revenue"
#       reason: "General donations during open hours,
#         and from other generous neighbors: $25 in April,
#         $50 a month May to August, $100 in September, $50 in October,
#         and $25 in November."
#     "dues-to-mlt":
#       amount: 100
#       flow: "expense"
#       category: "Non Discretionary"
#       reason: "In May; the commentary says $60,
#         due at the start of the season in March."
#     power:
#       amount: 425
#       flow: "expense"
#       category: "Non Discretionary"
#       reason: "$30 a month in December, January and February;
#         $35 in March, April, May, October and November;
#         $40 a month June to September."
#     "pest-control":
#       amount: 600
#       flow: "expense"
#       category: "Non Discretionary"
#       reason: "Four sessions at $150: April, June, August and October."
#     "operations-and-maintenance":
#       amount: 350
#       flow: "expense"
#       category: "Discretionary"
#       reason: "$25 for each of the eight months of the open season,
#         March to October, and a $150 plant purchase in April."
#     "special-projects":
#       amount: 400
#       flow: "expense"
#       category: "Discretionary"
#       reason: "The concrete project, approved with a $400 budget,
#         to be completed in June."
#     events:
#       amount: 450
#       flow: "expense"
#       category: "Discretionary"
#       reason: "Six music events, May to October, at $75 each:
#         $50 for the permit and $25 for water; food to be donated
#         as available."
#     membership:
#       amount: 100
#       flow: "expense"
#       category: "Discretionary"
#       reason: "One large membership-boosting event in July."
terms := said.custom.terms if said := rego.metadata.rule()
