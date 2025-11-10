#import "Basic";
//#import "String";
#import "Window_Creation";
Input   :: #import "Input";
Simp    :: #import "Simp";
Unicode :: #import "Unicode";

WIDTH :: 200;
HEIGHT :: 200;
should_quit := false;

main :: () {
    print("Hello Sailor!");
    
    window := create_window(width=WIDTH, height=HEIGHT, "Screen Saver.exe");
    Simp.set_render_target(window);

    red := .0;
    green := .0;
    blue := .0;

    while !should_quit {
        reset_temporary_storage();
        Input.update_window_events();

        // TODO: Handle window resizes

        for event : Input.events_this_frame {
            if event.type == .QUIT {
                should_quit = true;
                break;
            } 
            if event.type == .KEYBOARD && event.key_pressed {
                if event.key_code == {
                    case .ESCAPE;
                        should_quit = true;
                    case #char "Q";
                        red = red + .1;
                        if red > 1 then red = 1;
                    case #char "A";
                        red = red - .1;
                        if red < 0 then red = 0;
                    case #char "W";
                        green = green + .1;
                        if green > 1 then green = 1;
                    case #char "S";
                        green = green - .1;
                        if green < 0 then green = 0;
                    case #char "E";
                        blue = blue + .1;
                        if blue > 1 then blue = 1;
                    case #char "D";
                        blue = blue - .1;
                        if blue < 0 then blue = 0;
                }
            }
        }

        Simp.clear_render_target(red, green, blue, 1);
        Simp.swap_buffers(window);
    }
}