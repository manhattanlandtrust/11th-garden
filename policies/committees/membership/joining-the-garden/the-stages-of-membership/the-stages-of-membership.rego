# METADATA
# title: "The stages of membership"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-stages-of-membership"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-stages-of-membership"
#     title: "The stages of membership"
#     comments: "file://./comments.md#the-stages-of-membership"
#     kind: "statement"
#     topic: "membership"
#     standard: "membership.fairgarden.org/policies/stages"
package handbook["11th.garden"].policies["the-stages-of-membership"]

import rego.v1

# METADATA
# title: "The stages of membership"
# description: >-
#   Someone joining grows through these stages, each with its goal:
#
#   1. Planting a New Seedling (goal: meet): a potential member, a Seedling,
#   comes to a monthly meeting. In summary: get the new Seed to come to our
#   monthly meeting.
#
#   2. A Sprouting Seedling (1 month, goal: train):
#   having come to a meeting, they sign up to volunteer, and are a Sprout.
#   In summary: attend the next membership training.
#
#   3. Certifying a Sprout (2 months, goal: volunteer):
#   once trained, a Certified Sprout. In summary:
#   volunteer 8 hours over the next 3 months of membership.
#
#   4. Watering a Sprout into a Sapling (3 months, goal: open):
#   voted a Sapling, a new member, with a key. In summary:
#   get the Sprout to attend membership training.
#
#   5. Growing a Sapling into a Tree (9 months, goal: vote):
#   voted a Tree, a full member, a year after becoming a Sprout.
#   In summary: keep volunteering, opening the garden, and attending meetings.
#
#   6. Maintaining a Tree (12 months, goal: renew).
#   In summary: keep a good membership status.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "membership"
#   standard: "membership.fairgarden.org/policies/stages"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Someone joining grows through these stages, each with its goal:
#
#   1. Planting a New Seedling (goal: meet): a potential member, a Seedling,
#   comes to a monthly meeting. In summary: get the new Seed to come to our
#   monthly meeting.
#
#   2. A Sprouting Seedling (1 month, goal: train):
#   having come to a meeting, they sign up to volunteer, and are a Sprout.
#   In summary: attend the next membership training.
#
#   3. Certifying a Sprout (2 months, goal: volunteer):
#   once trained, a Certified Sprout. In summary:
#   volunteer 8 hours over the next 3 months of membership.
#
#   4. Watering a Sprout into a Sapling (3 months, goal: open):
#   voted a Sapling, a new member, with a key. In summary:
#   get the Sprout to attend membership training.
#
#   5. Growing a Sapling into a Tree (9 months, goal: vote):
#   voted a Tree, a full member, a year after becoming a Sprout.
#   In summary: keep volunteering, opening the garden, and attending meetings.
#
#   6. Maintaining a Tree (12 months, goal: renew).
#   In summary: keep a good membership status.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
