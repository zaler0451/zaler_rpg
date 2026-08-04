extends Dialogue

func get_conversations() -> Array[Dictionary]:
	return conversations

var offended_greg_conversation : Dictionary = {
	"conditions": {
		"player_state": [
			["offended_greg", gte, 1],
			["offended_dave", e, 0],
			["apologized_to_dave", e, 0]
		]
	},
	"lines": {
		0: {
			"text": "I heard you insulted my friend's cubic physique. That wasn't very kind of you.",
			"responses": [
				{
					"text": "I know. I apologize.",
					"effects": {
						"talkable_state": [
							["player_apologized", "mod", 1]
						]
					},
					"next_line": 1
				},
				{
					"text": "I'm not sorry.",
					"effects": {
						"player_state": [
							["offended_dave", "mod", 1]
						]
					},
					"next_line": 2
				}
			]
		},
		1: {
			"text": "I'm not the one you should be apologizing to. But I'll encourage my friend to forgive you.",
			"effects": {
				"player_state": [
					["apologized_to_dave", "mod", 1]
				]
			},
			"next_line": END
		},
		2: {
			"text": "In that case, I don't think we have anything more to say to each other.",
			"effects": {
				"player_state": [
					["offended_dave", "mod", 1]
				]
			},
			"next_line": END
		}
	}
}

var offended_dave_conversation : Dictionary = {
	"conditions": {
		"player_state": [
			["offended_dave", gte, 1]
		]
	},
	"lines": {
		0: {
			"text": "I don't have anything left to say to you. Please leave.",
			"next_line": END
		}
	}
}

var complimented_greg_conversation : Dictionary = {
	"conditions": {
		"player_state": [
			["complimented_greg", gte, 1]
		],
		"talkable_state": [
			["commented_on_compliment", e, 0]
		]
	},
	"lines": {
		0: {
			"text": "I heard you were nice to my friend. I appreciate that. A little kindness never hurt anybody.",
			"effects": {
				"talkable_state": [
					["commented_on_compliment", "set", 1]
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
	"lines": {
		0: {
			"text": "I don't recognize you. Are you new around here?",
			"responses": [
				{
					"text": "Yes",
					"next_line": 1
				},
				{
					"text": "No",
					"next_line": 2
				}
			],
		},
		1: {
			"text": "I thought so. Well, I hope you like it here!",
			"next_line": END
		},
		2: {
			"text": "That's odd. In any case, it's nice to meet you.",
			"next_line": END
		}
	},
	"effects": {
		"talkable_state": [
			["familiarity", "mod", 1]
		]
	},
	"next_conversation": 4
}

var standard_conversation : Dictionary = {
	"conditions": {
		"talkable_state": [
			["familiarity", gte, 1]
		]
	},
	"lines": {
		0: {
			"text": "Is there anything I can help you with?",
			"responses": [
				{
					"text": "No, thanks.",
					"next_line": END
				},
				{
					"conditions": {
						"talkable_state": [
							["talked_about_greg", e, 0]
						]
					},
					"text": "Can you tell me anything about your friend?",
					"challenges": {
						"player_stats": [
							["Suave", gte, 2]
						]
					},
					"success_line": 1,
					"fail_line": 2
				},
				{
					"conditions": {
						"talkable_state": [
							["talked_about_greg", e, 1]
						]
					},
					"text": "Can you tell me anything about your friend?",
					"next_line": 1
				},
				{
					"conditions": {
						"talkable_state": [
							["talked_about_greg", e, 2]
						]
					},
					"text": "Can you tell me anything about your friend?",
					"next_line": 2
				}
			]
		},
		1: {
			"text": "Well, to be honest, he's got a temper. Try not to insult him.",
			"effects": {
				"talkable_state": [
					["talked_about_greg", "set", 1]
				]
			},
			"next_line": 0
		},
		2: {
			"text": "Not in particular. He's my friend, I like him.",
			"effects": {
				"talkable_state": [
					["talked_about_greg", "set", 2]
				]
			},
			"next_line": 0
		}
	}
}

var conversations : Array[Dictionary] = [
	offended_greg_conversation,
	offended_dave_conversation,
	complimented_greg_conversation,
	first_conversation,
	standard_conversation
]
