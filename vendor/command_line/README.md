# command_line: the same commands in every Blood program

A program that uses this library can start itself, stop, and say whether it runs. Every program has the same words and exit codes.

```blood
pub fn main() -> u8 {
    provide { std.sys.Host, std.tasks.PoolTasks } {
        let args = std.os.args()
        if command_line.standard(command_line.About { name: NAME, version: VERSION, line: ABOUT, commit: COMMIT, own: OWN }, args) is .Some(code) { return code }
        if args == ["--server"] { provide { std.sys.Signals.Live } { serve() } } else { call(args) }
    }
}
```

`standard` does the standard words, and gives nothing back when the program has to do it: `--server`, a window, or a word of its own.

| Word | What it does |
|---|---|
| `--start` `--stop` `--restart` | start waits until it answers, stop until it is gone |
| `--status` `--list` `--logs` `--health` | does it run, what runs of this program, what it wrote, is it well |
| `--register` `--delete` | in and out of hero_proc |
| `--server` | the server in the foreground. The program does this itself |
| `--debug [NAME] [--visible]` | only with `window: true`: a window that tests and agents can see and use |

Exit codes: 0 good, 1 failed, 2 wrong command, 3 for `--status` when it does not run.

## Where it runs

**Under hero_proc. When that does not answer, in `screen`.** `--status` and `--list` say which. `--start --screen` takes screen in any case.

| | hero_proc | screen |
|---|---|---|
| starts again after a failure | yes | **no** |
| starts again after a reboot | when hero_proc is set up so | **no** |
| log | `hero_proc service logs NAME` | `$PATH_VAR/command_line/NAME.log`, new at each start |
| look at it | | `screen -r blood.NAME` |

A program in screen stays there until it is restarted, also when hero_proc comes back.

## Windows

This library knows the word `--debug` and starts such a window, under the name `ui_NAME`. What makes the window visible to tests is the library `ui_debug` of `blood_office`. They are apart because `ui_debug` needs Blood's `ui`, and a service without a window should not. Such a service refuses `--debug`.

## To start another program

`keeper.blood` is for that: `start_and_wait(Work { .. }, keeper())`, `find`, `stop`, `remove`, `log_of`.

`make command-line` tests all of this with a real program. Tested on Linux.
