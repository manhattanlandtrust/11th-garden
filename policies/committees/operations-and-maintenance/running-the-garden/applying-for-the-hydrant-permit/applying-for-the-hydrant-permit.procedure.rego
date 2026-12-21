# METADATA
# title: "Applying for the hydrant permit"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "applying-for-the-hydrant-permit"
#     title: "Applying for the hydrant permit"
#     purpose: "file://./comments.md#purpose"
#     trigger: "Every March"
#     outcome: "The garden has its permit for the season"
#     steps:
#       - id: "apply"
#         actor: "The Operations and Maintenance Committee"
#         action: "applies for the permit to use a hydrant,
#           at https://nyc-business.nyc.gov/nycbusiness/description/permit-to-use-a-hydrant"
#         details: "The details the permit needs:
#           the address, 422 E 11th St, New York, NY 10009; block 438, lot 19;
#           the garden’s account number; the phone, (917) 773-8440;
#           the email, team@11th.garden; the hydrant ID, H109411;
#           the dates, April 1 to October 31; the time, 7:00 am to 9:00 pm;
#           the purpose, for community gardening; the RPZ, our own;
#           and the days used, 214."
#         policies: [{policy: "using-the-hydrant"}]
#       - id: "send"
#         actor: "The Operations and Maintenance Committee"
#         action: "emails the permit application to the Queens DEP office for
#           renewal; in the past, the garden has called the DEP,
#           at a direct number it keeps"
#         policies: []
#     carriesOut: {policy: "the-gardens-year", term: "hydrant"}
package handbook["11th.garden"].procedures["applying-for-the-hydrant-permit"]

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
#   Each year in March, the garden reapplies for a permit to use the fire
#   hydrant to water the garden.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
carries_out := record.carriesOut

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "applying-for-the-hydrant-permit-apply":
#       says: "Applying for the hydrant permit: applies for the permit to use a
#         hydrant, at https://nyc-business.nyc.gov/nycbusiness/description/permit-to-use-a-hydrant"
#       outcome: "operations-and-maintenance"
#       label: "the Operations and Maintenance Committee"
#       authority: "committee:operations-and-maintenance"
#     "applying-for-the-hydrant-permit-send":
#       says: "Applying for the hydrant permit: emails the permit application to
#         the Queens DEP office for renewal; in the past,
#         the garden has called the DEP, at a direct number it keeps"
#       outcome: "operations-and-maintenance"
#       label: "the Operations and Maintenance Committee"
#       authority: "committee:operations-and-maintenance"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
