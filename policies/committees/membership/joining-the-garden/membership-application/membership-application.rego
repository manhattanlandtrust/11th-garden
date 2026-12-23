# METADATA
# title: "The membership application"
# description: >-
#   Helps match everyone who asks to join with a sponsor and a committee,
#   and tells them what membership asks of them.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-membership-application"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "membership-application"
#     title: "The membership application"
#     comments: "file://./comments.md#the-membership-application"
#     kind: "statement"
#     topic: "membership"
#     terms:
#       - id: "phone"
#         label: "Phone Number"
#         type: "question"
#         value: "phone"
#         optional: true
#       - id: "address"
#         label: "Address"
#         type: "question"
#         value: "address"
#         optional: true
#         help: "Living near the garden is not a requirement of membership."
#       - id: "referred-by"
#         label: "Did someone refer you to this form?"
#         type: "question"
#         value: "line"
#         optional: true
#       - id: "garden-before"
#         label: "Have you ever been involved in a garden before? If so, how?"
#         type: "question"
#         value: "paragraph"
#       - id: "community"
#         label: "What does “community” mean to you?"
#         type: "question"
#         value: "paragraph"
#       - id: "why-join"
#         label: "Why do you want to be a garden member?"
#         type: "question"
#         value: "paragraph"
#       - id: "gardener"
#         label: "Would you consider yourself a gardener?"
#         type: "question"
#         value: "one"
#         help: "You’d be interested in helping maintain the greenery"
#         options:
#           - {id: "yes", label: "Yes"}
#           - {id: "no", label: "No"}
#           - {id: "maybe", label: "Maybe"}
#       - id: "carpenter"
#         label: "Would you consider yourself a carpenter?"
#         type: "question"
#         value: "one"
#         help: "You’d be interested in helping construct things in the garden"
#         options:
#           - {id: "yes", label: "Yes"}
#           - {id: "no", label: "No"}
#           - {id: "maybe", label: "Maybe"}
#       - id: "organizes-events"
#         label: "Are you interested in helping the garden organize events?"
#         type: "question"
#         value: "one"
#         help: "You’d be interested in planning, supervising, preparing,
#           and advertising for events"
#         options:
#           - {id: "yes", label: "Yes"}
#           - {id: "no", label: "No"}
#           - {id: "maybe", label: "Maybe"}
#       - id: "grows-membership"
#         label: "Are you interested in helping the garden membership grow?"
#         type: "question"
#         value: "one"
#         help: "You’d be interested in recruiting, mentoring,
#           and tracking the progress of members."
#         options:
#           - {id: "yes", label: "Yes"}
#           - {id: "no", label: "No"}
#           - {id: "maybe", label: "Maybe"}
#       - id: "most-interested"
#         label: "Between the four, which do you think you’d be most
#           interested in?"
#         type: "question"
#         value: "one"
#         options:
#           - {id: "gardening", label: "Gardening"}
#           - {id: "construction", label: "Construction"}
#           - {id: "events", label: "Events"}
#           - {id: "membership", label: "Membership"}
#           - {id: "im-not-sure", label: "I’m not sure"}
#       - id: "skills"
#         label: "Do you have any of these additional skills?"
#         type: "question"
#         value: "several"
#         optional: true
#         options:
#           - id: "office-work-spreadsheets-documents-etc"
#             label: "Office work (spreadsheets, documents, etc)"
#           - id: "accounting-or-budgeting"
#             label: "Accounting or Budgeting"
#           - id: "community-outreach"
#             label: "Community Outreach"
#           - id: "grant-writing"
#             label: "Grant Writing"
#           - id: "city-coordination"
#             label: "City Coordination"
#           - id: "creative-work-posters-design-etc"
#             label: "Creative Work (posters, design, etc)"
#       - id: "other-skills"
#         label: "Do you have any other relevant skills you’d like to share?"
#         type: "question"
#         value: "paragraph"
#         optional: true
#       - id: "knows-members"
#         label: "Do you already know any members?"
#         type: "question"
#         value: "line"
#         optional: true
#         help: "If not, you’ll meet many members at your first meeting!"
#       - id: "attends-meetings"
#         label: "I understand that attending our monthly meeting every second
#           Monday night is a requirement of membership"
#         type: "question"
#         value: "agree"
#       - id: "opens-the-garden"
#         label: "I understand that scheduling time to open the garden is a
#           requirement of membership"
#         type: "question"
#         value: "agree"
#         help: "We are open: Tue&Thur 5:30-8pm and Sun 12-6pm.
#           We could be open an additional time if you can commit to opening
#           during that time every week."
#       - id: "no-personal-events"
#         label: "I understand that personal events are generally not allowed,
#           and that alcohol or late night access to the garden is
#           never allowed"
#         type: "question"
#         value: "agree"
package handbook["11th.garden"].policies["membership-application"] # regal ignore:file-length

import rego.v1

# METADATA
# title: "The membership application"
# description: >-
#   Being a member requires a commitment to volunteer work
#   and attendance at a monthly meeting.
#
#   - Phone Number (can be left empty)
#
#   - Address (can be left empty). Living near the garden is not a requirement
#   of membership.
#
#   - Did someone refer you to this form? (can be left empty)
#
#
#   Membership Placement
#
#
#   Information that helps us match you with a sponsor and committee.
#   It is alright to say no to any of these.
#
#   - Have you ever been involved in a garden before? If so, how?
#
#   - What does “community” mean to you?
#
#   - Why do you want to be a garden member?
#
#   - Would you consider yourself a gardener? (Yes, No,
#   or Maybe) You’d be interested in helping maintain the greenery
#
#   - Would you consider yourself a carpenter? (Yes, No,
#   or Maybe) You’d be interested in helping construct things in the garden
#
#   - Are you interested in helping the garden organize events?
#   (Yes, No, or Maybe) You’d be interested in planning, supervising, preparing,
#   and advertising for events
#
#   - Are you interested in helping the garden membership grow?
#   (Yes, No, or Maybe) You’d be interested in recruiting, mentoring,
#   and tracking the progress of members.
#
#   - Between the four, which do you think you’d be most interested in?
#   (Gardening, Construction, Events, Membership, or I’m not sure)
#
#   - Do you have any of these additional skills?
#   (any of Office work (spreadsheets, documents, etc); Accounting or Budgeting;
#   Community Outreach; Grant Writing; City Coordination;
#   Creative Work (posters, design, etc); can be left empty)
#
#   - Do you have any other relevant skills you’d like to share?
#   (can be left empty)
#
#   - Do you already know any members? (can be left empty) If not,
#   you’ll meet many members at your first meeting!
#
#
#   Understanding Stewardship
#
#   - I understand that attending our monthly meeting every second Monday night
#   is a requirement of membership (has to be agreed to)
#
#   - I understand that scheduling time to open the garden is a requirement of
#   membership (has to be agreed to). We are open:
#   Tue&Thur 5:30-8pm and Sun 12-6pm. We could be open an additional time
#   if you can commit to opening during that time every week.
#
#
#   If unable to commit to meetings and opening:
#   We always welcome Friends of the Garden to help during planting
#   and work days that we post on our calendar, and sign up for our newsletter.
#
#
#   Membership means stewardship, which comes with responsibilities
#   and we all depend on each other to maintain our space.
#
#   - I understand that personal events are generally not allowed,
#   and that alcohol or late night access to the garden is never allowed (has to
#   be agreed to)
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   terms:
#     - "phone"
#     - "address"
#     - "referred-by"
#     - "garden-before"
#     - "community"
#     - "why-join"
#     - "gardener"
#     - "carpenter"
#     - "organizes-events"
#     - "grows-membership"
#     - "most-interested"
#     - "skills"
#     - "other-skills"
#     - "knows-members"
#     - "attends-meetings"
#     - "opens-the-garden"
#     - "no-personal-events"
#   standard: "membership.fairgarden.org/policies/application"
decision := {"statement": statement, "terms": terms, "form": form, "unanswered": unanswered}

# What it says, in words.
# METADATA
# description: >-
#   Being a member requires a commitment to volunteer work
#   and attendance at a monthly meeting.
#
#   - Phone Number (can be left empty)
#
#   - Address (can be left empty). Living near the garden is not a requirement
#   of membership.
#
#   - Did someone refer you to this form? (can be left empty)
#
#
#   Membership Placement
#
#
#   Information that helps us match you with a sponsor and committee.
#   It is alright to say no to any of these.
#
#   - Have you ever been involved in a garden before? If so, how?
#
#   - What does “community” mean to you?
#
#   - Why do you want to be a garden member?
#
#   - Would you consider yourself a gardener? (Yes, No,
#   or Maybe) You’d be interested in helping maintain the greenery
#
#   - Would you consider yourself a carpenter? (Yes, No,
#   or Maybe) You’d be interested in helping construct things in the garden
#
#   - Are you interested in helping the garden organize events?
#   (Yes, No, or Maybe) You’d be interested in planning, supervising, preparing,
#   and advertising for events
#
#   - Are you interested in helping the garden membership grow?
#   (Yes, No, or Maybe) You’d be interested in recruiting, mentoring,
#   and tracking the progress of members.
#
#   - Between the four, which do you think you’d be most interested in?
#   (Gardening, Construction, Events, Membership, or I’m not sure)
#
#   - Do you have any of these additional skills?
#   (any of Office work (spreadsheets, documents, etc); Accounting or Budgeting;
#   Community Outreach; Grant Writing; City Coordination;
#   Creative Work (posters, design, etc); can be left empty)
#
#   - Do you have any other relevant skills you’d like to share?
#   (can be left empty)
#
#   - Do you already know any members? (can be left empty) If not,
#   you’ll meet many members at your first meeting!
#
#
#   Understanding Stewardship
#
#   - I understand that attending our monthly meeting every second Monday night
#   is a requirement of membership (has to be agreed to)
#
#   - I understand that scheduling time to open the garden is a requirement of
#   membership (has to be agreed to). We are open:
#   Tue&Thur 5:30-8pm and Sun 12-6pm. We could be open an additional time
#   if you can commit to opening during that time every week.
#
#
#   If unable to commit to meetings and opening:
#   We always welcome Friends of the Garden to help during planting
#   and work days that we post on our calendar, and sign up for our newsletter.
#
#
#   Membership means stewardship, which comes with responsibilities
#   and we all depend on each other to maintain our space.
#
#   - I understand that personal events are generally not allowed,
#   and that alcohol or late night access to the garden is never allowed (has to
#   be agreed to)
statement := said.description if said := rego.metadata.rule()

# What it settles.
# METADATA
# custom:
#   terms:
#     phone: {asks: "Phone Number", answer: "phone", required: false}
#     address:
#       asks: "Address"
#       answer: "address"
#       required: false
#       help: "Living near the garden is not a requirement of membership."
#     "referred-by":
#       asks: "Did someone refer you to this form?"
#       answer: "line"
#       required: false
#     "garden-before":
#       asks: "Have you ever been involved in a garden before? If so, how?"
#       answer: "paragraph"
#       required: true
#     community:
#       asks: "What does “community” mean to you?"
#       answer: "paragraph"
#       required: true
#     "why-join":
#       asks: "Why do you want to be a garden member?"
#       answer: "paragraph"
#       required: true
#     gardener:
#       asks: "Would you consider yourself a gardener?"
#       answer: "one"
#       required: true
#       help: "You’d be interested in helping maintain the greenery"
#       options:
#         - {id: "yes", label: "Yes"}
#         - {id: "no", label: "No"}
#         - {id: "maybe", label: "Maybe"}
#     carpenter:
#       asks: "Would you consider yourself a carpenter?"
#       answer: "one"
#       required: true
#       help: "You’d be interested in helping construct things in the garden"
#       options:
#         - {id: "yes", label: "Yes"}
#         - {id: "no", label: "No"}
#         - {id: "maybe", label: "Maybe"}
#     "organizes-events":
#       asks: "Are you interested in helping the garden organize events?"
#       answer: "one"
#       required: true
#       help: "You’d be interested in planning, supervising, preparing,
#         and advertising for events"
#       options:
#         - {id: "yes", label: "Yes"}
#         - {id: "no", label: "No"}
#         - {id: "maybe", label: "Maybe"}
#     "grows-membership":
#       asks: "Are you interested in helping the garden membership grow?"
#       answer: "one"
#       required: true
#       help: "You’d be interested in recruiting, mentoring,
#         and tracking the progress of members."
#       options:
#         - {id: "yes", label: "Yes"}
#         - {id: "no", label: "No"}
#         - {id: "maybe", label: "Maybe"}
#     "most-interested":
#       asks: "Between the four, which do you think you’d be most
#         interested in?"
#       answer: "one"
#       required: true
#       options:
#         - {id: "gardening", label: "Gardening"}
#         - {id: "construction", label: "Construction"}
#         - {id: "events", label: "Events"}
#         - {id: "membership", label: "Membership"}
#         - {id: "im-not-sure", label: "I’m not sure"}
#     skills:
#       asks: "Do you have any of these additional skills?"
#       answer: "several"
#       required: false
#       options:
#         - id: "office-work-spreadsheets-documents-etc"
#           label: "Office work (spreadsheets, documents, etc)"
#         - id: "accounting-or-budgeting"
#           label: "Accounting or Budgeting"
#         - id: "community-outreach"
#           label: "Community Outreach"
#         - id: "grant-writing"
#           label: "Grant Writing"
#         - id: "city-coordination"
#           label: "City Coordination"
#         - id: "creative-work-posters-design-etc"
#           label: "Creative Work (posters, design, etc)"
#     "other-skills":
#       asks: "Do you have any other relevant skills you’d like to share?"
#       answer: "paragraph"
#       required: false
#     "knows-members":
#       asks: "Do you already know any members?"
#       answer: "line"
#       required: false
#       help: "If not, you’ll meet many members at your first meeting!"
#     "attends-meetings":
#       asks: "I understand that attending our monthly meeting every second
#         Monday night is a requirement of membership"
#       answer: "agree"
#       required: true
#     "opens-the-garden":
#       asks: "I understand that scheduling time to open the garden is a
#         requirement of membership"
#       answer: "agree"
#       required: true
#       help: "We are open: Tue&Thur 5:30-8pm and Sun 12-6pm.
#         We could be open an additional time if you can commit to opening
#         during that time every week."
#     "no-personal-events":
#       asks: "I understand that personal events are generally not allowed,
#         and that alcohol or late night access to the garden is never allowed"
#       answer: "agree"
#       required: true
terms := said.custom.terms if said := rego.metadata.rule()

# The form, from the top of the page to its foot.
# METADATA
# custom:
#   form:
#     - words: "Being a member requires a commitment to volunteer work
#         and attendance at a monthly meeting."
#     - question: "phone"
#     - question: "address"
#     - question: "referred-by"
#     - heading: "Membership Placement"
#     - words: "Information that helps us match you with a sponsor
#         and committee. It is alright to say no to any of these."
#     - question: "garden-before"
#     - question: "community"
#     - question: "why-join"
#     - question: "gardener"
#     - question: "carpenter"
#     - question: "organizes-events"
#     - question: "grows-membership"
#     - question: "most-interested"
#     - question: "skills"
#     - question: "other-skills"
#     - question: "knows-members"
#     - heading: "Understanding Stewardship"
#     - question: "attends-meetings"
#     - question: "opens-the-garden"
#     - words: "If unable to commit to meetings and opening:
#         We always welcome Friends of the Garden to help during planting
#         and work days that we post on our calendar,
#         and sign up for our newsletter."
#     - words: "Membership means stewardship, which comes with responsibilities
#         and we all depend on each other to maintain our space."
#     - question: "no-personal-events"
form := said.custom.form if said := rego.metadata.rule()

# The questions that need an answer and have none, of those that are asked.
unanswered contains id if {
	some id, question in terms
	question.required
	is_asked(question)
	not id in answered
}

is_asked(question) if not question.when

is_asked(question) if input.facts[question.when.question] in question.when.is

# The questions that have one, each as it is answered.
answered contains id if {
	some id, question in terms
	is_answer(question, input.facts[id])
}

is_answer(question, said) if {
	question.answer in {"line", "paragraph", "phone", "address"}
	is_string(said)
	said != ""
}

is_answer(question, said) if {
	question.answer == "yes-no"
	said in {"yes", "no"}
}

is_answer(question, "yes") if question.answer == "agree"

is_answer(question, said) if {
	question.answer == "one"
	some option in question.options
	option.id == said
}

is_answer(question, said) if {
	question.answer == "several"
	some option in question.options
	option.id in said
}
