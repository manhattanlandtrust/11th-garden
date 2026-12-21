# The examples of A quarterly report ready for MLT, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook["11th.garden"].tests["a-quarterly-report-ready_test"]

import data.handbook["11th.garden"].policies["a-quarterly-report-ready"] as policy
import data.org.fairgarden.finances.policies["report-checks"] as standard
import rego.v1

# Example: Every figure matching, every receipt there
# Its ending balance matches the statement, no money is missing from the
# account, nothing is noted, every transaction is valid,
# every expense has its receipt, and every written check cleared
# and has its PDF.
# The answer should be yes.

# METADATA
# title: "Every figure matching, every receipt there"
# custom:
#   example:
#     id: "square"
#     title: "Every figure matching, every receipt there"
#     facts:
#       "balance-matches": true
#       "money-missing": false
#       "shortfall-noted": false
#       "transactions-valid": true
#       "receipts-attached": true
#       "checks-cleared": true
#     expect: {allow: true}
test_square if {
	answer := policy.decision with input as {"facts": {
		"balance-matches": true,
		"money-missing": false,
		"shortfall-noted": false,
		"transactions-valid": true,
		"receipts-attached": true,
		"checks-cleared": true,
	}}
	answer.allow == true
}

# Example: $12 out, transactions still missing
# Its ending balance differs, no money is missing from the account,
# nothing is noted, every transaction is valid, every expense has its receipt,
# and every written check cleared and has its PDF.
# The answer should be no, because of (a).

# METADATA
# title: "$12 out, transactions still missing"
# custom:
#   example:
#     id: "twelve-out"
#     title: "$12 out, transactions still missing"
#     facts:
#       "balance-matches": false
#       "money-missing": false
#       "shortfall-noted": false
#       "transactions-valid": true
#       "receipts-attached": true
#       "checks-cleared": true
#     expect: {allow: false, because: ["balances"]}
test_twelve_out if {
	answer := policy.decision with input as {"facts": {
		"balance-matches": false,
		"money-missing": false,
		"shortfall-noted": false,
		"transactions-valid": true,
		"receipts-attached": true,
		"checks-cleared": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"balances"}
}

# Example: $20 gone from the account, and noted
# Its ending balance matches the statement, money is missing from the bank
# account, the missing money is noted at its end, every transaction is valid,
# every expense has its receipt, and every written check cleared
# and has its PDF.
# The answer should be yes.

# METADATA
# title: "$20 gone from the account, and noted"
# custom:
#   example:
#     id: "noted"
#     title: "$20 gone from the account, and noted"
#     facts:
#       "balance-matches": true
#       "money-missing": true
#       "shortfall-noted": true
#       "transactions-valid": true
#       "receipts-attached": true
#       "checks-cleared": true
#     expect: {allow: true}
test_noted if {
	answer := policy.decision with input as {"facts": {
		"balance-matches": true,
		"money-missing": true,
		"shortfall-noted": true,
		"transactions-valid": true,
		"receipts-attached": true,
		"checks-cleared": true,
	}}
	answer.allow == true
}

# Example: $20 gone from the account, and nothing said
# Its ending balance matches the statement, money is missing from the bank
# account, nothing is noted, every transaction is valid,
# every expense has its receipt, and every written check cleared
# and has its PDF.
# The answer should be no, because of (b).

# METADATA
# title: "$20 gone from the account, and nothing said"
# custom:
#   example:
#     id: "unnoted"
#     title: "$20 gone from the account, and nothing said"
#     facts:
#       "balance-matches": true
#       "money-missing": true
#       "shortfall-noted": false
#       "transactions-valid": true
#       "receipts-attached": true
#       "checks-cleared": true
#     expect: {allow: false, because: ["missing-money"]}
test_unnoted if {
	answer := policy.decision with input as {"facts": {
		"balance-matches": true,
		"money-missing": true,
		"shortfall-noted": false,
		"transactions-valid": true,
		"receipts-attached": true,
		"checks-cleared": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"missing-money"}
}

# Example: A charge nobody recognizes
# Its ending balance matches the statement, no money is missing from the
# account, nothing is noted, a transaction is not valid,
# every expense has its receipt, and every written check cleared
# and has its PDF.
# The answer should be no, because of (c).

# METADATA
# title: "A charge nobody recognizes"
# custom:
#   example:
#     id: "invalid"
#     title: "A charge nobody recognizes"
#     facts:
#       "balance-matches": true
#       "money-missing": false
#       "shortfall-noted": false
#       "transactions-valid": false
#       "receipts-attached": true
#       "checks-cleared": true
#     expect: {allow: false, because: ["valid"]}
test_invalid if {
	answer := policy.decision with input as {"facts": {
		"balance-matches": true,
		"money-missing": false,
		"shortfall-noted": false,
		"transactions-valid": false,
		"receipts-attached": true,
		"checks-cleared": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"valid"}
}

# Example: A lost hardware receipt
# Its ending balance matches the statement, no money is missing from the
# account, nothing is noted, every transaction is valid, a receipt is missing,
# and every written check cleared and has its PDF.
# The answer should be no, because of (d).

# METADATA
# title: "A lost hardware receipt"
# custom:
#   example:
#     id: "lost-receipt"
#     title: "A lost hardware receipt"
#     facts:
#       "balance-matches": true
#       "money-missing": false
#       "shortfall-noted": false
#       "transactions-valid": true
#       "receipts-attached": false
#       "checks-cleared": true
#     expect: {allow: false, because: ["receipts"]}
test_lost_receipt if {
	answer := policy.decision with input as {"facts": {
		"balance-matches": true,
		"money-missing": false,
		"shortfall-noted": false,
		"transactions-valid": true,
		"receipts-attached": false,
		"checks-cleared": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"receipts"}
}

# What it allows in "Every figure matching, every receipt there",
# nothing these documents follow refuses outright in the standard it answers.
test_square_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"balance-matches": true,
		"money-missing": false,
		"shortfall-noted": false,
		"transactions-valid": true,
		"receipts-attached": true,
		"checks-cleared": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "$20 gone from the account, and noted",
# nothing these documents follow refuses outright in the standard it answers.
test_noted_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"balance-matches": true,
		"money-missing": true,
		"shortfall-noted": true,
		"transactions-valid": true,
		"receipts-attached": true,
		"checks-cleared": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook["11th.garden"].policies["a-quarterly-report-ready"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
