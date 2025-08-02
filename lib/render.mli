(** SDL 渲染模块接口 *)

(** 渲染器类型 *)
type t

(** 创建渲染器，参数为窗口标题、格子大小（像素）、游戏配置 *)
val create : string -> int -> Game.config -> (t, [`Msg of string]) result

(** 渲染游戏状态 *)
val render : t -> Game.state -> unit

(** 处理事件，返回输入的方向（如果有）和是否退出 *)
val handle_events : unit -> Snake.direction option * bool

(** 清理资源 *)
val cleanup : t -> unit