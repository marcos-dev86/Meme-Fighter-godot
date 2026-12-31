class_name StageCameraConfig
extends Resource
## Ajustes da câmera de luta (estilo KOF). Edite data/stages/stage_camera.tres no Inspetor.

@export_group("Zoom")
@export var zoom_min := 0.82
@export var zoom_max := 1.18
## Distâncias entre os centros dos lutadores: até `near` usa zoom_max, em `reference` 1.0, a partir de `far` zoom_min.
@export var near_distance := 360.0
@export var reference_distance := 700.0
@export var far_distance := 1150.0
@export var zoom_speed := 5.0
## Mudanças de alvo menores que isto são ignoradas (evita o zoom ficar oscilando).
@export var zoom_dead_zone := 0.012

@export_group("Enquadramento")
@export var follow_speed := 8.0
## Folga lateral além dos corpos.
@export var side_margin := 60.0
## Folga acima da cabeça antes de a câmera subir num pulo.
@export var head_margin := 40.0
@export var max_rise := 80.0
@export var rise_speed := 6.0
## Os pés nunca ficam mais perto que isto da borda de baixo.
@export var floor_margin := 30.0
