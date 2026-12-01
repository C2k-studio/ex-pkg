# top

The running programs by CPU or memory. Live, on a screen of its own: when you leave with `q`, the screen you had comes back.

```
top            live (c: by cpu, m: by memory, p: by pid, q: leave)
top -n 1       one list
top -d 5       a list every 5 seconds
```

Android shows only your own programs. License: MPL-2.0.

## Install
```
ex install top
curl -fsSL https://raw.githubusercontent.com/J2k-studio/ex-pkg/main/install.sh | sh -s top     # with curl
```

## A short lesson
1. `top` shows the busiest programs.
2. Press `q` to leave.
