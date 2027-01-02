class_name DialogueData
extends RefCounted

## All conversation text lives here so story lines stay easy to edit.

const SPEAKERS := {
	"rookie": {"name": "ROOKIE", "color": Color("1CE8E8")},
	"sal": {"name": "SAL", "color": Color("F5BD33")},
	"vale": {"name": "MS. VALE", "color": Color("2FE39A")},
	"cross": {"name": "CROSS", "color": Color("E63244")},
}

const CONVERSATIONS := {
	"preview": [
		{"speaker": "vale", "expression": "normal", "text": "Rent's due, kid. Again."},
		{"speaker": "rookie", "expression": "normal", "text": "I'm not working a 9-to-5, Ms. Vale."},
		{"speaker": "sal", "expression": "normal", "text": "Then I've got a job for you. Corner Bank. Tonight."},
		{"speaker": "rookie", "expression": "normal", "text": "Say less."},
	],
}


static func speaker_name(speaker_id: String) -> String:
	if SPEAKERS.has(speaker_id):
		return str(SPEAKERS[speaker_id]["name"])
	return speaker_id.to_upper()


static func speaker_color(speaker_id: String) -> Color:
	if SPEAKERS.has(speaker_id):
		return SPEAKERS[speaker_id]["color"]
	return Color.WHITE


static func lines_for(conversation_id: String) -> Array:
	if CONVERSATIONS.has(conversation_id):
		return CONVERSATIONS[conversation_id]
	return []
