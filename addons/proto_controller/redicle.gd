extends CenterContainer

@export var dot_rad : float = 1.0
@export var dot_col : Color = Color.WHITE

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	queue_redraw()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()

func _draw():
	draw_circle(Vector2(0,0), dot_rad, dot_col)
	draw_circle(Vector2(0,0), dot_rad * 10, dot_col, false)
