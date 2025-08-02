(** 贪吃蛇游戏主程序 *)

open Tsdl
open Tsdl_snake

let game_config = Game.{
  width = 20;
  height = 20;
  initial_speed = 200;
}

let cell_size = 30

let run ai_mode =
  match Render.create "贪吃蛇游戏" cell_size game_config with
  | Error (`Msg msg) -> 
      Printf.eprintf "初始化失败: %s\n" msg;
      exit 1
  | Ok renderer ->
      let rec game_loop state last_time =
        let current_time = Sdl.get_ticks () in
        let (input_dir, quit) = Render.handle_events () in
        
        if quit then
          ()
        else
          let state' = 
            if Int32.sub current_time last_time >= Int32.of_int (Game.get_speed state) then
              let dir = 
                if ai_mode then
                  Some (Ai.next_move state)
                else
                  input_dir
              in
              (Game.update state dir, current_time)
            else
              (state, last_time)
          in
          let (new_state, new_time) = state' in
          Render.render renderer new_state;
          
          if Game.is_game_over new_state then begin
            Printf.printf "游戏结束！最终得分: %d\n" (Game.get_score new_state);
            (* 等待用户按键退出 *)
            let rec wait_quit () =
              let (_, quit) = Render.handle_events () in
              if quit then () else (Sdl.delay 100l; wait_quit ())
            in
            wait_quit ()
          end else
            game_loop new_state new_time
      in
      
      let initial_state = Game.create game_config in
      game_loop initial_state (Sdl.get_ticks ());
      Render.cleanup renderer

let () = 
  let ai_mode = 
    Array.length Sys.argv > 1 && Sys.argv.(1) = "--ai"
  in
  if ai_mode then
    Printf.printf "启动 AI 模式\n";
  run ai_mode