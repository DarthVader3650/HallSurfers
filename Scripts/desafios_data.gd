## Recurso de datos que define la metadata estática de un desafío del juego.
class_name DesafioData

extends Resource

@export var id: int
@export var titulo: String
@export_multiline() var descripcion: String
@export var categoria: Game.Category
@export var max_valor: int
