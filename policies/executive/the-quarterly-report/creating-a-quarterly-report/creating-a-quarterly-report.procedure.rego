# METADATA
# title: "Creating a quarterly report"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "creating-a-quarterly-report"
#     title: "Creating a quarterly report"
#     purpose: "file://./comments.md#purpose"
#     trigger: "A quarter ends"
#     outcome: "Two PDFs, the report and its supporting documents,
#       are uploaded to Quarterly Reports"
#     steps:
#       - id: "open"
#         actor: "The Treasurer"
#         action: "opens the “Quarterly Report” tab in the garden’s Accounting"
#         policies: []
#       - id: "period"
#         actor: "The Treasurer"
#         action: "sets the MLT Period to the previous quarter"
#         policies: []
#       - id: "statements"
#         actor: "The Treasurer"
#         action: "downloads the 3 months of bank statements from TD Bank,
#           and uploads them to Bank Statements"
#         policies: []
#       - id: "checks"
#         actor: "The Treasurer"
#         action: "downloads any check PDFs from TD Bank,
#           check deposits and expenses, and uploads them to Checks;
#           deposit slips are not needed, as they are in the statement already"
#         policies: []
#       - id: "zelle"
#         actor: "The Treasurer"
#         action: "copies in the Zelle donations"
#         policies: []
#       - id: "period-end"
#         actor: "The Treasurer"
#         action: "sees the “Period End”, and opens the bank statement for it"
#         policies: []
#       - id: "balance"
#         actor: "The Treasurer"
#         action: "checks the statement’s “Ending Balance” against the generated
#           “Quarterly Report”: if the balance differs,
#           transactions are missing from “Holdings”,
#           and if money is missing from the bank account,
#           that is noted at the end of the report"
#         policies: [{policy: "a-quarterly-report-ready"}]
#       - id: "valid"
#         actor: "The Treasurer"
#         action: "verifies that all transactions are valid,
#           even if the balance is the same"
#         policies: []
#       - id: "receipt-checked"
#         actor: "The Treasurer"
#         action: "verifies all expenses have “Receipt” checked;
#           if not, the garden might not have the receipt"
#         policies: []
#       - id: "receipts"
#         actor: "The Treasurer"
#         action: "opens Receipts, and checks each month’s expenses one by one"
#         policies: []
#       - id: "download"
#         actor: "The Treasurer"
#         action: "downloads all the receipts to their computer,
#           once they have verified they have them all"
#         policies: []
#       - id: "cleared"
#         actor: "The Treasurer"
#         action: "verifies all written checks have been cleared,
#           and have a PDF"
#         policies: []
#       - id: "count"
#         actor: "The Treasurer"
#         action: "double-checks the count, for example:
#           first month, 3 receipts, 2 checks, 1 statement;
#           second month, 2 receipts, 1 check, 1 statement;
#           third month, 4 receipts, 2 checks, 1 statement"
#         policies: []
#       - id: "supporting"
#         actor: "The Treasurer"
#         action: "attaches screenshots to a single document,
#           the Supporting Documents, following the order from “Holdings”;
#           images of check deposits are in the bank statements,
#           so they are not attached twice"
#         policies: []
#       - id: "print"
#         actor: "The Treasurer"
#         action: "prints the “Quarterly Report”"
#         policies: []
#       - id: "upload"
#         actor: "The Treasurer"
#         action: "uploads only the 2 PDFs to Quarterly Reports"
#         policies: []
#     carriesOut: {policy: "the-gardens-year", term: "quarterly-reports"}
package handbook["11th.garden"].procedures["creating-a-quarterly-report"]

import rego.v1

# The procedure, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.procedure
}

id := record.id
title := record.title

# METADATA
# description: >-
#   MLT gets a full account of the garden’s money each quarter,
#   as MLT’s Quarterly Reporting Policy asks, every figure checked against
#   the bank.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
carries_out := record.carriesOut

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "creating-a-quarterly-report-open":
#       says: "Creating a quarterly report: opens the “Quarterly Report” tab in
#         the garden’s Accounting"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-period":
#       says: "Creating a quarterly report: sets the MLT Period to the
#         previous quarter"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-statements":
#       says: "Creating a quarterly report: downloads the 3 months of bank
#         statements from TD Bank, and uploads them to Bank Statements"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-checks":
#       says: "Creating a quarterly report: downloads any check PDFs from TD
#         Bank, check deposits and expenses, and uploads them to Checks;
#         deposit slips are not needed, as they are in the statement already"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-zelle":
#       says: "Creating a quarterly report: copies in the Zelle donations"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-period-end":
#       says: "Creating a quarterly report: sees the “Period End”,
#         and opens the bank statement for it"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-balance":
#       says: "Creating a quarterly report: checks the statement’s “Ending
#         Balance” against the generated “Quarterly Report”:
#         if the balance differs, transactions are missing from “Holdings”,
#         and if money is missing from the bank account,
#         that is noted at the end of the report"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-valid":
#       says: "Creating a quarterly report: verifies
#         that all transactions are valid, even if the balance is the same"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-receipt-checked":
#       says: "Creating a quarterly report: verifies all expenses have “Receipt”
#         checked; if not, the garden might not have the receipt"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-receipts":
#       says: "Creating a quarterly report: opens Receipts,
#         and checks each month’s expenses one by one"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-download":
#       says: "Creating a quarterly report: downloads all the receipts to their
#         computer, once they have verified they have them all"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-cleared":
#       says: "Creating a quarterly report: verifies all written checks have
#         been cleared, and have a PDF"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-count":
#       says: "Creating a quarterly report: double-checks the count,
#         for example: first month, 3 receipts, 2 checks, 1 statement;
#         second month, 2 receipts, 1 check, 1 statement;
#         third month, 4 receipts, 2 checks, 1 statement"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-supporting":
#       says: "Creating a quarterly report: attaches screenshots to a single
#         document, the Supporting Documents, following the order from
#         “Holdings”; images of check deposits are in the bank statements,
#         so they are not attached twice"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-print":
#       says: "Creating a quarterly report: prints the “Quarterly Report”"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "creating-a-quarterly-report-upload":
#       says: "Creating a quarterly report: uploads only the 2 PDFs to
#         Quarterly Reports"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
