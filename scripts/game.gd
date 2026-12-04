extends Node3D

var profile: Dictionary
var missions: Array[Dictionary] = []
var current_mission: Dictionary = {}
var root_ui: Control
var info_label: Label
var title_label: Label
var feedback_label: Label
var answer_box: VBoxContainer
var coins_label: Label
var class_picker: OptionButton
var level_picker: OptionButton
var player_name_input: LineEdit
var selected_role := "Student"
var selected_class := 0
var selected_level := 0
var question_active := false

func _ready() -> void:
    randomize()
    profile = SaveManager.load_data()
    selected_class = clampi(int(profile.get("class_index", 0)), 0, 5)
    selected_level = clampi(int(profile.get("level_index", 0)), 0, 14)
    missions = ContentCatalog.all_missions()
    WorldBuilder.build(self)
    _build_ui()
    _show_home()

func _build_ui() -> void:
    root_ui = Control.new()
    root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root_ui)
    var panel := PanelContainer.new()
    panel.anchor_left = 0.02
    panel.anchor_top = 0.48
    panel.anchor_right = 0.98
    panel.anchor_bottom = 0.98
    root_ui.add_child(panel)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel.add_child(scroll)
    var column := VBoxContainer.new()
    column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    column.add_theme_constant_override("separation", 10)
    scroll.add_child(column)

    title_label = Label.new()
    title_label.text = "ULTIMATE MATHS ADVENTURE"
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_label.add_theme_font_size_override("font_size", 27)
    column.add_child(title_label)
    coins_label = Label.new()
    coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    column.add_child(coins_label)
    info_label = Label.new()
    info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info_label.add_theme_font_size_override("font_size", 18)
    column.add_child(info_label)
    feedback_label = Label.new()
    feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    column.add_child(feedback_label)

    var profile_row := HBoxContainer.new()
    column.add_child(profile_row)
    player_name_input = LineEdit.new()
    player_name_input.placeholder_text = "Explorer name"
    player_name_input.text = str(profile.get("player_name", "Explorer"))
    profile_row.add_child(player_name_input)
    var role_picker := OptionButton.new()
    for role in ["Student", "Lawyer", "Entrepreneur", "Community Leader"]:
        role_picker.add_item(role)
    role_picker.item_selected.connect(func(i: int): selected_role = role_picker.get_item_text(i))
    profile_row.add_child(role_picker)

    var selectors := HBoxContainer.new()
    column.add_child(selectors)
    class_picker = OptionButton.new()
    for c in range(6):
        class_picker.add_item("Class " + str(c + 1))
    class_picker.select(selected_class)
    class_picker.item_selected.connect(_on_class_selected)
    selectors.add_child(class_picker)
    level_picker = OptionButton.new()
    for l in range(15):
        level_picker.add_item("Level " + str(l + 1))
    level_picker.select(selected_level)
    level_picker.item_selected.connect(_on_level_selected)
    selectors.add_child(level_picker)

    _add_button(column, "START / CONTINUE MISSION", _start_mission)
    _add_button(column, "SHOW HINT", _show_hint)
    _add_button(column, "LEARNER & FAMILY PROFILE", _show_profile)
    _add_button(column, "TEACHER DASHBOARD & REPORT", _show_teacher)
    _add_button(column, "TOWN SHOP & INVENTORY", _show_shop)
    _add_button(column, "SCHOOL MODE / CLASS CODE", _toggle_school_mode)
    _add_button(column, "SAVE PROGRESS", _save_progress)
    var movement_label := Label.new()
    movement_label.text = "TOUCH MOVEMENT CONTROLS"
    column.add_child(movement_label)
    var movement_row := HBoxContainer.new()
    column.add_child(movement_row)
    _add_hold_button(movement_row, "◀", "move_left")
    _add_hold_button(movement_row, "▲", "move_forward")
    _add_hold_button(movement_row, "▼", "move_back")
    _add_hold_button(movement_row, "▶", "move_right")
    _add_hold_button(movement_row, "JUMP", "jump")
    answer_box = VBoxContainer.new()
    column.add_child(answer_box)

func _add_button(parent: Node, caption: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size.y = 48
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.pressed.connect(action)
    parent.add_child(button)
    return button

func _add_hold_button(parent: Node, caption: String, action_name: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(52, 48)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.button_down.connect(func(): Input.action_press(action_name))
    button.button_up.connect(func(): Input.action_release(action_name))
    parent.add_child(button)

func _show_home() -> void:
    question_active = false
    _clear_answers()
    coins_label.text = "Coins: %d   |   Missions completed: %d / 90   |   World day: %d" % [int(profile.coins), profile.completed.size(), int(profile.world_day)]
    info_label.text = "Welcome, %s. Choose your class and level, then enter a story mission in the town. Your progress is saved on this device and works offline.\n\nExplore a Ghana-inspired town, solve practical challenges, earn coins and make choices that shape your community." % str(profile.get("player_name", "Explorer"))
    feedback_label.text = "Choose START / CONTINUE MISSION when you're ready."
    title_label.text = "ULTIMATE MATHS ADVENTURE"

func _on_class_selected(index: int) -> void:
    selected_class = index
    profile.class_index = index
    _save_progress()

func _on_level_selected(index: int) -> void:
    selected_level = index
    profile.level_index = index
    _save_progress()

func _start_mission() -> void:
    selected_class = class_picker.selected
    selected_level = level_picker.selected
    current_mission = missions[selected_class * 15 + selected_level]
    question_active = true
    title_label.text = str(current_mission.title)
    coins_label.text = "Coins: %d   |   %s   |   Mission %d of 15" % [int(profile.coins), ContentCatalog.CLASS_NAMES[selected_class], selected_level + 1]
    info_label.text = str(current_mission.story) + "\n\nSolve the challenge to help the people of this town."
    feedback_label.text = "Topic: " + str(current_mission.topic)
    _clear_answers()
    var choices: Array = current_mission.choices
    for i in range(choices.size()):
        _add_button(answer_box, str(choices[i]), _check_answer.bind(i))

func _check_answer(choice_index: int) -> void:
    if not question_active:
        return
    if choice_index == int(current_mission.correct_index):
        question_active = false
        var mission_id := str(current_mission.id)
        var already_completed: bool = profile.completed.has(mission_id)
        if not already_completed:
            profile.completed.append(mission_id)
            profile.coins = int(profile.coins) + int(current_mission.reward)
        profile.level_index = mini(14, selected_level + 1)
        var town_change := WorldSimulation.advance_day(profile)
        _save_progress()
        var reward := int(current_mission.reward) if not already_completed else 0
        feedback_label.text = "Correct! You earned %d coins. %s" % [reward, str(town_change.weather) + " weather in town today."]
        coins_label.text = "Coins: %d   |   Missions completed: %d / 90" % [int(profile.coins), profile.completed.size()]
        _clear_answers()
        _add_button(answer_box, "SHARE WITH THE COMMUNITY", _resolve_choice.bind("share"))
        _add_button(answer_box, "KEEP MY REWARD", _resolve_choice.bind("save"))
    else:
        feedback_label.text = "Not quite. Try another answer, or use SHOW HINT. You can retry without losing coins."

func _next_mission() -> void:
    if selected_level < 14:
        selected_level += 1
        level_picker.select(selected_level)
    elif selected_class < 5:
        selected_class += 1
        selected_level = 0
        class_picker.select(selected_class)
        level_picker.select(selected_level)
    _start_mission()

func _show_hint() -> void:
    if question_active:
        feedback_label.text = "HINT: " + str(current_mission.hint)
    else:
        feedback_label.text = "Start a mission first. Hints are available during every mission."

func _resolve_choice(choice: String) -> void:
    feedback_label.text = StoryEngine.resolve_community_choice(choice, profile)
    _save_progress()
    info_label.text = StoryEngine.next_story_beat(profile) + "\\n\\n" + WorldSimulation.describe_town(profile)
    _clear_answers()
    _add_button(answer_box, "NEXT MISSION", _next_mission)
    _add_button(answer_box, "BACK TO ADVENTURE", _show_home)

func _show_shop() -> void:
    question_active = false
    info_label.text = "TOWN SHOP\\nSpend your earned coins on useful items for your journey. Purchases are saved offline."
    feedback_label.text = "Your inventory: " + str(profile.get("inventory", []))
    _clear_answers()
    _add_button(answer_box, "Buy a learning book - 15 coins", _buy_item.bind("Learning Book", 15))
    _add_button(answer_box, "Buy farm seeds - 10 coins", _buy_item.bind("Farm Seeds", 10))
    _add_button(answer_box, "Buy a bicycle - 40 coins", _buy_item.bind("Bicycle", 40))
    _add_button(answer_box, "BACK", _show_home)

func _buy_item(item_name: String, price: int) -> void:
    if int(profile.coins) < price:
        feedback_label.text = "Not enough coins yet. Complete more missions to earn coins."
        return
    profile.coins = int(profile.coins) - price
    var inventory: Array = profile.get("inventory", [])
    inventory.append(item_name)
    profile.inventory = inventory
    _save_progress()
    coins_label.text = "Coins: %d" % int(profile.coins)
    feedback_label.text = item_name + " added to your inventory."
    
func _toggle_school_mode() -> void:
    profile.school_mode = not bool(profile.get("school_mode", false))
    if profile.school_mode and str(profile.get("school_code", "")).is_empty():
        profile.school_code = "UMA-" + str(randi_range(1000, 9999))
    _save_progress()
    info_label.text = "SCHOOL MODE: %s\\nClass code: %s\\nAssignments saved on this device: %d\\n\\nThis offline classroom profile is local to this device. Online teacher-to-student synchronisation still needs a server connection." % [str(profile.school_mode), str(profile.school_code), profile.get("assignments", []).size()]
    feedback_label.text = "School mode setting saved."

func _show_profile() -> void:
    profile.player_name = player_name_input.text.strip_edges()
    if profile.player_name.is_empty():
        profile.player_name = "Explorer"
        player_name_input.text = "Explorer"
    profile.role = selected_role
    _save_progress()
    info_label.text = "LEARNER & FAMILY PROFILE\nName: %s\nRole: %s\nSchool mode: %s\nClass: %d\nMissions completed: %d\nCoins: %d\nCommunity score: %d/100\n\nThis learner profile is stored locally and available offline." % [profile.player_name, profile.role, str(profile.school_mode), selected_class + 1, profile.completed.size(), int(profile.coins), int(profile.morality)]
    feedback_label.text = "Profile saved on this device."

func _show_teacher() -> void:
    info_label.text = "TEACHER DASHBOARD\nLearner: %s\nClass: %d\nCompleted missions: %d / 90\nCoins earned: %d\n\nThis local dashboard shows progress on this device. Export a text report for a teacher or parent to review." % [str(profile.player_name), selected_class + 1, profile.completed.size(), int(profile.coins)]
    feedback_label.text = "Teacher report export is available below."
    _clear_answers()
    _add_button(answer_box, "ASSIGN CURRENT LEVEL", _assign_current_level)
    _add_button(answer_box, "EXPORT REPORT", _export_report)
    _add_button(answer_box, "BACK", _show_home)

func _assign_current_level() -> void:
    var assignments: Array = profile.get("assignments", [])
    assignments.append({"class": selected_class + 1, "level": selected_level + 1, "mission_id": str(missions[selected_class * 15 + selected_level].id)})
    profile.assignments = assignments
    _save_progress()
    feedback_label.text = "Level %d in Class %d added to this device's assignment list." % [selected_level + 1, selected_class + 1]

func _export_report() -> void:
    var file := FileAccess.open("user://learner_report.txt", FileAccess.WRITE)
    if file:
        file.store_string(SaveManager.export_progress(profile))
        feedback_label.text = "Report saved in the game's private storage as learner_report.txt."
    else:
        feedback_label.text = "Could not create report. Check available device storage."

func _save_progress() -> void:
    if is_instance_valid(player_name_input):
        var entered_name := player_name_input.text.strip_edges()
        if not entered_name.is_empty():
            profile.player_name = entered_name
    profile.class_index = selected_class
    profile.level_index = selected_level
    var err := SaveManager.save_data(profile)
    if err != OK and is_instance_valid(feedback_label):
        feedback_label.text = "Save warning: progress could not be written."

func _clear_answers() -> void:
    if not is_instance_valid(answer_box):
        return
    for child in answer_box.get_children():
        answer_box.remove_child(child)
        child.queue_free()
