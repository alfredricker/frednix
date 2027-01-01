{ config, lib, ... }:

# Eden (Switch emulator) mappings for the Xbox Series X|S controller over USB.
#
# Two input profiles, selectable in Emulation → Configure → Controls:
#   xbox-labels     A is A, B is B, X is X, Y is Y, matching on-screen prompts
#   xbox-positions  buttons sit where they do on a Switch pad (Xbox A = Switch B)
#
# Profiles are read-only links. Eden rewrites qt-config.ini itself, so that is
# only created (using xbox-labels) when missing. To apply changes made here,
# load the profile again in Eden.
let
  # SDL's ID for the pad over USB (045e:0b12), name CRC zeroed as Eden does.
  # Bluetooth (xpadneo) gives another ID: remap in Eden if you go wireless.
  pad = "engine:sdl,guid:030000005e040000120b000009050000,port:0";

  button = n: "${pad},button:${toString n}";
  hat = direction: "${pad},hat:0,direction:${direction}";
  # Triggers rest at -1, so 0.2 fires a little past a half pull.
  trigger = axis: "${pad},axis:${toString axis},threshold:0.2,invert:+";
  stick =
    x: y:
    "${pad},axis_x:${toString x},axis_y:${toString y},invert_x:+,invert_y:+,deadzone:0.15,range:0.95";

  common = {
    button_l = button 4;
    button_r = button 5;
    button_zl = trigger 2;
    button_zr = trigger 5;
    button_minus = button 6; # View
    button_plus = button 7; # Menu
    button_home = button 8; # Xbox
    button_screenshot = button 11; # Share
    button_lstick = button 9;
    button_rstick = button 10;
    button_dup = hat "up";
    button_ddown = hat "down";
    button_dleft = hat "left";
    button_dright = hat "right";
    # Only used when Eden emulates a single sideways Joy-Con.
    button_slleft = button 4;
    button_srleft = button 5;
    button_slright = button 4;
    button_srright = button 5;
    lstick = stick 0 1;
    rstick = stick 3 4;
  };

  labels = common // {
    button_a = button 0;
    button_b = button 1;
    button_x = button 2;
    button_y = button 3;
  };

  positions = common // {
    button_a = button 1;
    button_b = button 0;
    button_x = button 3;
    button_y = button 2;
  };

  # Without "\default=false" Eden ignores the value and uses the keyboard.
  toIni =
    prefix: mapping:
    "[Controls]\n"
    + lib.concatStrings (
      lib.mapAttrsToList (name: value: ''
        ${prefix}${name}\default=false
        ${prefix}${name}="${value}"
      '') mapping
    );

  initialConfig = builtins.toFile "eden-qt-config.ini" (toIni "player_0_" labels);
  configFile = "${config.xdg.configHome}/eden/qt-config.ini";
in
{
  xdg.configFile."eden/input/xbox-labels.ini".text = toIni "" labels;
  xdg.configFile."eden/input/xbox-positions.ini".text = toIni "" positions;

  home.activation.edenInitialConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${configFile}" ]; then
      run install -Dm644 ${initialConfig} "${configFile}"
    fi
  '';
}
