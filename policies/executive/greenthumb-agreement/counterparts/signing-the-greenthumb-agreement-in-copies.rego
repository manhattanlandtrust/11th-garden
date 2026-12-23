# METADATA
# title: "Signing the GreenThumb agreement in copies"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#signing-the-greenthumb-agreement-in-copies"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "signing-the-greenthumb-agreement-in-copies"
#     title: "Signing the GreenThumb agreement in copies"
#     comments: "file://./comments.md#signing-the-greenthumb-agreement-in-copies"
#     kind: "statement"
#     topic: "other"
package handbook["11th.garden"].policies["signing-the-greenthumb-agreement-in-copies"]

import rego.v1

# METADATA
# title: "Signing the GreenThumb agreement in copies"
# description: >-
#   The agreement can be signed in several copies,
#   which together are one agreement; a copy sent by fax
#   or electronically counts as an original.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "other"
#   clause_of:
#     "procedure.fairgarden.org/policies/partnership-agreement":
#       - "signing-the-greenthumb-agreement-in-copies"
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   The agreement can be signed in several copies,
#   which together are one agreement; a copy sent by fax
#   or electronically counts as an original.
statement := said.description if said := rego.metadata.rule()

# It settles nothing a program could read by itself: only its words.
terms := {}
