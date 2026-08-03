extends Dialogue

func get_conversations() -> Array[Dictionary]:
	return conversations

var offended_conversation : Dictionary = {
	"conditions": {
		"player_state": [
			["offended_greg", gte, 1],
			["apologized_to_dave", e, 0]
		]
	},
	"lines": {
		0: {
			"text": "Get out of here. I don't want to talk to you.",
			"next_line": END
		}
	},
	"next_conversation": END
}

var apology_conversation : Dictionary = {
	"conditions": {
		"player_state": [
			["apologized_to_dave", e, 1]
		]
	},
	"lines": {
		0: {
			"text": "My friend here has told me that you apologized for what you said. So I guess I'm willing to give you a second chance.",
			"effects": {
				"player_state": [
					["apologized_to_dave", "set", 2]
				]
			},
			"next_line": END
		}
	},
	"next_conversation": 3
}

var first_conversation : Dictionary = {
	"conditions": {
		"talkable_state": [
			["familiarity", e, 0]
		]
	},
	"effects": {
		"talkable_state": [
			["familiarity", "mod", 1]
		]
	},
	"lines": {
		0: {
			"text": "Hello there.",
			"next_line": 1
		},
		1: {
			"text": "I'm Greg the Cube.",
			"next_line": 2
		},
		2: {
			"text": "I'm awful sensitive about my squarish nature, so I would prefer if you didn't bring it up."
		}
	},
	"next_conversation": 3
}

var standard_conversation : Dictionary = {
	"conditions": {
		"talkable_state": [
			["familiarity", gte, 1]
		]
	},
	"lines": {
		0: {
			"text": "What do you want to talk about?",
			"responses": [
				{
					"conditions": {
						"player_state": [
							["complimented_greg", e, 0],
							["offended_greg", e, 0]
						]
					},
					"text": "I'm a fan of cubes.",
					"next_line": 1
				},
				{
					"conditions": {
						"player_state": [
							["complimented_greg", e, 0],
							["offended_greg", e, 0]
						]
					},
					"text": "I can't stand cubes.",
					"next_line": 2
				},
				{
					"conditions": {
						"talkable_state": [
							["has_hat", e, 0]
						]
					},
					"text": "Do you need any help with anything?",
					"next_line": 5
				},
				{
					"text": "You don't look much like your portrait.",
					"next_line": 11
				},
				{
					"text": "Nothing, nevermind.",
					"next_line": END
				}
			]
		},
		1: {
			"text": "Well, I just told you not to bring it up. But thank you, anyway. I appreciate that.",
			"effects": {
				"player_state": [
					["complimented_greg", "mod", 1]
				]
			},
			"next_line": 0
		},
		2: {
			"text": "How dare you! Apologize this instant.",
			"responses": [
				{
					"text": "I'm sorry. I didn't mean it. I do like cubes.",
					"next_line": 3
				},
				{
					"text": "I'm not sorry.",
					"next_line": 4
				}
			]
		},
		3: {
			"text": "Fine. I'll accept your apology for now.",
			"effects": {
				"player_state": [
					["complimented_greg", "mod", 1]
				]
			},
			"next_line": 0
		},
		4: {
			"text": "Get out of my sight.",
			"effects": {
				"player_state": [
					["offended_greg", "mod", 1]
				]
			},
			"next_line": END
		},
		5: {
			"text": "Well, since you asked...",
			"next_line": 6
		},
		6: {
			"text": "I've been looking for something to spice up my wardrobe. Do you have anything that could work?",
			"responses": [
				{
					"text": "No, sorry.",
					"next_line": 0
				},
				{
					"text": "Could this work?",
					"challenges": {
						"player_items": [
							["Hat of Hotness", 1]
						]
					},
					"success_line": 7,
					"fail_line": 9
				},
				{
					"text": "How about this?",
					"challenges": {
						"player_items": [
							["Hat of Super Ugly", 1]
						]
					},
					"success_line": 10,
					"fail_line": 10
				},
			]
		},
		7: {
			"text": "Yes, that's great! Thank you.",
			"effects": {
				"player_items": [
					[REMOVE, "Hat of Hotness", 1]
				],
				"talkable_state": [
					["has_hat", "set", 1]
				]
			},
			"next_line": 8
		},
		8: {
			"text": "In exchange, take this! It's out of fashion anyway.",
			"effects": {
				"player_items": [
					[ADD, "res://scenes/test/usables/pickups/hat_of_super_hotness.tscn", 1]
				]
			},
			"next_line": 0
		},
		9: {
			"text": "That would be great, if you could find one.",
			"next_line": 6
		},
		10: {
			"text": "No thanks. That's not my style.",
			"next_line": 6
		},
		11: {
			"text": "It's an old photo. High school yearbook.",
			"next_line": 0
		}
	},
	"next_conversation": END
}

var conversations : Array[Dictionary] = [
	offended_conversation,
	apology_conversation,
	first_conversation,
	standard_conversation
]
