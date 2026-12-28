extends RigidBody3D
class_name InteractibleItem

@export var ItemHighlightMesh : MeshInstance3D
@export var ItemQuantity : int = 1

func GainFocus() -> void:
	ItemHighlightMesh.visible = true 
 
func LoseFocus() -> void:
	ItemHighlightMesh.visible = false 
