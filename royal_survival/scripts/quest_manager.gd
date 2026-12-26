extends Node
signal quest_updated(summary: String)

const QUESTS := {
	"woodcutter": {"title": "Woodcutter", "event": "wood", "target": 10, "reward": {"berries": 3}},
	"first_fire": {"title": "A Warm Start", "event": "campfire", "target": 1, "reward": {"stone": 4}},
	"first_hunt": {"title": "Forest Hunter", "event": "hunt", "target": 2, "reward": {"raw_meat": 2, "hide": 1}}
}
var progress: Dictionary = {}
var completed: Dictionary = {}
var claimed: Dictionary = {}
var reward_callback: Callable

func _ready() -> void:
	for quest_id in QUESTS:
		progress[quest_id] = 0
		completed[quest_id] = false
		claimed[quest_id] = false

func add_progress(event_name: String, amount: int = 1) -> void:
	for quest_id in QUESTS:
		var quest: Dictionary = QUESTS[quest_id]
		if quest.event == event_name and not bool(completed.get(quest_id, false)):
			progress[quest_id] = mini(int(progress.get(quest_id, 0)) + amount, int(quest.target))
			if int(progress[quest_id]) >= int(quest.target):
				completed[quest_id] = true
				_claim_reward(quest_id)
			quest_updated.emit(get_summary())

func _claim_reward(quest_id: String) -> void:
	if bool(claimed.get(quest_id, false)):
		return
	claimed[quest_id] = true
	if reward_callback.is_valid():
		reward_callback.call(QUESTS[quest_id].reward)

func get_summary() -> String:
	for quest_id in QUESTS:
		var quest: Dictionary = QUESTS[quest_id]
		if not bool(completed.get(quest_id, false)):
			return "QUEST: %s %d/%d" % [quest.title, int(progress.get(quest_id, 0)), int(quest.target)]
	return "QUESTS COMPLETE!"

func get_save_data() -> Dictionary:
	return {"progress": progress.duplicate(true), "completed": completed.duplicate(true), "claimed": claimed.duplicate(true)}

func load_save_data(data: Dictionary) -> void:
	var saved_progress: Dictionary = data.get("progress", {})
	var saved_completed: Dictionary = data.get("completed", {})
	var saved_claimed: Dictionary = data.get("claimed", {})
	for quest_id in QUESTS:
		progress[quest_id] = int(saved_progress.get(quest_id, 0))
		completed[quest_id] = bool(saved_completed.get(quest_id, false))
		claimed[quest_id] = bool(saved_claimed.get(quest_id, false))
