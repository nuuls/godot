#!/usr/bin/env bash
# Build the Linux x86_64 release export template inside the Steam Runtime 4.0
# SDK image from ./Dockerfile and copy it out to the host.
#
#   ./build-godot-steamrt4.sh [output-dir]    (default: bin/steamrt4)
#
# Every run is a full build from a fresh copy of the working tree, so object
# files from host builds in bin/obj never end up in the template.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

IMAGE=godot-steamrt4-build
OUT_DIR=$(realpath -m "${1:-bin/steamrt4}")

# The repository's .git folder, and this checkout's own one inside it when this
# is a worktree. Both are mounted read-only at their host paths, so the build
# can embed the commit hash and timestamp from either kind of checkout.
GIT_DIR=$(git rev-parse --absolute-git-dir)
GIT_COMMON_DIR=$(git rev-parse --path-format=absolute --git-common-dir)

# The Dockerfile has no COPY, so build it without sending a context.
docker build -t "$IMAGE" - < Dockerfile

# Create it as ourselves, otherwise Docker creates it owned by root.
mkdir -p "$OUT_DIR"

# Stream tracked and untracked (but not ignored) files into the container,
# which keeps uncommitted changes but leaves out bin/.
git ls-files -z --cached --others --exclude-standard \
    | tar --null --files-from=- --ignore-failed-read -c \
    | docker run -i --rm \
        --user "$(id -u):$(id -g)" \
        -v "$GIT_COMMON_DIR:$GIT_COMMON_DIR:ro" \
        -v "$OUT_DIR:/out" \
        -e GIT_DIR_ON_HOST="$GIT_DIR" \
        "$IMAGE" \
        bash -euo pipefail -c '
            mkdir /tmp/build
            cd /tmp/build
            tar -x
            echo "gitdir: $GIT_DIR_ON_HOST" > .git
            scons platform=linuxbsd arch=x86_64 target=template_release production=yes
            cp bin/godot.linuxbsd.template_release.x86_64 /out/
        '

echo "Export template written to $OUT_DIR/godot.linuxbsd.template_release.x86_64"
