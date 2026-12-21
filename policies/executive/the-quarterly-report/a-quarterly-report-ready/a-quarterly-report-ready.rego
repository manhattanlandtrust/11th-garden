# METADATA
# title: "A quarterly report ready for MLT"
# description: "Nothing goes to MLT that the bank does not bear out."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-quarterly-report-ready-for-mlt"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-quarterly-report-ready"
#     title: "A quarterly report ready for MLT"
#     comments: "file://./comments.md#a-quarterly-report-ready-for-mlt"
#     kind: "permission"
#     topic: "money"
#     subject: "A quarterly report"
#     verb: "is"
#     action: "ready to send"
#     facts:
#       - id: "balance-matches"
#         type: "yes-no"
#         label: "its ending balance matches the statement"
#         negative: "its ending balance differs"
#       - id: "money-missing"
#         type: "yes-no"
#         label: "money is missing from the bank account"
#         negative: "no money is missing from the account"
#       - id: "shortfall-noted"
#         type: "yes-no"
#         label: "the missing money is noted at its end"
#         negative: "nothing is noted"
#       - id: "transactions-valid"
#         type: "yes-no"
#         label: "every transaction is valid"
#         negative: "a transaction is not valid"
#       - id: "receipts-attached"
#         type: "yes-no"
#         label: "every expense has its receipt"
#         negative: "a receipt is missing"
#       - id: "checks-cleared"
#         type: "yes-no"
#         label: "every written check cleared and has its PDF"
#         negative: "a check has not cleared, or has no PDF"
#     requirements:
#       - id: "balances"
#         condition:
#           match: "all"
#           tests: [{fact: "balance-matches", is: true}]
#         reason: "Its ending balance matches the bank statement’s:
#           a difference means transactions are missing from Holdings,
#           to be found first."
#       - id: "missing-money"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "money-missing", is: false}
#             - {fact: "shortfall-noted", is: true}
#         reason: "Money missing from the bank account is noted at the end of
#           the report."
#       - id: "valid"
#         condition:
#           match: "all"
#           tests: [{fact: "transactions-valid", is: true}]
#         reason: "Every transaction is valid, even
#           when the balance is the same."
#       - id: "receipts"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "receipts-attached", is: true}
#             - {fact: "checks-cleared", is: true}
#         reason: "Every expense has its receipt,
#           and every written check has cleared and has its PDF."
#     standard: "finances.fairgarden.org/policies/report-checks"
package handbook["11th.garden"].policies["a-quarterly-report-ready"]

import rego.v1

# METADATA
# title: "A quarterly report ready for MLT"
# description: >-
#   A quarterly report is ready to send only if all of these are true:
#
#   (a) its ending balance matches the statement;
#
#   (b) at least one of these is true:
#         (i) no money is missing from the account;
#         (ii) the missing money is noted at its end;
#   (c) every transaction is valid;
#
#   (d) all of these are true:
#         (i) every expense has its receipt;
#         (ii) every written check cleared and has its PDF.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "balance-matches"
#     - "money-missing"
#     - "shortfall-noted"
#     - "transactions-valid"
#     - "receipts-attached"
#     - "checks-cleared"
#   standard: "finances.fairgarden.org/policies/report-checks"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# balance-matches: whether its ending balance matches the statement;
# true or false
# money-missing: whether money is missing from the bank account; true or false
# shortfall-noted: whether the missing money is noted at its end; true or false
# transactions-valid: whether every transaction is valid; true or false
# receipts-attached: whether every expense has its receipt; true or false
# checks-cleared: whether every written check cleared and has its PDF;
# true or false
told_fact("balance-matches") := input.facts["balance-matches"] if is_boolean(input.facts["balance-matches"])

told_fact("money-missing") := input.facts["money-missing"] if is_boolean(input.facts["money-missing"])

told_fact("shortfall-noted") := input.facts["shortfall-noted"] if is_boolean(input.facts["shortfall-noted"])

told_fact("transactions-valid") := input.facts["transactions-valid"] if is_boolean(input.facts["transactions-valid"])

told_fact("receipts-attached") := input.facts["receipts-attached"] if is_boolean(input.facts["receipts-attached"])

told_fact("checks-cleared") := input.facts["checks-cleared"] if is_boolean(input.facts["checks-cleared"])

fact_pairs contains [id, value] if {
	some id in [
		"balance-matches",
		"money-missing",
		"shortfall-noted",
		"transactions-valid",
		"receipts-attached",
		"checks-cleared",
	]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in [
		"balance-matches",
		"money-missing",
		"shortfall-noted",
		"transactions-valid",
		"receipts-attached",
		"checks-cleared",
	]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) its ending balance matches the statement
met contains "balances" if facts["balance-matches"] == true

# (b) at least one of these is true:
#       (i) no money is missing from the account;
#       (ii) the missing money is noted at its end
met contains "missing-money" if facts["money-missing"] == false

met contains "missing-money" if facts["shortfall-noted"] == true

# (c) every transaction is valid
met contains "valid" if facts["transactions-valid"] == true

# (d) all of these are true:
#       (i) every expense has its receipt;
#       (ii) every written check cleared and has its PDF
met contains "receipts" if {
	facts["receipts-attached"] == true
	facts["checks-cleared"] == true
}

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     balances: "Its ending balance matches the bank statement’s:
#       a difference means transactions are missing from Holdings,
#       to be found first."
#     "missing-money": "Money missing from the bank account is noted at the end
#       of the report."
#     valid: "Every transaction is valid, even when the balance is the same."
#     receipts: "Every expense has its receipt, and every written check has
#       cleared and has its PDF."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
