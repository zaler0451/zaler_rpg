extends Dialogue

func get_conversations() -> Array[Dictionary]:
	return conversations

var first_conversation : Dictionary = {
	"conditions": {
		"talkable_state": [["familiarity", e, 0]]
	},
	"lines": {
		0: {
			"text": "I am a cube",
			"responses": [
				{
					"text": "Player skill check",
					"challenges": {
						"player_stats": [
							["Suave", gte, 5]
						]
					},
					"success_line": 6,
					"fail_line": 7
				},
				{
					"text": "Player item check",
					"challenges": {
						"player_items": [
							["hat of hotness", 1]
						]
					},
					"success_line": 6,
					"fail_line": 7
				},
				{
					"text": "I don't like cubes",
					"effects": {
						"talkable_state": [
							["familiarity", "mod", 1],
							["opinion", "mod", -1]
						]
					},
					"next_line": 1
				},
				{
					"text": "I like cubes fine",
					"effects": {
						"talkable_state": [["familiarity", "mod", 1]]
					},
					"next_line": 2
				},
				{
					"text": "I like cubes a lot!",
					"effects": {
						"talkable_state": [
							["familiarity", "mod", 1],
							["opinion", "mod", 1]
						]
					},
					"next_line": 3
				}
			]
		},
		1: {
			"text": "Whatever have I done to you?",
			"responses": [
				{
					"text": "Squares make me nauseous",
					"effects": {
						"talkable_state": [["opinion", "mod", -1]]
					},
					"next_line": 4
				},
				{
					"text": "Sorry, I'm in a bad mood",
					"effects": {
						"talkable_state": [["opinion", "mod", 1]]
					},
					"next_line": 5
				}
			]
		},
		2: {
			"text": "Well, I like you fine",
		},
		3: {
			"text": "That's good to hear",
		},
		4: {
			"text": "Buzz off",
		},
		5: {
			"text": "That's okay",
		},
		6: {
			"text": "Check succeeded"
		},
		7: {
			"text": "Check failed"
		}
	},
	"next_conversation": 1
}

var standard_conversation : Dictionary = {
	"conditions": {
		"talkable_state": [
			["familiarity", e, 1],
			["opinion", gte, 0]
		]
	},
	"lines": {
		0: {
			"text": "How's your day going?",
			"responses": [
				{
					"text": "Fine",
					"next_line": 1
				}
			]
		},
		1: {
			"text": "Good, good"
		}
	}
}

var conversations : Array[Dictionary] = [
	first_conversation,
	standard_conversation
]
