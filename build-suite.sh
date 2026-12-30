#!/usr/bin/env bash
# Build the pinned Linux suite. Work only on a private source copy.
set -euo pipefail
if [[ $# -ne 1 || $1 = --help ]]; then
    echo 'Usage: bash build-suite.sh NEW_PREFIX' >&2
    echo 'Requires git, make, autoreconf, a C/C++14 toolchain, zlib, bzip2, xz, libcurl and libdeflate development files.' >&2
    exit 2
fi
[[ ! -e $1 && ! -L $1 ]] || { echo 'Choose an unused installation directory.' >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd -P)
mkdir -p "$1"
dest=$(cd "$1" && pwd -P)
work=$(mktemp -d "${TMPDIR:-/tmp}/mg-hts.XXXXXXXX")
echo "Build directory: $work"
jobs=${JOBS:-1}
cd "$work"
# MG_SUITE_SOURCE may point to a trusted offline source bundle with the same layout.
source_tree() {
    local name=$1 origin=$2 sha=$3
    if [[ -n ${MG_SUITE_SOURCE:-} ]]; then
        mkdir -p "$name"; cp -R "$MG_SUITE_SOURCE/$name/." "$name/"
    else
        git init -q "$name"
        git -C "$name" fetch -q --depth=1 "https://github.com/$origin.git" "$sha"
        [[ $(git -C "$name" rev-parse FETCH_HEAD) == "$sha" ]]
        git -C "$name" checkout --quiet --detach FETCH_HEAD
    fi
}
if [[ -n ${MG_SUITE_SOURCE:-} ]]; then
    cp -R "$MG_SUITE_SOURCE/HTSlib" HTSlib
else
    git -C "$here" archive --prefix=HTSlib/ HEAD | tar -xf -
fi
source_tree HTSlib/htscodecs samtools/htscodecs b9fc194f772e45bb0a1f44b08cbf8697a1384bae
source_tree SAMtools MikeGong1/MG-SAMtools b308ad982e350a029b9cc1b02c7c9e4460b4a54a
source_tree BCFtools MikeGong1/MG-BCFtools b4e5002e13271197b8d4a8050ff13b9ec61567bc
source_tree RegTools MikeGong1/MG-RegTools 03c175e63dfd52599dba60f288441ff219b742d1
export CFLAGS="${CFLAGS:--O3 -ffp-contract=off -fno-fast-math}"
export LDFLAGS="${LDFLAGS:-} -Wl,-rpath,$dest/lib"
(
 cd HTSlib
 [[ -x ./configure ]] || autoreconf -i
 ./configure --prefix="$dest" --with-libdeflate
 make -j"$jobs" bgzip tabix lib-shared
 make install BUILT_PROGRAMS="bgzip tabix" REF_CACHE_PROGRAMS=
)
for tool in SAMtools BCFtools; do
 (
  cd "$tool"
  [[ -x ./configure ]] || autoreconf -i
  ./configure --prefix="$dest" --with-htslib=../HTSlib
  make -j"$jobs" "${tool,,}"
  install -m 755 "${tool,,}" "$dest/bin/"
 )
done
make -C RegTools/mg SAMTOOLS=../../SAMtools HTSLIB=../../HTSlib \
    LDFLAGS="-L$dest/lib $LDFLAGS" LDLIBS="-lz ${LDLIBS:-}"
install -m 755 RegTools/mg/mg-junctions "$dest/bin/"
for tool in HTSlib SAMtools BCFtools RegTools; do
    install -Dm644 "$tool/LICENSE" "$dest/share/licenses/MG-$tool/LICENSE"
done
for tool in bgzip tabix samtools bcftools; do
    "$dest/bin/$tool" --version
done
printf 'Installed in %s/bin\n' "$dest"
