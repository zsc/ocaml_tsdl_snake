(** 游戏核心逻辑模块实现 *)

type config = {
  width : int;
  height : int;
  initial_speed : int;
}

type state = {
  snake : Snake.t;
  food : Snake.position;
  score : int;
  game_over : bool;
  config : config;
  speed : int;
}

let random_position config exclude_positions =
  let rec generate () =
    let pos = (Random.int config.width, Random.int config.height) in
    if List.mem pos exclude_positions then
      generate ()
    else
      pos
  in
  generate ()

let create config =
  Random.self_init ();
  let initial_snake_pos = (config.width / 2, config.height / 2) in
  let snake = Snake.create initial_snake_pos in
  let food = random_position config [initial_snake_pos] in
  {
    snake;
    food;
    score = 0;
    game_over = false;
    config;
    speed = config.initial_speed;
  }

let check_wall_collision (x, y) config =
  x < 0 || x >= config.width || y < 0 || y >= config.height

let update state direction_opt =
  if state.game_over then
    state
  else
    let direction = 
      match direction_opt with
      | Some dir -> dir
      | None -> Snake.get_direction state.snake
    in
    let eat_food = Snake.head_at state.snake state.food in
    let new_snake = Snake.move state.snake direction eat_food in
    let head_pos = Snake.get_head new_snake in
    
    let wall_collision = check_wall_collision head_pos state.config in
    let self_collision = Snake.check_self_collision new_snake in
    
    if wall_collision || self_collision then
      { state with game_over = true }
    else
      let new_food = 
        if eat_food then
          random_position state.config (Snake.get_body new_snake)
        else
          state.food
      in
      let new_score = if eat_food then state.score + 10 else state.score in
      let new_speed = 
        if eat_food && state.speed > 50 then
          state.speed - 5
        else
          state.speed
      in
      {
        state with
        snake = new_snake;
        food = new_food;
        score = new_score;
        speed = new_speed;
      }

let get_snake state = state.snake
let get_food state = state.food
let get_score state = state.score
let is_game_over state = state.game_over
let get_speed state = state.speed
let get_config state = state.config