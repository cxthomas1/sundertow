class_name SimArticle
extends RefCounted
## A thing in the fight that is not a fighter: projectile, the boot, a door, rubble. Rules for it live in its owner's kit.

var id := 0
var kind := ""
var owner := 0                 # fighter index
var team := 0
var pos := Vector2.ZERO        # see the kit. Skip's boot: the middle of the sole
var prev_pos := Vector2.ZERO
var vel := Vector2.ZERO
var angle := 0.0               # degrees, for drawing
var spin := 0.0                # degrees per frame
var facing := 1
var age := 0
var life := 300                # frames until it goes away, 0 = for ever
var hitlag := 0
var gravity := 0.0
var drag := 1.0                # speed kept per frame, sideways
var radius := 4.0
var hit_offset := Vector2.ZERO # centre of the hit circle, from pos
var hit := {}                  # hit data (damage, angle, bkb, kbg ...). Empty = harmless
var hits := {}                 # fighter index -> true: already hit by this flight
var hurt := false              # can be hit by fighters (see Kit.article_hurt)
var hit_by := {}               # fighter index -> frame of the last hit on it
var shot := false               # a free flying shot: other kits may turn it back or hold it. The kit that spawns it sets this
var vars := {}
var alive := true
