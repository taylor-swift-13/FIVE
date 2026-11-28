# mean_i CompCert model generation

Automatic CompCert 3.17 Csyntax export and declaration typechecking completed. Automatic source/preprocessing/AST/wrapper/semantic-dependency audit passed. Raw Source.v was not edited; it retains the zero-length branch, ordinary float accumulation and the exact final division/cast for all machine arguments and memories.

One actual generation issue was found and resolved: the initial request used semantically equivalent descriptive target strings which the exporter rejects by exact schema comparison. The failed request/command is preserved, canonical target metadata now matches the installed frontend. Found 1, resolved 1, unresolved generation issues 0.

There are no reachable external calls, volatile accesses or assembly. Generated proof scaffolding remains parameterized and pending; concrete no-error/all-successor termination questions are under rocq/. Source audit does not prove these properties or frontend correctness. Independent CBMC recheck mode is none, so no recheck declarations, problem or attempt were generated; the original CBMC ledger includes the retained n256 timeout.

The exporter child and its measured launcher overlap. The cost ledger below excludes the child duplicate CPU and uses the launcher measured process tree; raw telemetry and audit findings are retained.
