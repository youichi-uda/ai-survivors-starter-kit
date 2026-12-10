class_name WaveEntry
extends Resource
## One spawn rule: between start_time and end_time, spawn `batch` enemies every
## `spawn_interval` seconds. Rules overlap freely. Add a .tres in res://data/waves/.

@export var enemy: EnemyData
## Seconds since the run started.
@export var start_time: float = 0.0
## 0 = until the end of the run.
@export var end_time: float = 0.0
## Must be >= 0.05 (tests enforce it).
@export var spawn_interval: float = 1.0
@export var batch: int = 1
