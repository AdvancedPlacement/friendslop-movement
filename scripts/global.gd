extends Node
#track where we want projectiles / objects to go in here.
const BALL = preload("res://scenes/environment/ball.tscn")
var username := ''
var forest: Node3D
var spawn_container: Node3D 

@rpc("any_peer")
func shoot_ball(pos, dir, force):
	var new_ball: RigidBody3D = BALL.instantiate()
	new_ball.position = pos + Vector3(0, 1, 0)
	spawn_container.add_child(new_ball, true) #need true at the end for unique entity
	new_ball.apply_central_impulse(dir * force)
