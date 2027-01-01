FROM debian:trixie-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    bzip2 ca-certificates curl gcc git libc6-dev libev-dev libgmp-dev \
    libssl-dev make patch pkg-config unzip xz-utils

# dune-project needs Dune 3.26, which so far exists only as a nightly build.
ADD --checksum=sha256:ca93e75cf55c4abb7e40213e863505f0a1f972f90518767020fade0d9b9f301e \
    https://get.dune.build/2026-12-25/x86_64-unknown-linux-musl/dune-2026-12-25-x86_64-unknown-linux-musl.tar.gz \
    /tmp/dune.tar.gz
RUN tar xzf /tmp/dune.tar.gz -C /usr/local/bin --strip-components=1 --wildcards '*/dune'

WORKDIR /app
# Build OCaml and the packages first, so source edits don't rebuild them.
COPY dune-project dune-workspace ./
RUN dune build --profile release @pkg-install
COPY . .
RUN dune build --profile release ./bin/main.exe browser/bindings.bc.js

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    libev4t64 libgmp10 libssl3t64 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /app/_build/default/bin/main.exe ./server
COPY --from=build /app/_build/default/browser/bindings.bc.js ./_build/default/browser/
COPY public ./public
USER nobody
EXPOSE 8080
# Replace the server every ROOM_SECONDS. This resets the document and recovers
# a hung server: timeout sends TERM, then KILL 5 seconds later.
ENV ROOM_SECONDS=600
CMD ["sh", "-c", "trap exit INT TERM; while :; do timeout -k 5 \"$ROOM_SECONDS\" ./server & wait $!; sleep 1; done"]
