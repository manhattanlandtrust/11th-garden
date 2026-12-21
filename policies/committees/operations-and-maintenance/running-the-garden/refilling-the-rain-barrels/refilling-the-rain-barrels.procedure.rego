# METADATA
# title: "Refilling the rain barrels"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "refilling-the-rain-barrels"
#     title: "Refilling the rain barrels"
#     purpose: "file://./comments.md#purpose"
#     trigger: "The rain barrels are low, from April to October"
#     outcome: "The barrels are full, the garden watered,
#       and everything put away"
#     steps:
#       - id: "yellow-hose"
#         actor: "Whoever waters"
#         action: "unrolls the yellow hose and places it into the back
#           rain barrel"
#         policies: [{policy: "using-the-hydrant"}]
#       - id: "reel"
#         actor: "Whoever waters"
#         action: "takes the hose reel onto the sidewalk and connects it"
#         policies: []
#       - id: "wrench"
#         actor: "Whoever waters"
#         action: "brings the fire hydrant wrench and adapter to the front"
#         policies: []
#       - id: "cones"
#         actor: "Whoever waters"
#         action: "puts the cones and road bumps out, CAREFUL OF THE STREET"
#         policies: []
#       - id: "black-hose"
#         actor: "Whoever waters"
#         action: "runs the black hose across the street with the wrench"
#         policies: []
#       - id: "cap-off"
#         actor: "Whoever waters"
#         action: "takes the small hydrant cap off, and attaches the adapter"
#         policies: []
#       - id: "attach"
#         actor: "Whoever waters"
#         action: "attaches the black hose to the fire hydrant adapter"
#         policies: []
#       - id: "bumps"
#         actor: "Whoever waters"
#         action: "feeds the black hose through the road bumps"
#         policies: []
#       - id: "kinks"
#         actor: "Whoever waters"
#         action: "checks the entire hose has no kinks"
#         policies: []
#       - id: "on"
#         actor: "Whoever waters"
#         action: "turns the water on from the hydrant"
#         policies: []
#       - id: "back-barrel"
#         actor: "Whoever waters"
#         action: "fills the back barrel"
#         policies: []
#       - id: "water"
#         actor: "Whoever waters"
#         action: "waters the garden from back to front"
#         policies: []
#       - id: "center-barrels"
#         actor: "Whoever waters"
#         action: "fills the center garden barrels"
#         policies: []
#       - id: "off"
#         actor: "Whoever waters"
#         action: "turns off the water"
#         policies: []
#       - id: "detach"
#         actor: "Whoever waters"
#         action: "detaches the black hose from the street"
#         policies: []
#       - id: "cap-on"
#         actor: "Whoever waters"
#         action: "puts the cap back on the hydrant"
#         policies: []
#       - id: "take-in"
#         actor: "Whoever waters"
#         action: "takes in the hose, adapter, and wrench"
#         policies: []
#       - id: "shed"
#         actor: "Whoever waters"
#         action: "places the hydrant adapter and wrench back in the shed"
#         policies: []
#       - id: "bumps-in"
#         actor: "Whoever waters"
#         action: "takes in the road bumps, and finally the cones"
#         policies: []
#       - id: "roll-up"
#         actor: "Whoever waters"
#         action: "carefully rolls up the black and yellow hoses"
#         policies: []
package handbook["11th.garden"].procedures["refilling-the-rain-barrels"]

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
#   The garden is watered from the hydrant, safely, without blocking the street.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps

# Worked out from it: never read back.

step_responsibilities := {
	"refilling-the-rain-barrels-yellow-hose": {
		"says": "Refilling the rain barrels: unrolls the yellow hose and places it into the back rain barrel",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-reel": {
		"says": "Refilling the rain barrels: takes the hose reel onto the sidewalk and connects it",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-wrench": {
		"says": "Refilling the rain barrels: brings the fire hydrant wrench and adapter to the front",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-cones": {
		"says": "Refilling the rain barrels: puts the cones and road bumps out, CAREFUL OF THE STREET",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-black-hose": {
		"says": "Refilling the rain barrels: runs the black hose across the street with the wrench",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-cap-off": {
		"says": "Refilling the rain barrels: takes the small hydrant cap off, and attaches the adapter",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-attach": {
		"says": "Refilling the rain barrels: attaches the black hose to the fire hydrant adapter",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-bumps": {
		"says": "Refilling the rain barrels: feeds the black hose through the road bumps",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-kinks": {
		"says": "Refilling the rain barrels: checks the entire hose has no kinks",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-on": {
		"says": "Refilling the rain barrels: turns the water on from the hydrant",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-back-barrel": {
		"says": "Refilling the rain barrels: fills the back barrel",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-water": {
		"says": "Refilling the rain barrels: waters the garden from back to front",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-center-barrels": {
		"says": "Refilling the rain barrels: fills the center garden barrels",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-off": {
		"says": "Refilling the rain barrels: turns off the water",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-detach": {
		"says": "Refilling the rain barrels: detaches the black hose from the street",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-cap-on": {
		"says": "Refilling the rain barrels: puts the cap back on the hydrant",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-take-in": {
		"says": "Refilling the rain barrels: takes in the hose, adapter, and wrench",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-shed": {
		"says": "Refilling the rain barrels: places the hydrant adapter and wrench back in the shed",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-bumps-in": {
		"says": "Refilling the rain barrels: takes in the road bumps, and finally the cones",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
	"refilling-the-rain-barrels-roll-up": {
		"says": "Refilling the rain barrels: carefully rolls up the black and yellow hoses",
		"outcome": "whoever-waters",
		"label": "whoever waters",
	},
}
