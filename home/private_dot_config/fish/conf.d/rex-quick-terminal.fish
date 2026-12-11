status is-interactive; or return
set -q REX_BLOCK; or return

# Set by the toggle_quick_terminal action in rex/init.lua: time, directory, then
# the quick terminal's blocks.
function __rex_quick_terminal_cd --on-variable __rex_quick_terminal_cd
    set -l request $__rex_quick_terminal_cd
    contains -- $REX_BLOCK $request[3..-1]; or return
    # A shell running a program sees the change only after the program exits.
    test (math (date +%s) - $request[1]) -le 5; or return
    cd $request[2]; and commandline -f repaint
end
