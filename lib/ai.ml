(** AI 玩家模块实现 - 使用简单的贪心算法 *)

(** 计算两点之间的曼哈顿距离 *)
let manhattan_distance (x1, y1) (x2, y2) =
  abs (x1 - x2) + abs (y1 - y2)

(** 获取某个方向移动后的位置 *)
let get_next_position (x, y) direction =
  match direction with
  | Snake.Up -> (x, y - 1)
  | Snake.Down -> (x, y + 1)
  | Snake.Left -> (x - 1, y)
  | Snake.Right -> (x + 1, y)

(** 检查位置是否在边界内 *)
let in_bounds (x, y) config =
  x >= 0 && x < config.Game.width && y >= 0 && y < config.Game.height

(** 检查位置是否会撞到蛇身 *)
let hits_body pos body =
  List.mem pos body

let is_safe_direction state direction =
  let snake = Game.get_snake state in
  let config = Game.get_config state in
  let head = Snake.get_head snake in
  let new_pos = get_next_position head direction in
  let body = Snake.get_body snake in
  
  (* 检查是否会撞墙 *)
  if not (in_bounds new_pos config) then
    false
  (* 检查是否会撞到自己（不包括尾巴，因为尾巴会移动） *)
  else
    match List.rev body with
    | [] -> true
    | _tail :: rest -> not (hits_body new_pos (List.rev rest))

(** 获取所有可能的方向 *)
let all_directions = [Snake.Up; Snake.Down; Snake.Left; Snake.Right]

(** 选择最佳方向 *)
let next_move state =
  let snake = Game.get_snake state in
  let head = Snake.get_head snake in
  let food = Game.get_food state in
  let current_dir = Snake.get_direction snake in
  
  (* 获取所有安全的方向 *)
  let safe_directions = List.filter (is_safe_direction state) all_directions in
  
  match safe_directions with
  | [] -> current_dir  (* 无路可走，保持当前方向 *)
  | dirs ->
      (* 选择距离食物最近的方向 *)
      let scored_dirs = List.map (fun dir ->
        let new_pos = get_next_position head dir in
        let distance = manhattan_distance new_pos food in
        (dir, distance)
      ) dirs in
      
      (* 按距离排序，选择最短的 *)
      let sorted = List.sort (fun (_, d1) (_, d2) -> compare d1 d2) scored_dirs in
      match sorted with
      | (best_dir, _) :: _ -> best_dir
      | [] -> current_dir