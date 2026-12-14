#!/usr/bin/env bash
set -euo pipefail

image="opsolving/$RUNTIME"
cache="$image:buildcache-$BRANCH-$BASE"
flags=()
if [[ $RUNTIME == php || $RUNTIME == python ]]; then
    flags+=(--cache-from "type=registry,ref=$cache")
    flags+=(--cache-to "type=registry,ref=$cache,mode=max,ignore-error=true")
fi
printf '%s\n' "$PARENT" "$GITHUB_SHA" > receipt.txt
read -ra variants <<< "$VARIANTS"
for variant in "${variants[@]}"; do
    suffix=$BASE
    directory=$BRANCH/$BASE
    if [[ $variant != default ]]; then
        suffix=$variant-$BASE
        directory=$BRANCH/$variant/$BASE
    fi
    short="$image:$BRANCH-$suffix"
    full="$image:$PATCH-$suffix"
    echo "::group::Build $short from $PARENT"
    docker buildx build --platform linux/amd64 --load --pull "${flags[@]}" \
        --build-arg "BASE_IMAGE=$PARENT" \
        --label "org.opencontainers.image.base.digest=${PARENT#*@}" \
        --label "org.opencontainers.image.source=$GITHUB_SERVER_URL/$GITHUB_REPOSITORY" \
        --label "org.opencontainers.image.revision=$GITHUB_SHA" \
        --label "org.opencontainers.image.version=$PATCH" \
        -f "$RUNTIME/$directory/Dockerfile" -t "$short" "$RUNTIME"
    flags=()
    echo "::endgroup::"
    docker run --rm --pull=never --network none -e EXPECT_BASE="$BASE" -e EXPECT_VERSION="$PATCH" \
        --entrypoint bash "$short" -euc '
        source /etc/os-release
        [[ "$ID$VERSION_ID" == "$EXPECT_BASE" || "$ID$VERSION_ID" == "$EXPECT_BASE".* ]]
        [[ $(uname -m) == x86_64 && $(id -u):$(id -g) == 1000:1000 ]]
        [[ $PWD == /opt/opsolving/app && -w $PWD ]]
        [[ $(id -un) == opsolving && $TZ == UTC ]]
        ! command -v gcc || exit 1
        ! command -v make || exit 1'
    bash "$RUNTIME/tests/smoke.sh" "$short" amd64
    if [[ $RUNTIME == php && $variant == "${variants[0]}" ]]; then
        bash php/tests/extension.sh "$short"
    fi
    docker tag "$short" "$full"
    echo "$short $full" >> receipt.txt
done

# Publish exactly the local images that passed the checks above.
while read -r short full; do
    docker push --platform linux/amd64 "$full"
    docker push --platform linux/amd64 "$short"
    docker buildx imagetools inspect "$full" --raw > full.json
    docker buildx imagetools inspect "$short" --raw > short.json
    jq -es 'length == 2 and .[0].config.digest != null
      and .[0].config.digest == .[1].config.digest
      and .[0].layers == .[1].layers' full.json short.json
    echo "Verified $short and $full from $PARENT" >> "$GITHUB_STEP_SUMMARY"
done < <(tail -n +3 receipt.txt)
