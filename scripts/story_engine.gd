extends RefCounted
class_name StoryEngine

static func resolve_community_choice(choice: String, profile: Dictionary) -> String:
    var score := int(profile.get("morality", 50))
    if choice == "share":
        profile.morality = mini(100, score + 3)
        return "You shared part of your reward. The community trusts you more."
    if choice == "save":
        profile.morality = maxi(0, score - 1)
        return "You kept your reward for your own plans. Your community score changed slightly."
    return "The town waits for your next decision."

static func next_story_beat(profile: Dictionary) -> String:
    var score := int(profile.get("morality", 50))
    if score >= 70:
        return "People in town recognise your helpful choices and invite you to lead a new project."
    if score <= 35:
        return "Some neighbours are cautious. You can rebuild trust through fair decisions."
    return "Your reputation is still growing. The next mission will shape how the town sees you."
