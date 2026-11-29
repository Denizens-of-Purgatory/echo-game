class_name PaletteSwapper
extends Component

static var color_swap_shader: Shader = preload("res://src/shader/color_swap.gdshader")
static var color_swap_mat: ShaderMaterial = null

const PARAM_ORIG_PALETTE: StringName = &"original_colors"
const PARAM_NEW_PALETTE: StringName = &"palette"
const PARAM_COLOR_COUNT: StringName = &"color_count"

@export var original_palette: Palette = null
@export var current_palette: Palette = null
@export var gfx_root: CanvasItem = null

var target_material: ShaderMaterial = null

func _ready() -> void:
	# create a reusable color swap material
	if not color_swap_mat:
		color_swap_mat = ShaderMaterial.new()
		color_swap_mat.shader = color_swap_shader
	
	if not original_palette:
		original_palette = Game.default_foreground_palette
	
	if not gfx_root and entity is CanvasItem:
		gfx_root = entity
	
	if not gfx_root.material is ShaderMaterial or gfx_root.material.shader != color_swap_shader:
		gfx_root.material = color_swap_mat.duplicate()
	
	target_material = gfx_root.material
	apply_palette()

func apply_palette() -> void:
	if not current_palette: return
	if not original_palette:
		push_warning("cannot swap colors without original palette")
		return
	
	target_material.set_shader_parameter(
		PARAM_COLOR_COUNT, 
		maxi(original_palette.colors.size(), current_palette.colors.size())
	)
	
	target_material.set_shader_parameter(PARAM_ORIG_PALETTE, original_palette.colors)
	target_material.set_shader_parameter(PARAM_NEW_PALETTE, current_palette.colors)
