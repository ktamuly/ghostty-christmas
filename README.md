# ghostty-christmas

Christmas theme for [Ghostty](https://ghostty.org).

![screenshot](screenshot.png)

## Install

```
curl -fsSL https://raw.githubusercontent.com/ktamuly/ghostty-christmas/main/install.sh | bash
```

Then reload with `cmd+shift+,`

Your config gets backed up first. To remove:

```
curl -fsSL https://raw.githubusercontent.com/ktamuly/ghostty-christmas/main/install.sh | bash -s -- --remove
```

Settings are at the top of `christmas.glsl`. If it eats your battery, add `custom-shader-animation = false` to your config.

Tested on Ghostty 1.4 on macOS. Linux should work but I haven't tried it.
