# alarm

A timer and an alarm clock for the terminal. It goes on in the background when you close the terminal.

```
alarm 10m tea            in 10 minutes
alarm 1h30m break        units: s m h d
alarm 07:30 wake up      at the next 07:30 (local time)
alarm ls                 the alarms that wait, and the time left
alarm cancel 2           stop one (or: alarm cancel all)
```

When the time comes, in the app of exshell you get a notification and two vibrations; in another terminal a line goes to `~/.local/share/alarm/fired.log`. An alarm is lost when the phone restarts. License: MPL-2.0.
