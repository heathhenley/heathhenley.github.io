---
title: Knight spirals
tags: [math, generative art, experiments]
description: Patterns that emerge from placing red and black knights on a spiral grid.
---

I made a [little simulator](https://heathhenley.dev/knight-spiral-grid-thing/) that makes images procedurally according to the rules in this [Numberphile video](https://www.youtube.com/watch?v=UiX4CFIiegM).

Here are a few patterns I like. Click one to try it:

- [![Multicolored wedges meeting at the center](./knights/five-colors.webp) Five colors](https://heathhenley.dev/knight-spiral-grid-thing/?size=4096&pieces=5&moves=Knight%2CAntelope%2CKnight%2CSatrap%2CZebra&attacks=2%2C3%2C4%2C5%7C1%2C3%2C4%2C5%7C1%2C2%2C4%2C5%7C1%2C2%2C3%2C5%7C1%2C2%2C3%2C4&colors=ff3333%2C3366ff%2C44aa00%2Cffaa00%2Caa55ff)
- [![Interlocking red and blue shapes](./knights/knight-antelope.webp) Knight and antelope](https://heathhenley.dev/knight-spiral-grid-thing/?size=1024&pieces=2&moves=Knight%2CAntelope&attacks=2%7C1&colors=d51024%2C13c8ec)
- [![Nested red, green and blue squares](./knights/repeating-squares.webp) Repeating squares](https://heathhenley.dev/knight-spiral-grid-thing/?size=4096&pieces=3&moves=Knight%2CAntelope%2CEland&attacks=2%7C1%7C1%2C2&colors=ff3333%2C3366ff%2C44aa00)
- [![Rippling stripes against a pink background](./knights/waves.webp) Waves](https://heathhenley.dev/knight-spiral-grid-thing/?size=2048&pieces=5&moves=Knight%2CZebra%2CEland%2CMarzban%2CSpehbed&attacks=4%2C5%7C3%2C4%2C5%7C2%2C4%2C5%7C1%2C2%2C3%7C1%2C2%2C3&colors=ff3333%2C3366ff%2C44aa00%2Cc800ff%2Cf2cb07)

## Red and black knights

The rules are roughly:

- Make a spiral grid starting at the center (0, 0).
- Place a red knight on the next open cell in spiral order, as long as it’s not attacked by black.
- Place a black knight on the next open cell in spiral order, as long as it’s not attacked by red.
- Repeat.

You can get some really cool designs. The person who thought of it is [Jonas Karlsson](https://jonka364.github.io/). You can regenerate the [images he posted here](https://jonka364.github.io/stendhal/stendhal.html).

I don’t know why I made this other than I find the patterns that pop out really fascinating. The video blew my mind and I wanted to see what other cool designs could pop out.

I wrote the [engine](https://github.com/heathhenley/knight-spiral-grid-thing) just to feel something, but I vibe coded the controls and styling. Also used Cursor to get the closed-form conversion from 2D center-relative coordinates to spiral index and vice versa.
