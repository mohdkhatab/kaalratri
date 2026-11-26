extends Node
## Real ENet peer management for LAN / internet co-op. Host is authoritative for
## mission state. This is the offline-first network layer (see docs for Nakama notes).

signal connection_failed
signal connected_ok
signal server_disconnected
signal lobby_changed
signal chat_message(from_id: int, from_name: String, text: String)
signal player_list_changed
signal remote_transform(peer_id: int, pos: Vector3, rot: float)
signal session_started(chapter: int)

const DEFAULT_PORT := 24671
const MAX_PLAYERS := 4

var peer: ENetMultiplayerPeer = null
var players: Dictionary = {}
var is_host := false
var local_name := "Arjun"
var lobby_status := "offline"   # offline | hosting | connected


func host(port: int = DEFAULT_PORT, player_name: String = "Arjun") -> Error:
	close()
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(port, MAX_PLAYERS)
	if err != OK:
		connection_failed.emit("Could not open port %d (%s)" % [port, error_string(err)])
		peer = null
		return err
	multiplayer.multiplayer_peer = peer
	is_host = true
	local_name = player_name
	lobby_status = "hosting"
	players = {1: {"name": player_name, "ready": false}}
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	lobby_changed.emit()
	return OK


func join(address: String, port: int = DEFAULT_PORT, player_name: String = "Meera") -> Error:
	close()
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err != OK:
		connection_failed.emit("Could not reach %s:%d (%s)" % [address, port, error_string(err)])
		peer = null
		return err
	multiplayer.multiplayer_peer = peer
	is_host = false
	local_name = player_name
	lobby_status = "connecting"
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_connect_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	lobby_changed.emit()
	return OK


func close() -> void:
	if peer != null:
		peer.close()
		peer = null
	multiplayer.multiplayer_peer = null
	players.clear()
	lobby_status = "offline"
	is_host = false
	lobby_changed.emit()


func _on_connected() -> void:
	lobby_status = "connected"
	connected_ok.emit()
	register_player.rpc_id(1, local_name)
	lobby_changed.emit()


func _on_connect_failed() -> void:
	lobby_status = "offline"
	connection_failed.emit("Connection failed. Check the IP and that the host is running.")
	close()


func _on_server_disconnected() -> void:
	lobby_status = "offline"
	server_disconnected.emit()
	close()


func _on_peer_connected(id: int) -> void:
	if is_host:
		players[id] = {"name": "Player %d" % id, "ready": false}
		_broadcast_lobby()


func _on_peer_disconnected(id: int) -> void:
	players.erase(id)
	if is_host:
		_broadcast_lobby()
	player_list_changed.emit()


@rpc("any_peer", "call_remote", "reliable")
func register_player(p_name: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if id == 0:
		id = 1
	if not is_host:
		return
	players[id] = {"name": p_name.left(24), "ready": false}
	_broadcast_lobby()
	_sync_lobby.rpc(players)


@rpc("authority", "call_remote", "reliable")
func _sync_lobby(data: Dictionary) -> void:
	players = data
	player_list_changed.emit()
	lobby_changed.emit()


func _broadcast_lobby() -> void:
	if is_host:
		_sync_lobby.rpc(players)
	player_list_changed.emit()
	lobby_changed.emit()


func set_ready(state: bool) -> void:
	var id := multiplayer.get_unique_id()
	if players.has(id):
		players[id]["ready"] = state
		if is_host:
			_broadcast_lobby()
		else:
			_set_ready_server.rpc_id(1, state)


@rpc("any_peer", "call_remote", "reliable")
func _set_ready_server(state: bool) -> void:
	if not is_host:
		return
	var id := multiplayer.get_remote_sender_id()
	if players.has(id):
		players[id]["ready"] = state
		_broadcast_lobby()


func send_chat(text: String) -> void:
	text = text.strip_edges().left(240)
	if text.is_empty():
		return
	if multiplayer.multiplayer_peer == null:
		return
	_receive_chat.rpc(local_name, text)


@rpc("any_peer", "call_local", "reliable")
func _receive_chat(from_name: String, text: String) -> void:
	chat_message.emit(multiplayer.get_remote_sender_id(), from_name, text)


func player_count() -> int:
	return players.size()


func start_session(chapter: int) -> void:
	if not is_host:
		return
	if multiplayer.multiplayer_peer == null:
		return
	start_session_client.rpc(chapter)
	GameState.profile["chapter"] = chapter
	GameState.profile["position_chapter"] = -1
	get_tree().change_scene_to_file("res://scenes/game_world.tscn")


@rpc("authority", "call_remote", "reliable")
func start_session_client(chapter: int) -> void:
	GameState.profile["chapter"] = chapter
	GameState.profile["position_chapter"] = -1
	GameState.profile["mission_step"] = -1
	GameState.profile["position"] = []
	session_started.emit(chapter)
	get_tree().change_scene_to_file("res://scenes/game_world.tscn")


@rpc("any_peer", "call_remote", "unreliable_ordered")
func sync_transform(pos: Vector3, rot: float) -> void:
	remote_transform.emit(multiplayer.get_remote_sender_id(), pos, rot)


func leave_to_menu() -> void:
	close()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
