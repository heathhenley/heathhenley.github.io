---
title: Python solution to Mastermind
tags: [programming, Python, Praetorian, puzzles, algorithms]
description: How I narrow down the possible guesses in Praetorian’s Mastermind challenge.
---

This is a [Python solution](https://github.com/heathhenley/mastermind) to [Praetorian’s Mastermind game](https://www.praetorian.com/challenges/mastermind/).

It doesn't feel as much like a CTF (like the crypto challenges) so I think it's
ok to share my solution. If you're reading this from Praetorian and disagree,
please let me know and I'll make it private.

This solution is not really optimal - I might come back to it later. It seems
to pass all the levels in one go most of the time but will take a couple tries
to pass level 6 sometimes. The biggest optimization I made to get level to have
a reasonable sized solution space was to reduce the number of possible weapons
in the solution, ignoring their "location" (but saving the responses for use
later). Other than that, I'm sure there is a better way to generate guesses -
this just guesses and trims solutions that wouldn't fit the new information, and then guesses again.

So overall the general strategy is:

- Spend some of the rounds reducing the number of weapons in the solution
  - number of rounds spent reducing weapons was just arbitrary twiddling
- Saving the results from the "judge" above always
- Once weapons are reduced, re-filter possible solutions using the saved results (including
  location)
- Continue to guess, filter, guess, until only one is left

## To run

```sh
uv sync
uv run main.py
```

Thanks for Praetorian for the challenge! I know they use them for recruiting
and it's self serving but I'm really into these challenges with a judge API style 'games'. If you're reading this and you know of any other interesting
ones, I'd love to hear about them!
