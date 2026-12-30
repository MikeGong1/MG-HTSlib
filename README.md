# MGHTSlib

HTSlib 1.25 with faster indexed queries, VCF parsing and BGZF handling. Adds single-pass compression and tabix indexing.

This repository builds on [samtools/htslib](https://github.com/samtools/htslib). See the [baseline documentation](https://github.com/MikeGong1/MGHTSlib/blob/20b9f2a85371732a10f4ea285b9708ceb2dd41e2/README.md) and the [MG source revision](https://github.com/MikeGong1/MGHTSlib/tree/ebe832e7e1b1fce5c6b3caa115ba4eaba4ae8c75) for the two code snapshots.

## What changed

- [bgzip.c](bgzip.c) — Writes the tabix index during compression when --tabix is selected. This avoids a second read of the compressed output.
- [tbx.c](tbx.c) — Reduces repeated coordinate parsing for indexed regions. The tabix front end also avoids redundant BGZF seeks.
- [vcf.c](vcf.c) — Reduces allocations and repeated work in header, integer and genotype parsing. The library also specializes common SAM filtering expressions.

## Performance and memory

Unmodified and optimized HTSlib 1.25 with libdeflate 1.27. Six single-core repetitions. Wide BED measurements used Xeon Gold 6330. Five wide VCFs used Xeon Platinum 8358. Times are medians for one file or sums of per-file medians. The two-pass baseline compresses and then indexes. RSS is the highest measured process peak across runs.

These measurements come from development builds. Unless specified otherwise, elapsed time and peak RSS are medians across runs. A fresh build can differ with the compiler, linked libraries and input. Times are wall-clock seconds. Speedup is baseline time divided by MG time. Peak RSS is in MiB. Negative RSS changes indicate savings.

| Workload | Baseline (s) | MG (s) | Speedup | Baseline RSS | MG RSS | RSS change |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Wide BED, bgzip | 2.274 | 2.175 | 1.05× | 13.36 | 13.35 | -0.075% |
| Wide BED, TBI only | 0.287 | 0.189 | 1.52× | 5.14 | 5.14 | 0.0% |
| Wide BED, compress and index | 2.561 | 2.182 | 1.17× | 13.36 | 13.70 | +2.5% |
| Wide BED, 1,146 point queries | 1.545 | 0.49 | 3.15× | 15.12 | 15.11 | -0.066% |
| Five VCFs, compress and index | 3.139 | 2.763 | 1.14× | 5.49 | 6.43 | +17.1% |
| Five VCFs, point queries | 0.99 | 0.347 | 2.85× | 15.37 | 15.14 | -1.5% |

## Result agreement and limits

Checks covered BGZF bytes, tabix indexes, query order and repeated hits, plus VCF and BCF conversion. The one-pass path reduced elapsed time but increased peak RSS in both examples. Boundary tests included duplicate positions, long lines crossing blocks, missing final newlines, bad CRCs and truncated streams.

The upstream HTSlib suite passed 364 of 364 tests. The additional checks included 820,400 tabix parsing cases and 6,300 BGZF seeks.

## Quick start

Run these commands in an environment with the [upstream prerequisites](https://github.com/MikeGong1/MGHTSlib/blob/20b9f2a85371732a10f4ea285b9708ceb2dd41e2/README.md). Replace example paths with your own.

```bash
git clone --branch mg-optimized https://github.com/MikeGong1/MGHTSlib.git
cd MGHTSlib
git submodule update --init --recursive
autoreconf -i
./configure
make
./bgzip --tabix bed -o intervals.bed.gz intervals.bed
```

[Build and usage notes](MG.md) · [Source changes](https://github.com/MikeGong1/MGHTSlib/compare/20b9f2a85371732a10f4ea285b9708ceb2dd41e2...ebe832e7e1b1fce5c6b3caa115ba4eaba4ae8c75)

## License

See the [upstream license](LICENSE). MITNC applies only to separately licensable original MG contributions, including the new documentation and benchmark commentary. Upstream materials, third-party components, and rights already granted remain governed by their existing terms. See [MIT + NO CLAUDE (MITNC-1.0)](LICENSE-MG.txt) for the exclusion and its scope.

## Citation

Please cite the original method and identify the software revision used in your analysis. For this MG source snapshot, cite [MikeGong1, MGHTSlib (2026), ebe832e7e1b1](https://github.com/MikeGong1/MGHTSlib/tree/ebe832e7e1b1fce5c6b3caa115ba4eaba4ae8c75). [CITATION.cff](CITATION.cff) contains the software citation.

- [Bonfield et al. HTSlib, a C library for reading and writing high-throughput sequencing data. GigaScience, 2021](https://doi.org/10.1093/gigascience/giab007)
