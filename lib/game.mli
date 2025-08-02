(** 游戏核心逻辑模块接口 *)

(** 游戏状态类型 *)
type state

(** 游戏配置 *)
type config = {
  width : int;    (** 游戏区域宽度（格子数） *)
  height : int;   (** 游戏区域高度（格子数） *)
  initial_speed : int;  (** 初始速度（毫秒/帧） *)
}

(** 创建新游戏，参数为游戏配置 *)
val create : config -> state

(** 更新游戏状态，参数为当前状态和输入的方向（可选） *)
val update : state -> Snake.direction option -> state

(** 获取蛇 *)
val get_snake : state -> Snake.t

(** 获取食物位置 *)
val get_food : state -> Snake.position

(** 获取当前分数 *)
val get_score : state -> int

(** 检查游戏是否结束 *)
val is_game_over : state -> bool

(** 获取游戏速度（毫秒/帧） *)
val get_speed : state -> int

(** 获取游戏配置 *)
val get_config : state -> config