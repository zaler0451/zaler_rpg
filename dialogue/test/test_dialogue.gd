extends Dialogue

func get_conversations() -> Array[Dictionary]:
	return conversations

var first_convo : Dictionary[String, Dictionary] = {
	"conditions": {
		"state": [["familiarity", e, 0]]
	},
	"lines": {
		0: {
			"text": "I am a cube",
			"responses": [
				{
					"text": "I don't like cubes",
					"effects": {
						"state": [
							["familiarity", "mod", 1],
							["opinion", "mod", -1]
						]
					},
					"next": 1
				},
				{
					"text": "I like cubes fine",
					"effects": {
						"state": [["familiarity", "mod", 1]]
					},
					"next": 2
				},
				{
					"text": "I like cubes a lot!",
					"effects": {
						"state": [
							["familiarity", "mod", 1],
							["opinion", "mod", 1]
						]
					},
					"next": 3
				}
			]
		},
		1: {
			"text": "Whatever have I done to you?",
			"responses": [
				{
					"text": "Squares are unnatural and unholy",
					"effects": {
						"state": [["opinion", "mod", -1]]
					},
					"next": 4
				},
				{
					"text": "Sorry, I'm hangry",
					"effects": {
						"state": [["opinion", "mod", 1]]
					},
					"next": 5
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
		}
	},
	"next": {"convo":1}
}

var standard_convo : Dictionary[String, Dictionary] = {
	"conditions": {
		"state": [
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
					"next": 1
				}
			]
		},
		1: {
			"text": "Good, good"
		}
	}
}

var conversations : Array[Dictionary] = [
	first_convo,
	standard_convo
]
