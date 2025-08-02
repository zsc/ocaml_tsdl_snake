(** SDL 渲染模块实现 *)

open Tsdl

type t = {
  window : Sdl.window;
  renderer : Sdl.renderer;
  cell_size : int;
  config : Game.config;
}

let create title cell_size config =
  let ( let* ) = Result.bind in
  let* () = Sdl.init Sdl.Init.video in
  let window_w = config.Game.width * cell_size in
  let window_h = config.Game.height * cell_size in
  let* window = 
    Sdl.create_window ~w:window_w ~h:window_h title 
      Sdl.Window.windowed 
  in
  let* renderer = 
    Sdl.create_renderer ~index:(-1) ~flags:Sdl.Renderer.accelerated window 
  in
  Ok { window; renderer; cell_size; config }

let draw_cell renderer x y size color =
  let rect = Sdl.Rect.create ~x:(x * size) ~y:(y * size) ~w:size ~h:size in
  let r = Sdl.Color.r color in
  let g = Sdl.Color.g color in
  let b = Sdl.Color.b color in
  let a = Sdl.Color.a color in
  let _ = Sdl.set_render_draw_color renderer r g b a in
  let _ = Sdl.render_fill_rect renderer (Some rect) in
  ()

let render t state =
  let green = Sdl.Color.create ~r:0 ~g:255 ~b:0 ~a:255 in
  let red = Sdl.Color.create ~r:255 ~g:0 ~b:0 ~a:255 in
  
  (* 清屏 *)
  let _ = Sdl.set_render_draw_color t.renderer 0 0 0 255 in
  let _ = Sdl.render_clear t.renderer in
  
  (* 绘制网格背景 *)
  for x = 0 to t.config.Game.width - 1 do
    for y = 0 to t.config.Game.height - 1 do
      (* 画网格线效果 *)
      if (x + y) mod 2 = 0 then
        let gray = Sdl.Color.create ~r:20 ~g:20 ~b:20 ~a:255 in
        draw_cell t.renderer x y t.cell_size gray
    done
  done;
  
  (* 绘制蛇 *)
  let snake_body = Snake.get_body (Game.get_snake state) in
  List.iter (fun (x, y) -> 
    draw_cell t.renderer x y t.cell_size green
  ) snake_body;
  
  (* 绘制食物 *)
  let (food_x, food_y) = Game.get_food state in
  draw_cell t.renderer food_x food_y t.cell_size red;
  
  (* 显示游戏结束信息 *)
  if Game.is_game_over state then begin
    (* 半透明覆盖层 *)
    let overlay = Sdl.Color.create ~r:0 ~g:0 ~b:0 ~a:180 in
    let _ = Sdl.set_render_draw_blend_mode t.renderer Sdl.Blend.mode_blend in
    let r = Sdl.Color.r overlay in
    let g = Sdl.Color.g overlay in
    let b = Sdl.Color.b overlay in
    let a = Sdl.Color.a overlay in
    let _ = Sdl.set_render_draw_color t.renderer r g b a in
    let _ = Sdl.render_fill_rect t.renderer None in
    
    (* 显示 GAME OVER 文字（用方块拼出） *)
    let red = Sdl.Color.create ~r:255 ~g:0 ~b:0 ~a:255 in
    let center_x = t.config.Game.width / 2 in
    let center_y = t.config.Game.height / 2 in
    
    (* 简单的 "GAME OVER" 标志 *)
    for i = -4 to 4 do
      draw_cell t.renderer (center_x + i) (center_y - 2) t.cell_size red;
      draw_cell t.renderer (center_x + i) (center_y + 2) t.cell_size red
    done;
    for i = -2 to 2 do
      draw_cell t.renderer (center_x - 4) (center_y + i) t.cell_size red;
      draw_cell t.renderer (center_x + 4) (center_y + i) t.cell_size red
    done
  end;
  
  Sdl.render_present t.renderer

let handle_events () =
  let event = Sdl.Event.create () in
  let rec loop direction quit =
    if Sdl.poll_event (Some event) then
      match Sdl.Event.(enum (get event typ)) with
      | `Quit -> (direction, true)
      | `Key_down ->
          let keycode = Sdl.Event.(get event keyboard_keycode) in
          let new_dir = 
            match keycode with
            | k when k = Sdl.K.up -> Some Snake.Up
            | k when k = Sdl.K.down -> Some Snake.Down
            | k when k = Sdl.K.left -> Some Snake.Left
            | k when k = Sdl.K.right -> Some Snake.Right
            | k when k = Sdl.K.w -> Some Snake.Up
            | k when k = Sdl.K.s -> Some Snake.Down
            | k when k = Sdl.K.a -> Some Snake.Left
            | k when k = Sdl.K.d -> Some Snake.Right
            | _ -> direction
          in
          loop new_dir quit
      | _ -> loop direction quit
    else
      (direction, quit)
  in
  loop None false

let cleanup t =
  Sdl.destroy_renderer t.renderer;
  Sdl.destroy_window t.window;
  Sdl.quit ()