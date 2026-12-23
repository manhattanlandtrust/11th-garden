# METADATA
# title: "Who may vote"
# description: "The full members decide, each for themselves, at the meeting."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-may-vote"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-may-vote"
#     title: "Who may vote"
#     comments: "file://./comments.md#who-may-vote"
#     kind: "permission"
#     topic: "voting"
#     subject: "A member"
#     action: "vote"
#     facts:
#       - id: "voting-member"
#         type: "yes-no"
#         label: "they are a full member, or the members agreed they may vote"
#         negative: "they are not a full member,
#           and the members did not agree they may vote"
#       - id: "present"
#         type: "yes-no"
#         label: "they are at the meeting"
#         negative: "they are not at the meeting"
#       - id: "through-representative"
#         type: "yes-no"
#         label: "they vote by proxy"
#         negative: "they vote themselves"
#       - id: "by-absentee-ballot"
#         type: "yes-no"
#         label: "they vote by absentee ballot"
#         negative: "they do not vote by absentee ballot"
#       - id: "bylaws-amendment"
#         type: "yes-no"
#         label: "the vote is on an amendment to the by-laws"
#         negative: "the vote is on anything else"
#     requirements:
#       - id: "full-member"
#         condition: {match: "all", tests: [{fact: "voting-member", is: true}]}
#         reason: "Only full members vote, unless the members agree otherwise."
#       - id: "no-proxy"
#         condition:
#           match: "all"
#           tests: [{fact: "through-representative", is: false}]
#         reason: "No proxy votes are accepted."
#       - id: "in-person"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "present", is: true}
#             - {fact: "by-absentee-ballot", is: false}
#         unless:
#           match: "all"
#           tests:
#             - {fact: "bylaws-amendment", is: true}
#             - {fact: "by-absentee-ballot", is: true}
#         reason: "No absentee votes are accepted,
#           but on an amendment to the by-laws, those unable to attend vote by
#           absentee ballot."
#     standard: "membership.fairgarden.org/policies/voting"
package handbook["11th.garden"].policies["who-may-vote"]

import rego.v1

# METADATA
# title: "Who may vote"
# description: >-
#   A member may vote only if all of these are true:
#
#   (a) they are a full member, or the members agreed they may vote;
#
#   (b) they vote themselves;
#
#   (c) all of these are true:
#         (i) they are at the meeting;
#         (ii) they do not vote by absentee ballot;
#       unless all of these are true:
#         (i) the vote is on an amendment to the by-laws;
#         (ii) they vote by absentee ballot.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "voting-member"
#     - "present"
#     - "through-representative"
#     - "by-absentee-ballot"
#     - "bylaws-amendment"
#   standard: "membership.fairgarden.org/policies/voting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# voting-member: whether they are a full member, or the members agreed they may
# vote; true or false
# present: whether they are at the meeting; true or false
# through-representative: whether they vote by proxy; true or false
# by-absentee-ballot: whether they vote by absentee ballot; true or false
# bylaws-amendment: whether the vote is on an amendment to the by-laws;
# true or false
told_fact("voting-member") := input.facts["voting-member"] if is_boolean(input.facts["voting-member"])

told_fact("present") := input.facts.present if is_boolean(input.facts.present)

told_fact("through-representative") := input.facts["through-representative"] if {
	is_boolean(input.facts["through-representative"])
}

told_fact("by-absentee-ballot") := input.facts["by-absentee-ballot"] if is_boolean(input.facts["by-absentee-ballot"])

told_fact("bylaws-amendment") := input.facts["bylaws-amendment"] if is_boolean(input.facts["bylaws-amendment"])

fact_pairs contains [id, value] if {
	some id in ["voting-member", "present", "through-representative", "by-absentee-ballot", "bylaws-amendment"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["voting-member", "present", "through-representative", "by-absentee-ballot", "bylaws-amendment"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are a full member, or the members agreed they may vote
met contains "full-member" if facts["voting-member"] == true

# (b) they vote themselves
met contains "no-proxy" if facts["through-representative"] == false

# (c) all of these are true:
#       (i) they are at the meeting;
#       (ii) they do not vote by absentee ballot;
#     unless all of these are true:
#       (i) the vote is on an amendment to the by-laws;
#       (ii) they vote by absentee ballot
met contains "in-person" if {
	facts.present == true
	facts["by-absentee-ballot"] == false
}

# When (c) is not asked.
waived contains "in-person" if {
	facts["bylaws-amendment"] == true
	facts["by-absentee-ballot"] == true
}

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     "full-member": "Only full members vote, unless the members
#       agree otherwise."
#     "no-proxy": "No proxy votes are accepted."
#     "in-person": "No absentee votes are accepted,
#       but on an amendment to the by-laws, those unable to attend vote by
#       absentee ballot."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
