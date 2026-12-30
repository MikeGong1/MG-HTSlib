# MGHTSlib

Single-core comparison with HTSlib 1.25 and the same libdeflate version.

| Workload | Speedup | Peak RSS vs. baseline |
| --- | ---: | ---: |
| 4,092 synthetic VCF headers, 62 held at a time | 2.05× | 92.4% lower |
| Wide BED, 1,146 point queries | 3.15× | <0.1% lower |
| Five VCFs, compress and index | 1.14× | 17.1% higher |
| Five VCFs, point queries | 2.86× | 1.5% lower |

Compressed outputs, indexes and query results matched in the tested VCF workflows.
