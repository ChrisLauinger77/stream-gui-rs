#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "usage: $0 INPUT.AppImage OUTPUT.AppImage VERSION" >&2
  exit 2
fi

input=$1
output=$2
version=$3

if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Version must use numeric major.minor.patch form." >&2
  exit 1
fi

asset_name="Stream-GUI-RS_${version}_x86_64.AppImage"
if [[ ${output##*/} != "$asset_name" ]]; then
  echo "Expected AppImage release filename $asset_name." >&2
  exit 1
fi

if [[ ! -f "$input" ]]; then
  echo "AppImage not found: $input" >&2
  exit 1
fi

if [[ $(uname -m) != x86_64 ]]; then
  echo "AppImage compatibility patching currently supports x86_64 only." >&2
  exit 1
fi

# Use the plugin staged by the bundler for this input, not a shared cache entry.
bundle_dir=$(CDPATH= cd -- "$(dirname -- "$input")" && pwd -P)
plugin="$bundle_dir/tools/linuxdeploy-plugin-appimage.AppImage"
if [[ ! -f $plugin || ! -x $plugin ]]; then
  echo "Tauri did not stage the AppImage packaging plugin next to the input bundle." >&2
  exit 1
fi

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

source_appimage="$work_dir/source.AppImage"
cp "$input" "$source_appimage"
chmod +x "$source_appimage"

(
  cd "$work_dir"
  "$source_appimage" --appimage-extract >/dev/null
)
app_dir="$work_dir/squashfs-root"
lib_dir="$app_dir/usr/lib"

if [[ ! -d "$lib_dir" ]]; then
  echo "The AppImage does not contain the expected usr/lib directory." >&2
  exit 1
fi

# The AppImage runtime extracts directories as 0700. The repacker assigns
# root ownership, so restore traversal permissions for unprivileged users.
find "$app_dir" -type d -exec chmod 0755 {} +

# Tauri 2.11's Ubuntu-built AppImage bundles desktop infrastructure libraries
# that must remain compatible with the host Mesa, GVFS, and GLib stack. On
# newer distributions those copies cause GVFS symbol failures and make
# WebKitGTK abort while creating its EGL display. Keep application libraries
# bundled while resolving this tightly coupled infrastructure from the host.
# See https://github.com/tauri-apps/tauri/issues/15665.
shopt -s nullglob
host_library_patterns=(
  'libwayland-*.so*'
  'libglib-2.0.so*'
  'libgio-2.0.so*'
  'libgobject-2.0.so*'
  'libgmodule-2.0.so*'
  'libmount.so*'
  'libblkid.so*'
  'libselinux.so*'
  'libpcre2-8.so*'
  'libzstd.so*'
  'libelf.so*'
  'libffi.so*'
)

removed=0
for pattern in "${host_library_patterns[@]}"; do
  matches=("$lib_dir"/$pattern)
  for library in "${matches[@]}"; do
    rm -f -- "$library"
    ((removed += 1))
  done
done

if ((removed == 0)); then
  echo "No conflicting host-integration libraries were found." >&2
  exit 1
fi

for pattern in "${host_library_patterns[@]}"; do
  matches=("$lib_dir"/$pattern)
  if ((${#matches[@]} != 0)); then
    echo "Conflicting library remains after AppImage patching: ${matches[0]}" >&2
    exit 1
  fi
done

# Check version requirements on every packaged ELF, including bundled libraries
# and WebKit helpers. The catalog's Ubuntu 22.04 environment uses glibc 2.35.
find "$app_dir" -type f -print0 | while IFS= read -r -d '' binary; do
  file_type=$(LC_ALL=C file -b -- "$binary")
  if [[ $file_type != ELF\ * ]]; then
    continue
  fi
  LC_ALL=C readelf --version-info --wide "$binary" | awk -v path="${binary#"$app_dir/"}" '
    /^Version .* section/ { needs = /^Version needs section/ }
    needs && match($0, /Name: GLIBC_[^[:space:]]+/) {
      requirement = substr($0, RSTART + 6, RLENGTH - 6)
      number = substr(requirement, 7)
      split(number, version, ".")
      if (number !~ /^[0-9]+\.[0-9]+(\.[0-9]+)?$/ || version[1] > 2 ||
          (version[1] == 2 && (version[2] > 35 || (version[2] == 35 && version[3] > 0)))) {
        print path " requires " requirement ", which is unavailable with glibc 2.35." > "/dev/stderr"
        failed = 1
      }
    }
    END { exit failed }
  '
done

runtime_offset=$("$source_appimage" --appimage-offset)
if [[ ! $runtime_offset =~ ^[1-9][0-9]*$ ]]; then
  echo "Could not determine the AppImage runtime size." >&2
  exit 1
fi
head -c "$runtime_offset" "$source_appimage" >"$work_dir/runtime-x86_64"

tool_dir="$work_dir/appimagetool"
mkdir "$tool_dir"
(
  cd "$tool_dir"
  "$plugin" --appimage-extract >/dev/null
)
appimagetool="$tool_dir/squashfs-root/usr/bin/appimagetool"
mksquashfs_dir="$tool_dir/squashfs-root/appimagetool-prefix/usr/bin"
if [[ ! -x "$appimagetool" || ! -x "$mksquashfs_dir/mksquashfs" ]]; then
  echo "Tauri's AppImage packaging tools are incomplete." >&2
  exit 1
fi

# The updater discovers the latest stable sidecar, which points to a specific release asset.
update_information='gh-releases-zsync|ChrisLauinger77|stream-gui-rs|latest|Stream-GUI-RS_*_x86_64.AppImage.zsync'
asset_url="https://github.com/ChrisLauinger77/stream-gui-rs/releases/download/v${version}/${asset_name}"
patched_appimage="$work_dir/$asset_name"
# Jammy's zsyncmake writes the sidecar to the current directory.
(
  cd "$work_dir"
  PATH="$mksquashfs_dir:$PATH" \
    ARCH=x86_64 \
    LINUXDEPLOY_OUTPUT_VERSION="$version" \
    "$appimagetool" \
    --runtime-file "$work_dir/runtime-x86_64" \
    --updateinformation "$update_information" \
    --file-url "$asset_url" \
    "$app_dir" \
    "$patched_appimage"
)

actual_update_information=$("$patched_appimage" --appimage-updateinformation)
if [[ $actual_update_information != "$update_information" ]]; then
  echo "The AppImage does not contain the expected update information." >&2
  exit 1
fi

appimage_sha1=$(sha1sum "$patched_appimage")
# Read the text header only. The zsync block checksums after it are binary.
if ! LC_ALL=C awk -v filename="Filename: $asset_name" -v url="URL: $asset_url" \
  -v sha1="SHA-1: ${appimage_sha1%% *}" '
    /^$/ { exit }
    $0 == filename { filename_matches = 1 }
    $0 == url { url_matches = 1 }
    $0 == sha1 { sha1_matches = 1 }
    END { exit !(filename_matches && url_matches && sha1_matches) }
  ' "$patched_appimage.zsync"; then
  echo "The zsync file does not describe the final AppImage release asset." >&2
  exit 1
fi

# Verify the directory modes in the final SquashFS, before runtime extraction
# can change them again.
LC_ALL=C unsquashfs -o "$runtime_offset" -ll "$patched_appimage" | awk '
  /^d/ && $1 !~ /^...x..x..x/ {
    print "AppImage directory is not traversable by all users: " $0 > "/dev/stderr"
    failed = 1
  }
  END { exit failed }
'

install -m 0755 "$patched_appimage" "$output"
install -m 0644 "$patched_appimage.zsync" "$output.zsync"
echo "Repacked AppImage with update information after removing $removed conflicting host libraries."
