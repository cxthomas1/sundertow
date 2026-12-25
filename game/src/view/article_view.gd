class_name ArticleView
extends Node3D
## Base for projectiles and objects. A kind gets its picture from res://src/view/articles/<kind>.gd (extends ArticleView).
var a                               # SimArticle
var owner_view: FighterView
func setup(article, ov: FighterView) -> void: a = article; owner_view = ov; build()
func build() -> void: pass
func tick(_sim, _px_u: float) -> void: position = Vector3(a.pos.x * 0.1, a.pos.y * 0.1, 0.02)
