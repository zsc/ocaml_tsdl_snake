(** 蛇的模块接口 *)

(** 方向类型 *)
type direction = Up | Down | Left | Right

(** 位置类型 *)
type position = int * int

(** 蛇的类型 *)
type t

(** 创建一个新的蛇，参数为初始位置 *)
val create : position -> t

(** 获取蛇的所有身体位置 *)
val get_body : t -> position list

(** 获取蛇头的位置 *)
val get_head : t -> position

(** 移动蛇，返回新的蛇状态。参数：蛇、方向、是否吃到食物 *)
val move : t -> direction -> bool -> t

(** 改变蛇的方向，如果方向有效则返回新的蛇 *)
val change_direction : t -> direction -> t

(** 获取蛇当前的方向 *)
val get_direction : t -> direction

(** 检查蛇是否撞到自己 *)
val check_self_collision : t -> bool

(** 检查蛇头是否在指定位置 *)
val head_at : t -> position -> bool