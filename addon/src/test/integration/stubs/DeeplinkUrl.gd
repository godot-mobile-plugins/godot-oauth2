#
# © 2026-present https://github.com/cengiz-pz
#

# Minimal stand-in for the DeeplinkUrl class of the Deeplink plugin. Declares only what OAuth2.gd uses.
class_name DeeplinkUrl extends RefCounted

var _query: String
var _fragment: String


func _init(a_query: String = "", a_fragment: String = "") -> void:
	_query = a_query
	_fragment = a_fragment


func get_query() -> String:
	return _query


func get_fragment() -> String:
	return _fragment
