(** AI 玩家模块实现 - 使用 Expectimax 树搜索 *)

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

(** 计算可到达的空格数（用于评估生存空间） *)
let count_reachable_cells state =
  let config = Game.get_config state in
  let snake_body = Snake.get_body (Game.get_snake state) in
  let head = Snake.get_head (Game.get_snake state) in
  
  let visited = ref [head] in
  let queue = ref [head] in
  
  while !queue <> [] do
    match !queue with
    | [] -> ()
    | current :: rest ->
        queue := rest;
        List.iter (fun dir ->
          let next_pos = get_next_position current dir in
          if in_bounds next_pos config && 
             not (List.mem next_pos !visited) &&
             not (List.mem next_pos snake_body) then begin
            visited := next_pos :: !visited;
            queue := next_pos :: !queue
          end
        ) all_directions
  done;
  
  List.length !visited

(** 计算到边界的最小距离 *)
let distance_to_walls (x, y) config =
  let dist_left = x in
  let dist_right = config.Game.width - 1 - x in
  let dist_top = y in
  let dist_bottom = config.Game.height - 1 - y in
  min (min dist_left dist_right) (min dist_top dist_bottom)

(** 计算中心性得分（越靠近中心越高） *)
let center_score (x, y) config =
  let center_x = float_of_int config.Game.width /. 2.0 in
  let center_y = float_of_int config.Game.height /. 2.0 in
  let dx = float_of_int x -. center_x in
  let dy = float_of_int y -. center_y in
  let max_dist = sqrt (center_x *. center_x +. center_y *. center_y) in
  let dist = sqrt (dx *. dx +. dy *. dy) in
  (max_dist -. dist) /. max_dist

(** 评估游戏状态的分数 - 优化版本 *)
let evaluate_state state =
  if Game.is_game_over state then
    -10000.0
  else
    let snake = Game.get_snake state in
    let head = Snake.get_head snake in
    let food = Game.get_food state in
    let config = Game.get_config state in
    let body = Snake.get_body snake in
    let body_length = List.length body in
    
    (* 基础指标 *)
    let game_score = float_of_int (Game.get_score state) in
    let food_dist = float_of_int (manhattan_distance head food) in
    let wall_dist = float_of_int (distance_to_walls head config) in
    let center_bonus = center_score head config in
    
    (* 动态权重：随着蛇变长，生存空间变得更重要 *)
    let length_factor = float_of_int body_length /. float_of_int (config.Game.width * config.Game.height) in
    
    (* 策略1：初期（蛇短）- 积极追逐食物 *)
    if body_length < 10 then
      game_score *. 100.0                    (* 游戏得分权重高 *)
      -. food_dist *. 2.0                    (* 食物距离惩罚大 *)
      +. wall_dist *. 1.0                    (* 边界距离小权重 *)
      +. center_bonus *. 5.0                 (* 保持在中心附近 *)
    
    (* 策略2：中期（蛇中等）- 平衡生存和得分 *)
    else if body_length < 30 then
      game_score *. 100.0                    (* 游戏得分依然重要 *)
      -. food_dist *. 1.0                    (* 食物距离惩罚适中 *)
      +. wall_dist *. 3.0                    (* 边界距离权重增加 *)
      +. center_bonus *. 10.0                (* 更倾向于中心 *)
      +. (if wall_dist < 2.0 then -20.0 else 0.0)  (* 避免太靠近墙 *)
    
    (* 策略3：后期（蛇长）- 优先生存 *)
    else
      game_score *. 100.0                    (* 游戏得分基础权重 *)
      -. food_dist *. 0.5                    (* 食物距离惩罚很小 *)
      +. wall_dist *. 5.0                    (* 边界距离权重很高 *)
      +. center_bonus *. 20.0                (* 强烈倾向于中心 *)
      +. (if wall_dist < 3.0 then -50.0 else 0.0)  (* 严格避免靠近墙 *)
      -. length_factor *. 100.0              (* 考虑空间占用率 *)

(** Expectimax 树搜索 *)
let rec expectimax state depth is_max_node =
  if depth = 0 || Game.is_game_over state then
    let base_score = evaluate_state state in
    let body_length = List.length (Snake.get_body (Game.get_snake state)) in
    let reachable = float_of_int (count_reachable_cells state) in
    (* 可达空间奖励根据蛇的长度动态调整 *)
    let space_bonus = 
      if body_length < 10 then
        reachable *. 0.5  (* 短蛇时空间不太重要 *)
      else if body_length < 30 then
        reachable *. 2.0  (* 中等长度时空间比较重要 *)
      else
        reachable *. 5.0  (* 长蛇时空间非常重要 *)
    in
    base_score +. space_bonus
  else if is_max_node then
    (* Max 节点：选择最佳方向 *)
    let valid_dirs = List.filter (is_safe_direction state) all_directions in
    if valid_dirs = [] then
      -1000.0
    else
      List.fold_left (fun best_score dir ->
        let new_state = Game.update state (Some dir) in
        let score = expectimax new_state (depth - 1) false in
        max best_score score
      ) (-. infinity) valid_dirs
  else
    (* Chance 节点：计算期望值（食物可能在任何位置） *)
    let new_state = Game.update state None in
    if Game.is_game_over new_state then
      -1000.0
    else
      (* 简化：只考虑当前状态继续搜索 *)
      expectimax new_state (depth - 1) true

(** 检查某个方向是否会导致死胡同 *)
let leads_to_dead_end state direction =
  let new_state = Game.update state (Some direction) in
  if Game.is_game_over new_state then
    true
  else
    let reachable = count_reachable_cells new_state in
    let body_length = List.length (Snake.get_body (Game.get_snake new_state)) in
    reachable < body_length * 2  (* 如果可达空间小于身长的2倍，认为是死胡同 *)

(** 选择最佳方向 *)
let next_move state =
  let snake = Game.get_snake state in
  let current_dir = Snake.get_direction snake in
  let body_length = List.length (Snake.get_body snake) in
  
  (* 获取所有安全的方向 *)
  let safe_directions = List.filter (is_safe_direction state) all_directions in
  
  match safe_directions with
  | [] -> current_dir  (* 无路可走，保持当前方向 *)
  | [single] -> single (* 只有一个方向可走 *)
  | dirs ->
      (* 过滤掉会导致死胡同的方向 *)
      let non_dead_end_dirs = 
        if body_length > 5 then  (* 只有蛇足够长时才检查死胡同 *)
          List.filter (fun dir -> not (leads_to_dead_end state dir)) dirs
        else
          dirs
      in
      
      (* 如果所有方向都是死胡同，退回到原始安全方向 *)
      let final_dirs = if non_dead_end_dirs = [] then dirs else non_dead_end_dirs in
      
      (* 使用 Expectimax 评估每个方向 *)
      let scored_dirs = List.map (fun dir ->
        let new_state = Game.update state (Some dir) in
        (* 根据蛇的长度动态调整搜索深度 *)
        let search_depth = 
          if body_length < 10 then 4      (* 短蛇可以看更远 *)
          else if body_length < 30 then 3  (* 中等长度适中深度 *)
          else 2                           (* 长蛇减少深度提高响应速度 *)
        in
        let score = expectimax new_state search_depth false in
        (dir, score)
      ) final_dirs in
      
      (* 选择得分最高的方向 *)
      let sorted = List.sort (fun (_, s1) (_, s2) -> compare s2 s1) scored_dirs in
      match sorted with
      | (best_dir, _) :: _ -> best_dir
      | [] -> current_dir