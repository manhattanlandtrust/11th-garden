# METADATA
# title: "The duties of the Secretary"
# description: >-
#   Members know what happened at a meeting, hear of the next in time,
#   and the garden answers those who write to it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-duties-of-the-secretary"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-secretarys-duties"
#     title: "The duties of the Secretary"
#     comments: "file://./comments.md#the-duties-of-the-secretary"
#     kind: "statement"
#     topic: "records"
#     standard: "documents.fairgarden.org/policies/secretary-duties"
package handbook["11th.garden"].policies["the-secretarys-duties"]

import rego.v1

# METADATA
# title: "The duties of the Secretary"
# description: >-
#   The Secretary’s duties are:
#
#   - taking minutes during the general and executive committee meetings;
#
#   - sending draft minutes less than a week after the meeting;
#
#   - sending the meeting notice one week before the meeting;
#
#   - calling or texting members who need reminders about the meeting;
#
#   - responding to emails;
#
#   - responding to Instagram messages; and
#
#   - posting on Instagram or Facebook.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "records"
#   standard: "documents.fairgarden.org/policies/secretary-duties"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The Secretary’s duties are:
#
#   - taking minutes during the general and executive committee meetings;
#
#   - sending draft minutes less than a week after the meeting;
#
#   - sending the meeting notice one week before the meeting;
#
#   - calling or texting members who need reminders about the meeting;
#
#   - responding to emails;
#
#   - responding to Instagram messages; and
#
#   - posting on Instagram or Facebook.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
