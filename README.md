<table align="right"><tr><td align="center">
<img src="demo.gif" width="300" alt="Drawing of a laptop keyboard that lights up three times"><br>
<sub>A drawing of the effect, not a recording</sub>
</td></tr></table>

# qwerty-wink

Your Mac keyboard winks at you 3 times when a job is done.

## Run it

You need a Mac with a backlit keyboard, and the Xcode command line tools.

```bash
git clone https://github.com/03shraddha/qwerty-wink.git
cd qwerty-wink
make
./qwerty-wink
```

Use `./qwerty-wink 5` for 5 blinks. The limit is 10.

## Blink when Claude Code finishes

Add this to `~/.claude/settings.json`, with your own path. Claude Code then runs it each time it finishes a reply.

```json
{
  "hooks": {
    "Stop": [
      { "hooks": [{ "type": "command", "command": "/path/to/qwerty-wink/qwerty-wink" }] }
    ]
  }
}
```

## Good to know

- It works on the built-in keyboard only.
- It uses a private Apple API, so a macOS update can break it. Tested on an M5 Pro MacBook with macOS 26.5.
- It puts your brightness back at the end, and also if you press Ctrl-C.
