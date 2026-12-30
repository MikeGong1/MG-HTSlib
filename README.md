# MG-HTSlib

Single-core comparison with HTSlib 1.25 and the same libdeflate version.

| Workload | Speedup | Peak RSS vs. baseline |
| --- | ---: | ---: |
| 4,092 synthetic VCF headers, 62 held at a time | 2.05× | 92.4% lower |
| Wide BED, 1,146 point queries | 3.15× | <0.1% lower |
| Five VCFs, compress and index | 1.14× | 17.1% higher |
| Five VCFs, point queries | 2.86× | 1.5% lower |

Compressed outputs, indexes and query results matched in the tested VCF workflows.

## Quick start

Download the Linux x86-64 archive and its SHA-256 file from [v1.0.0](https://github.com/MikeGong1/MG-HTSlib/releases/tag/v1.0.0). Run these commands in the download directory, replacing the example inputs with your own.

```bash
sha256sum -c MG-HTSlib-v1.0.0-linux-x86_64.tar.gz.sha256
tar -xzf MG-HTSlib-v1.0.0-linux-x86_64.tar.gz
export PATH="$PWD/MG-HTSlib-v1.0.0-linux-x86_64/bin:$PATH"
bgzip --tabix bed -o intervals.bed.gz intervals.bed
tabix intervals.bed.gz chr1:1-100000
```

The archive also includes samtools, bcftools, mg-junctions, shared HTSlib and headers. To build the suite from a Git checkout instead, run `bash build-suite.sh "$HOME/mg-hts-1.0.0"` in the repository root. Use a new prefix. [Upstream documentation](https://github.com/samtools/htslib).

## Citation and license

Cite [MikeGong1, MG-HTSlib v1.0.0](https://github.com/MikeGong1/MG-HTSlib/releases/tag/v1.0.0) and the original research listed in [CITATION.cff](CITATION.cff).

[MIT + NO CLAUDE (MITNC-1.0)](LICENSE-MG.txt) covers separately licensable original MG contributions. Upstream and third-party licenses remain in effect.
