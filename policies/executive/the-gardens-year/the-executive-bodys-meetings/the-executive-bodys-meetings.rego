# METADATA
# title: "The Executive Body’s meetings"
# description: >-
#   Everybody on it knows when to come, and what the members need from it is
#   on time.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-executive-bodys-meetings"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-executive-bodys-meetings"
#     title: "The Executive Body’s meetings"
#     comments: "file://./comments.md#the-executive-bodys-meetings"
#     kind: "statement"
#     topic: "meetings"
#     terms:
#       - id: "often"
#         label: "How often it meets"
#         type: "choice"
#         value: "monthly"
#         choices: [{id: "monthly", label: "every month"}]
#       - id: "week"
#         label: "In which week of the month"
#         type: "choice"
#         value: "fourth"
#         choices: [{id: "fourth", label: "fourth"}]
#       - id: "day"
#         label: "On which day of the week"
#         type: "choice"
#         value: "monday"
#         choices: [{id: "monday", label: "Monday"}]
#     standard: "meetings.fairgarden.org/policies/executive-meetings"
package handbook["11th.garden"].policies["the-executive-bodys-meetings"]

import rego.v1

# METADATA
# title: "The Executive Body’s meetings"
# description: >-
#   The Executive Body meets on the fourth Monday of every month.
#   It chooses the day itself, and can change it.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "meetings"
#   terms:
#     - "often"
#     - "week"
#     - "day"
#   standard: "meetings.fairgarden.org/policies/executive-meetings"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Executive Body meets on the fourth Monday of every month.
#   It chooses the day itself, and can change it.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# How often it meets
	"often": "monthly",
	# In which week of the month
	"week": "fourth",
	# On which day of the week
	"day": "monday",
}
