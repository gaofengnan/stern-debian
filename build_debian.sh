stern_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$stern_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <stern_version> <build_version> [architecture]"
    echo "Example: $0 1.35.0 1 arm64"
    echo "Example: $0 1.35.0 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, armhf, all"
    exit 1
fi

# Upstream tags carry a "v" prefix (e.g. v1.35.0); the asset names don't.
UPSTREAM_URL="https://github.com/stern/stern/releases/download/v${stern_VERSION}"

# Map a Debian architecture to upstream's asset spelling. All three Linux
# binaries are statically linked Go binaries (CGO_ENABLED=0), so they run on
# every suite we target and need no library dependencies. Upstream's "arm"
# build is goreleaser's default GOARM=6, which every armhf (ARMv7) machine runs.
get_stern_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "stern_${stern_VERSION}_linux_amd64" ;;
        "arm64") echo "stern_${stern_VERSION}_linux_arm64" ;;
        "armhf") echo "stern_${stern_VERSION}_linux_arm" ;;
        *)       echo "" ;;
    esac
}

# The tarball holds "stern" and LICENSE at its top level (no directory, no
# leading "./"), so it extracts straight into a directory we create. The
# download is checked against upstream's checksums.txt.
download_release() {
    local release=$1

    rm -rf "$release" || true
    rm -f "${release}.tar.gz" || true

    if ! wget -q "${UPSTREAM_URL}/${release}.tar.gz"; then
        echo "❌ Failed to download ${release}.tar.gz"
        return 1
    fi

    if ! wget -q -O "${release}.sha256" "${UPSTREAM_URL}/checksums.txt" \
        || ! grep " ${release}.tar.gz\$" "${release}.sha256" | sha256sum -c --quiet -; then
        echo "❌ Checksum verification failed for ${release}.tar.gz"
        rm -f "${release}.sha256"
        return 1
    fi
    rm -f "${release}.sha256"

    mkdir -p "$release"
    if ! tar -xf "${release}.tar.gz" -C "$release"; then
        echo "❌ Failed to extract ${release}.tar.gz"
        return 1
    fi
    rm -f "${release}.tar.gz"

    if [ ! -f "$release/stern" ]; then
        echo "❌ Unexpected tarball layout for $release (missing stern binary)"
        return 1
    fi
    chmod +x "$release/stern"
}

# Shell completions come from running stern, and they are the same for every
# architecture, so they are generated once with the binary that runs on this
# machine (the arm binaries can't run in the amd64 build image).
generate_completions() {
    local native_arch native_release

    case "$(uname -m)" in
        x86_64)        native_arch=amd64 ;;
        aarch64|arm64) native_arch=arm64 ;;
        armv7l)        native_arch=armhf ;;
        *) echo "❌ No stern binary runs on $(uname -m) to generate completions"; return 1 ;;
    esac
    native_release=$(get_stern_release "$native_arch")

    if ! download_release "$native_release"; then
        echo "❌ Failed to download stern to generate completions"
        return 1
    fi

    rm -rf completions
    if ! sh debian/gen-completions.sh "$native_release/stern" completions; then
        echo "❌ Failed to generate shell completions"
        return 1
    fi
    rm -rf "$native_release"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local stern_release

    stern_release=$(get_stern_release "$build_arch")
    if [ -z "$stern_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, armhf"
        return 1
    fi

    echo "Building for architecture: $build_arch using $stern_release"

    if ! download_release "$stern_release"; then
        echo "❌ Failed to prepare stern binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$stern_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "stern-$build_arch" \
        --build-arg stern_VERSION="$stern_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg stern_RELEASE="$stern_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "stern-$build_arch")"
    if ! docker cp "$id:/stern_$FULL_VERSION.deb" - > "./stern_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./stern_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$stern_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! generate_completions; then
    exit 1
fi

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building stern $stern_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures
    ARCHITECTURES=("amd64" "arm64" "armhf")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la stern_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf completions
