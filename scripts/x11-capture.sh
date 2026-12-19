#!/usr/bin/env bash
# Pictures of what an X11 task puts on the screen, for the tasks with an
# x11-capture file. Their tests only build them, so this is what runs them:
# each starts on an X server of its own with no real display (Xvfb), the
# x11-capture file drives it and says when to take a picture, and the pictures
# become one PNG in the task, animated when there is more than one.
#
# Run by hand when a task's drawing changes, and commit the image it writes.
# Nothing in CI runs this or compares the images.
#
#   scripts/x11-capture.sh <slug>...
#
# An x11-capture file is bash, sourced with the display running. It sets:
#
#   image=<name>.png       the image to write, as <name>.png.expected
#   screen=<w>x<h>         the size of the screen
#
# and defines `scenario`, which can call:
#
#   start [arguments]      runs the program in the background
#   frame <ms> [<w>x<h>+<x>+<y>]
#                          takes a picture, shown for <ms>, of the screen or
#                          of one area of it
#   pointer_frame <ms>     takes a picture of the screen and draws the mouse
#                          pointer where it is, since xwd leaves it out
#   build <slug>           builds another task, and writes its program's path
#   step_frames <ms>       runs the program, taking a picture after each line
#                          it writes; the program is held at each line while
#                          the picture is taken
#
# Needs ghul, xvfb, x11-apps (xwd), imagemagick, strace for step_frames and xdotool
# for pointer_frame.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

for tool in ghul Xvfb xwd convert; do
    command -v "$tool" > /dev/null || { echo "x11-capture: $tool is not installed" >&2; exit 1; }
done

# Builds a task and writes the path of its program.
build() {
    local log
    log="$(cd "$root/tasks/$1" && ghul build --target llvm 2>&1)" || { echo "$log" >&2; return 1; }
    echo "$root/tasks/$1/out/llvm/$1"
}

start() {
    "$program" "$@" > "$work/output.txt" &
    sleep 1
}

frame() {
    local name
    name=$(printf 'frame-%03d' "$count")

    xwd -silent -root -display "$DISPLAY" -out "$work/$name.xwd"
    convert "xwd:$work/$name.xwd" ${2:+-crop "$2" +repage} -depth 8 -define png:color-type=2 "$work/$name.png"
    echo "$name.png $1" >> "$work/frames.txt"
    count=$((count + 1))
}

pointer_frame() {
    local X Y name
    eval "$(xdotool getmouselocation --shell)"
    name=$(printf 'frame-%03d' "$count")
    frame "$1"

    convert "$work/$name.png" -fill white -stroke black -draw \
        "translate $X,$Y polygon 0,0 0,16 4,12 7,19 10,18 7,11 12,11" \
        -depth 8 -define png:color-type=2 "$work/$name.png"
}

# The delay goes on the return of each write to standard output, so the
# program draws nothing more until the picture is taken. The program writes a
# line at a time only to a terminal, so `script` gives it one.
step_frames() {
    while IFS= read -r line; do
        echo "$line"
        sleep 0.2
        frame "$1"
    done < <(script -qfc "strace -f -qq -o /dev/null -e trace=write -e inject=write:delay_exit=600000 '$program'" /dev/null | tr -d '\r')
}

capture() (
    slug="$1"
    task="$root/tasks/$slug"
    work="$(mktemp -d)"
    count=0

    program="$(build "$slug")"

    source "$task/x11-capture"

    # A toolkit that finds a Wayland session draws there, on the real desktop.
    unset WAYLAND_DISPLAY
    export GDK_BACKEND=x11 QT_QPA_PLATFORM=xcb

    # -noreset keeps what a program left on the root window after it exits.
    # -displayfd has the server choose a free display number and write it.
    Xvfb -displayfd 3 -screen 0 "${screen}x24" -nolisten tcp -noreset 3> "$work/display" 2> "$work/xvfb.txt" &
    trap 'kill $(jobs -p) 2> /dev/null || true; rm -rf "$work"' EXIT

    until [ -s "$work/display" ]; do sleep 0.1; done
    DISPLAY=":$(cat "$work/display")"
    export DISPLAY

    scenario

    dotnet run --project "$root/tools/rosetta" -- animate "$work" "$task/$image.expected"
    echo "$slug: $count frame(s) in $image.expected"
)

for slug in "$@"; do
    capture "$slug"
done
