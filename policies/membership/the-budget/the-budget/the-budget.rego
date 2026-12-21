# METADATA
# title: "The budget for 2026–27"
# description: >-
#   The members agree, before the season, what the garden expects to spend over
#   the year, and on what.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-budget-for-202627"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-budget"
#     title: "The budget for 2026–27"
#     comments: "file://./comments.md#the-budget-for-202627"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "fiscal-year"
#         label: "The fiscal year it is for"
#         type: "fiscal-year"
#         value: "2026-05-01"
#       - id: "electricity"
#         label: "Electricity"
#         type: "budget-line"
#         value: 450
#         flow: "expense"
#         reason: "Spread evenly throughout the year."
#       - id: "supplies"
#         label: "Supplies"
#         type: "budget-line"
#         value: 250
#         flow: "expense"
#         reason: "In May and July."
#       - id: "plants"
#         label: "Plants"
#         type: "budget-line"
#         value: 200
#         flow: "expense"
#         reason: "In May."
#       - id: "mlt-dues"
#         label: "MLT Dues"
#         type: "budget-line"
#         value: 225
#         flow: "expense"
#         reason: "In May."
#       - id: "exterminator"
#         label: "Exterminator"
#         type: "budget-line"
#         value: 450
#         flow: "expense"
#         reason: "Three visits throughout the year."
#       - id: "music-events"
#         label: "Music Events"
#         type: "budget-line"
#         value: 300
#         flow: "expense"
#         reason: "Throughout the year, pending approved plans."
#       - id: "construction"
#         label: "Construction"
#         type: "budget-line"
#         value: 400
#         flow: "expense"
#         reason: "Throughout the year, pending approved plans."
#       - id: "beautification"
#         label: "Beautification"
#         type: "budget-line"
#         value: 200
#         flow: "expense"
#         reason: "Throughout the year, pending approved plans."
package handbook["11th.garden"].policies["the-budget"]

import rego.v1

# METADATA
# title: "The budget for 2026–27"
# description: >-
#   The members adopt this budget, the final 2026 budgeted expenditures,
#   for the fiscal year from May 1, 2026 to April 30, 2027.
#
#
#   It expects to spend:
#
#   - Electricity: $450. Spread evenly throughout the year.
#
#   - Supplies: $250. In May and July.
#
#   - Plants: $200. In May.
#
#   - MLT Dues: $225. In May.
#
#   - Exterminator: $450. Three visits throughout the year.
#
#   - Music Events: $300. Throughout the year, pending approved plans.
#
#   - Construction: $400. Throughout the year, pending approved plans.
#
#   - Beautification: $200. Throughout the year, pending approved plans.
#
#
#   In all, $2,475 of expenditures, to be approved:
#   more than the $2,350 the draft budget proposed at the March 9th meeting,
#   to accommodate additional garden plans. What is budgeted for music events,
#   construction and beautification is spent only on plans the members approve.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "fiscal-year"
#     - "electricity"
#     - "supplies"
#     - "plants"
#     - "mlt-dues"
#     - "exterminator"
#     - "music-events"
#     - "construction"
#     - "beautification"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The members adopt this budget, the final 2026 budgeted expenditures,
#   for the fiscal year from May 1, 2026 to April 30, 2027.
#
#
#   It expects to spend:
#
#   - Electricity: $450. Spread evenly throughout the year.
#
#   - Supplies: $250. In May and July.
#
#   - Plants: $200. In May.
#
#   - MLT Dues: $225. In May.
#
#   - Exterminator: $450. Three visits throughout the year.
#
#   - Music Events: $300. Throughout the year, pending approved plans.
#
#   - Construction: $400. Throughout the year, pending approved plans.
#
#   - Beautification: $200. Throughout the year, pending approved plans.
#
#
#   In all, $2,475 of expenditures, to be approved:
#   more than the $2,350 the draft budget proposed at the March 9th meeting,
#   to accommodate additional garden plans. What is budgeted for music events,
#   construction and beautification is spent only on plans the members approve.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# The fiscal year it is for
	"fiscal-year": {"starts": "2026-05-01", "ends": "2027-04-30"},
	# Electricity
	"electricity": {"amount": 450, "flow": "expense", "reason": "Spread evenly throughout the year."},
	# Supplies
	"supplies": {"amount": 250, "flow": "expense", "reason": "In May and July."},
	# Plants
	"plants": {"amount": 200, "flow": "expense", "reason": "In May."},
	# MLT Dues
	"mlt-dues": {"amount": 225, "flow": "expense", "reason": "In May."},
	# Exterminator
	"exterminator": {"amount": 450, "flow": "expense", "reason": "Three visits throughout the year."},
	# Music Events
	"music-events": {"amount": 300, "flow": "expense", "reason": "Throughout the year, pending approved plans."},
	# Construction
	"construction": {"amount": 400, "flow": "expense", "reason": "Throughout the year, pending approved plans."},
	# Beautification
	"beautification": {"amount": 200, "flow": "expense", "reason": "Throughout the year, pending approved plans."},
}
