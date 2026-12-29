class_name Team
extends RefCounted

enum Id { BLUE, RED, NONE }


static func opponent(team: Id) -> Id:
	return Id.RED if team == Id.BLUE else Id.BLUE
