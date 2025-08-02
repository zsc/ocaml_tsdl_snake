(** 蛇的模块实现 *)

type direction = Up | Down | Left | Right

type position = int * int

type t = {
  body : position list;
  direction : direction;
}

let create initial_pos =
  { body = [initial_pos]; direction = Right }

let get_body snake = snake.body

let get_head snake = 
  match snake.body with
  | [] -> failwith "蛇的身体不能为空"
  | head :: _ -> head

let get_direction snake = snake.direction

let opposite_direction = function
  | Up -> Down
  | Down -> Up
  | Left -> Right
  | Right -> Left

let change_direction snake new_dir =
  if new_dir = opposite_direction snake.direction then
    snake
  else
    { snake with direction = new_dir }

let move_position (x, y) = function
  | Up -> (x, y - 1)
  | Down -> (x, y + 1)
  | Left -> (x - 1, y)
  | Right -> (x + 1, y)

let move snake dir eat_food =
  let snake_with_dir = change_direction snake dir in
  let new_head = move_position (get_head snake_with_dir) snake_with_dir.direction in
  let new_body = 
    if eat_food then
      new_head :: snake_with_dir.body
    else
      match List.rev snake_with_dir.body with
      | [] -> failwith "蛇的身体不能为空"
      | _ :: tail -> new_head :: List.rev tail
  in
  { snake_with_dir with body = new_body }

let check_self_collision snake =
  match snake.body with
  | [] | [_] -> false
  | head :: tail -> List.mem head tail

let head_at snake pos =
  get_head snake = pos