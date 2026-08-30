extends Node

const save_path = "user://data_users.json"
var users_data: Array[UserData]
var current_user_id: int
var player_speed: int
var cantidad_obstaculos: int
var nivel_volumen: int
var grado_de_flexion: int
var tiempo_sesion: float
var numero_intentos: int

func _ready() -> void:
	load_game()
	player_speed = 10
	cantidad_obstaculos = 10
	grado_de_flexion = 45
	tiempo_sesion = 10.0
	numero_intentos = 3
	#current_user_id = 1
	#var user: UserData = UserData.new()
	#user.id = 1
	#user.name = "Juan"
	#user.monedas = 10000
	#user.skins_id = [1]
	#user.banners_id = [1]
	#users_data.push_back(user)
	#save_game()

class UserData: 
	var id: int
	var name: String = "COANIQUEM"
	var monedas: int = 0
	var skins_id: Array[int]
	var banners_id: Array[int]
	static func from_dicc(dicc: Dictionary) -> UserData:
		var user_data = UserData.new()
		user_data.id = dicc.id
		user_data.name = dicc.name
		user_data.monedas = dicc.monedas
		user_data.skins_id.assign(dicc.skins_id)
		user_data.banners_id.assign(dicc.banners_id)
		return user_data
	func to_dicc() -> Dictionary:
		return {
			"id": id,
			"name": name,
			"monedas": monedas,
			"skins_id": skins_id,
			"banners_id": banners_id
		}

func load_game() -> void:
	if not FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.WRITE)
		file.close()
		
	var file = FileAccess.open(save_path, FileAccess.READ)
	var array = JSON.parse_string(file.get_as_text())
	file.close()
	
	for data in array:
		users_data.push_back(UserData.from_dicc(data))
	
func save_game() -> void:
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	var users = []
	for user in users_data:
		users.push_back(user.to_dicc())
	file.store_string(JSON.stringify(users))
	file.close()
	
func get_current_user() -> UserData:
	for user in users_data:
		if user.id == current_user_id:
			return user
	return UserData.new()
	
func comprar(tipo_elemento: String, id_elemento:int, valor_elemento: int, user: UserData) -> void:
	user.monedas -= valor_elemento
	if tipo_elemento == "Skin":
		user.skins_id.append(id_elemento)
	elif tipo_elemento == "Banner":
		user.banners_id.append(id_elemento)
	
