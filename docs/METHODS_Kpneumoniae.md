# Methods (*Klebsiella pneumoniae* Comparative Genomics & AMR Analysis)

## Study Cohort & Sequencing Data (`samples.tsv`)
Seven clinical *Klebsiella pneumoniae* isolates (`NOHU9_2KP`, `NOHU38_7KP`, `NOHU53_12KP`, `NOHU58_14KP`, `NOHU68_18KP`, `NOHU72_20KP`, and `NOHU82_23KP`) isolated from *Homo sapiens* in Türkiye were sequenced using paired-end short-read Illumina sequencing and assembled *de novo* into contigs (94–147 contigs; total assembly sizes 5.5–5.8 Mb).

## Reference Dataset & Core-Genome Recombination (`reference_genomes.tsv`)
Whole-genome alignments of the seven *K. pneumoniae* study isolates alongside 14 complete NCBI RefSeq/GenBank *K. pneumoniae* reference assemblies (anchored to `GCF_002202195.1`, strain `AR_0139`) were analyzed using **Gubbins** to identify homologous recombination blocks and calculate the proportion of polymorphic sites within recombinant regions (`pct_alignment_recombinant`: `1.097%` in `NOHU68_18KP` and `NOHU82_23KP`; `1.189%–1.199%` in `NOHU9_2KP`, `NOHU38_7KP`, and `NOHU53_12KP`; and `3.365%` in `NOHU58_14KP` and `NOHU72_20KP`).

## Plasmid Reconstruction & Typing
Draft assemblies were screened and clustered using **MOB-suite** (`mob_recon` / `mob_typer`) to reconstruct plasmid clusters, assign incompatibility/replicon types (`IncFIB;IncFII`, `IncFIB;IncHI1B`, `IncL/M`, `ColRNAI`, and `rep_cluster_1195`), identify relaxase (`MOBF`, `MOBH`, `MOBP`, `MOBC`) and mate-pair formation (`MPF_F`, `MPF_I`, `MPF_T`) loci, compute Mash distances to nearest NCBI plasmid neighbors, and estimate plasmid copy numbers from plasmid-to-chromosome read depth ratios.

## Antimicrobial Resistance Profiling & Sankey Metadata (`sankey_metadata.tsv`)
Antimicrobial resistance (AMR) determinants were identified across assembled contigs using **NCBI AMRFinderPlus** (`EXACTX`, `ALLELEX`, `BLASTX`, `PARTIALX`, `PARTIAL_CONTIG_ENDX`, and `INTERNAL_STOP` matches; 141 total AMR hits across the seven *K. pneumoniae* isolates). Hits were stratified into three genomic compartments by integrating contig length, sequencing depth, and MOB-suite cluster coordinates:
1. **Chromosomal (intrinsic):** Core intrinsic determinants (`blaSHV-1`/`blaSHV-28`, `fosA`, `oqxAB`, `emrD`, `kdeA`) located on large (>56 kb) chromosomal contigs.
2. **Plasmid AC129 (`rep_cluster_1195`):** Size-matched plasmid-borne carbapenemase and ESBL determinants (`blaOXA-232` and `blaCTX-M-15`) localized to the high-copy 6.1–8.2 kb `AC129` (`rep_cluster_1195`) plasmid in `NOHU58_14KP` and `NOHU72_20KP`.
3. **Putative mobile (unconfirmed contig):** Acquired resistance genes (`blaKPC-3`, `blaNDM-5`, `blaOXA-48`, `armA`, `aac(6')-Ib-cr5`, etc.) located on shorter unbinned contigs.
