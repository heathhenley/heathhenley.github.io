# OT Playground

One shared document, held in memory. The container replaces the server every
10 minutes, which resets the document and disconnects everyone.

## Run locally

```sh
docker build -t ot-playground .
docker run --rm -p 127.0.0.1:8080:8080 ot-playground
```

Open <http://localhost:8080>. Add `-e ROOM_SECONDS=30` to see a reset sooner.
The first build compiles OCaml and takes several minutes.

## Deploy to Fly

App names are global. If this one is taken, change `app` in `fly.toml` too.

```sh
fly apps create heathhenley-ot-playground
fly deploy --ha=false
fly scale show   # COUNT must be 1
```

Keep exactly one Machine, because each one would hold its own document.
`--ha=false` stops the first deploy from creating two. If there are two, run
`fly scale count 1`. Later deploys only need `fly deploy`.
