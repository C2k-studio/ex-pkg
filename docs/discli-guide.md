# discli: three examples

Replace `123456789012345678` with a channel ID that your bot may access. Set `DISCLI_TOKEN` first.

1. Read: `discli read 123456789012345678 -n 5` prints up to five recent messages.
2. Send: `discli send 123456789012345678 "Build finished"` sends one message.
3. Run a bot: `discli bot 123456789012345678 --prefix ? --reply "Ready"`. In that channel, `?ping` gets `pong`, and `?reply` gets `Ready`.

The bot reads only the named channel and stops with Ctrl-C. A dropped Gateway connection exits with code 1; start it again to reconnect.
