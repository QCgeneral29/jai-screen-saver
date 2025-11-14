#import "Basic";
#import "System";
#import "String";
#import "Math";
#import "Random";
#import "Window_Creation";
#import "GL";
Input   :: #import "Input";
Simp    :: #import "Simp";

base_dir: string;

window: Window_Type;
saved_window_info: Saved_Window_Info;
is_fullscreen := true;
image: Simp.Texture;

WIDTH :: 400;
HEIGHT :: 400;
window_width : s32 = WIDTH;
window_height: s32 = HEIGHT;
should_quit := false;

// For background
red := .0;
green := .0;
blue := .0;

main :: () {
    #if OS == .WINDOWS {
        Windows :: #import "Windows";
        Windows.SetProcessDPIAware();

        // Windows is very bad at thread-switching by default unless you do this. Sad.(?)
        Windows.timeBeginPeriod(1);
    }

    // IDK what an OUNCE is.
    #if OS == .OUNCE {
        base_dir = copy_string(fs.mount_rom());
    } else {
        path := path_strip_filename(get_path_of_running_executable());
        set_working_directory(path);
        base_dir = ".";
    }
    
    WANTED_MSAA :: 8;
    window = create_window(width=WIDTH, height=HEIGHT, "Screen Saver", wanted_msaa=WANTED_MSAA);
    
    // On other operating systems, the MSAA value needs to be passed to *_create_context, so we
    // need to have an extra step here if you want MSAA.
    msaa := Simp.prepare_window(window, wanted_msaa = WANTED_MSAA);
    log("Wanted MSAA: %\nChosen MSAA: %", WANTED_MSAA, msaa);

    // Actual render size in pixels can be different from the window dimensions we specified above (for example on high-resolution displays on macOS/iOS).
    window_width, window_height = Simp.get_render_dimensions(window);

    Simp.set_render_target(window);

    loadImageSuccess := Simp.texture_load_from_file(*image, tprint("%/dvd.png", base_dir));
    assert(loadImageSuccess);

    // Simp has an argument for vsync in swap_buffers, but I don't believe it is implemented yet -Landen 11/4/2025
    wglSwapIntervalEXT(1);
    // Run this once, as we usually want to start in fullscreen.
    toggle_fullscreen(window, is_fullscreen, *saved_window_info);

    while !should_quit {
        Input.update_window_events();

        for Input.get_window_resizes() {
            Simp.update_window((it.window));

            if it.window == window {
                should_reinit := (it.width != window_width) || (it.height != window_height);
            
                window_width = it.width;
                window_height = it.height;
                
                // NOTE: reinit other things if needed. e.g. fonts.
            }
        }

        for event : Input.events_this_frame {
            if event.type == .QUIT {
                should_quit = true;
                break;
            } 
            if event.type == .KEYBOARD && event.key_pressed {
                if event.key_code == {
                    case .ESCAPE;
                        should_quit = true;
                    case #char "F";
                        is_fullscreen = !is_fullscreen;
                        toggle_fullscreen(window, is_fullscreen, *saved_window_info);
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

        draw_one_frame();
        //sleep_milliseconds(10);
        reset_temporary_storage();
    }
}

xVel := 100.0;
yVel := 100.0;
xPos := 0.0;
yPos := 0.0;
color : Vector4 = .{1.0, 1.0, 1.0, 1.0};
last_time := 0.0;
draw_one_frame :: () {
    Simp.clear_render_target(red, green, blue, 1);

    // Render image
    if image.width && image.height {
        Simp.set_shader_for_images(*image);
        Simp.immediate_begin();
        
        // Calculate image size
        w := cast(float) window_width;
        h := cast(float) window_height;
        max_width := w * 0.25;
        aspect_ratio := max_width / image.width;
        max_height := image.height * aspect_ratio;

        // Move the quad
        now := seconds_since_init();
        delta := cast(float32)(now - last_time);

        xPos = xPos + (xVel * delta * aspect_ratio);
        yPos = yPos + (yVel * delta * aspect_ratio);

        if xPos + max_width > w {
            xVel = xVel * -1;
            xPos = w - max_width;
            random_color();
        } 
        if yPos + max_height > h {
            yVel = yVel * -1;
            yPos = h - max_height;
            random_color();
        }
        if xPos < 0 {
            xVel = xVel * -1;
            xPos = 0;
            random_color();
        }
        if yPos < 0  {
            yVel = yVel * -1;
            yPos = 0;
            random_color();
        }

        Simp.immediate_quad(
            .{0 + xPos        , 0 + yPos}, 
            .{max_width + xPos, 0 + yPos}, 
            .{max_width + xPos, max_height + yPos}, 
            .{0 + xPos        , max_height + yPos},
            color, color, color, color
        );
        // I don't know what this does.
        Simp.immediate_flush();
    }

    last_time = cast(float32)seconds_since_init();
    Simp.swap_buffers(window);
}

random_color :: () {
    color = .{
        random_get_zero_to_one(),
        random_get_zero_to_one(),
        random_get_zero_to_one(),
        1.0
    };
}

#run {
    #if OS == .WINDOWS {
        WR :: #import "Windows_Resources";
        WR.disable_runtime_console();
    }
}
