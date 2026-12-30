# MG-HTSlib

Reduce BGZF, interval index and record parsing overhead

Based on HTSlib 1.25. Follow the upstream build procedure with the matching htscodecs submodule. The bgzip executable also supports indexing during compression with --tabix.

Base revision `20b9f2a85371732a10f4ea285b9708ceb2dd41e2`

## Build the complete suite

From a Git clone, install Git, GNU Make, Autoconf, a C/C++14 toolchain and development libraries for zlib, bzip2, xz, libcurl, OpenSSL, ncurses and libdeflate. Run `JOBS=2 bash build-suite.sh "$HOME/mg-hts-1.0.0"`. The script checks out fixed commits of htscodecs, MG-SAMtools, MG-BCFtools and MG-RegTools in a temporary build directory. It installs the library, headers, bgzip, tabix, samtools, bcftools and mg-junctions in the new prefix without changing system software.
