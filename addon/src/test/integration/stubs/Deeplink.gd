#
# © 2026-present https://github.com/cengiz-pz
#

# Minimal stand-in for the Deeplink node of the Deeplink plugin, which the OAuth2 node depends on
# but which is not part of this plugin. Declares only what OAuth2.gd uses.
class_name Deeplink extends Node

signal deeplink_received(url: DeeplinkUrl)
