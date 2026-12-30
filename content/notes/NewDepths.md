---
title: RIP NewDepths
tags:
  - programming
  - Python
description: A simple python fastapi / postgres / htmx app from the before times - to monitor areas for new crowdsourced bathymetry submissions and send and email list of them. IMO not needed in current form in the LLM times, and I don't have interest in updating to make it more useful.
---
NewDepths is dead; long live NewDepths!

It was an app I wrote in the before times. LLMs existed but they weren't great
and I used them like google / SO. It's job was to monitor when new depth data
became available in NOAA's db (crowdsourced bathymetry and NOS multibeam data).

I mostly made it to for my own use and to learn to play around with HTMX, etc -
this was a toy project where I first used it and later was able to decide about
using it in a real [client project]((/posts/the-fish-app/)) along with alpine to add some
interactivity without going full react (wow I can't believe how much none of
this stuff I cared about doesn't really matter anymore). 

That said in post-LLM world, I've decided it's not worth the effort to keep it
updated and make sure peoples' data safe in this bespoke app relative how easy
it would be to just ask their favorite agent to monitor the rest apis for them.

If I were really into this project I would probably add some more features so
that could actually be a value add still - but I've got all I want out of it. If
you're one of the 10-ish people who were receiving updates from it sorry (you
should have a final notification from me about it, deleting all data - your
bounding boxes and email). I would be happy to help you get your own workflow
set up for it just reach out.

Anyway the archived repo is here: https://github.com/heathhenley/NewDepths 