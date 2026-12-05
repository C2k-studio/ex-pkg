# simu86

Run a program on a simulated ARM64 CPU and look inside: step one instruction, registers, memory, break points, a report in words; boot a bare
program (`#target virt`) on an empty machine. The source, the engine `simu` and how to help: <https://github.com/C2k-studio/simu86>.

## Install
```
ex install simu86
curl -fsSL https://raw.githubusercontent.com/C2k-studio/ex-pkg/main/install.sh | sh -s simu86     # with curl
```

## A short lesson
1. `simu86 demo` (needs the compiler: `ex install jexcmp`).
2. `simu86`, then type `/` to see the commands: `/load my.jex`, `/step 5`, `/regs`, `/run`.
3. `simu86 stats my.jex` says what kinds of instructions your program did.

## Commands
| command | what it does |
|---|---|
| `simu86` | the prompt (`/load /run /step /regs /mem /break /stats /reset /info /demo /config /set /defaults /help /exit`) |
| `simu86 FILE [ARGS]` | run a `.jex` source or a static ARM64 program |
| `simu86 stats FILE` | run it and report |
| `/dir`, `/cd`, `/pwd` (at the prompt) | look for files |
| `simu86 boot KERNEL`, `/boot FILE` | run a raw kernel on the empty machine |
| `simu86 demo` / `config` / `set NAME VALUE` / `help` / `version` | |

**License:** Mozilla Public License 2.0.
