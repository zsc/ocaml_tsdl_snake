(** AI 玩家模块接口 *)

(** 计算下一步的方向 *)
val next_move : Game.state -> Snake.direction

(** 判断某个方向是否安全（不会立即撞墙或撞到自己） *)
val is_safe_direction : Game.state -> Snake.direction -> bool