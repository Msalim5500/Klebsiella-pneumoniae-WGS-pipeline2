# Genomic Characterization of Klebsiella pneumoniae Clones ST307, ST383, and ST2096 in a Tertiary Hospital in Türkiye

Code and metadata accompanying the manuscript "Genomic Characterization of Klebsiella pneumoniae Clones ST307, ST383, and ST2096 in a Tertiary Hospital in Türkiye". The repository contains the full bioinformatics workflow (quality control, assembly, annotation, resistome/virulence/plasmid analysis, phylogeny, recombination analysis and figure generation) for seven clinical *Klebsiella pneumoniae* isolates (NOHU9_2KP, NOHU38_7KP, NOHU53_12KP, NOHU58_14KP, NOHU68_18KP, NOHU72_20KP, NOHU82_23KP) from Türkiye and 14 public genomes.

## Metadata (`metadata/`)
- `reference_genomes.tsv`: Table 1 (Organism Name, Source, Location, Level, Scaffolds, Size (Mb), Release Date, Accession, References): 14 public genomes + 7 study isolates ("This study").
- `study_isolates.tsv`: sample_id (reads, Sankey, MLST) mapped to the Table 1 name and accession.
- `samples.tsv`: read paths. `sankey_metadata.tsv`: 141 AMRFinderPlus hits (Fig. 4 input).
- `accession_names.tsv`: accession names.

## Figures
| Figure | Analysis | Scripts |
|---|---|---|
| Fig. 4 | AMR compartments (Sankey) | `08_build_sankey_metadata.py`, `06_sankey.R` |
| Fig. 5 | Core-genome ML tree (Roary, RAxML, 1,000 bootstraps; iTOL; tips = accession and ST) | `04_roary_core_tree.sh`, `11_itol_labels.py` |
| Fig. 6 | Recombination detection and core-genome phylogeny (Parsnp alignment anchored to GCF_002202195.1; Gubbins) | `04b_parsnp_alignment.sh`, `05_gubbins_recombination_snps.sh`, `09_recombination_summary.py` |

## Workflow
| Step | Script | Tools |
|---|---|---|
| 0 | `00_check_dependencies.sh`, `00a_download_references.sh`, `00b_check_accessions.sh` | versions; NCBI download and accession check |
| 1 | `01_qc_assembly.sh` | FastQC, Trimmomatic, MultiQC, Shovill/SPAdes, Pilon, plasmidSPAdes, QUAST |
| 2 | `02_annotation_quality.sh` | Prokka, Prodigal, hmmsearch, BUSCO, MLST (Pasteur), CheckM + filter |
| 3 | `03_resistome_virulence_plasmids.sh` | ABRicate, AMRFinderPlus, StarAMR, PlasmidFinder, MOB-suite, PathogenFinder2 |
| 7 | `07_run_heatmap.sh` | MLST + VFDB heatmap |
| 8 | `08b_copy_numbers.sh` | plasmid copy number (plasmid/chromosome depth ratio) |

## Setup and run (micromamba)
```bash
bash scripts/setup_micromamba.sh
micromamba activate kp-wgs
export SPADES4_BIN="$(micromamba run -n spades4 which spades.py)"
# edit config/config.sh (ADAPTERS, DB paths); reads in data/reads/ as in metadata/samples.tsv
micromamba run -n kp-wgs bash scripts/run_all.sh
```

## Data
Reads and assemblies: NCBI BioProjects PRJNA1276866 and PRJNA1202535 (accessions in `metadata/reference_genomes.tsv` / Table 1). Raw data are not stored here.

## Licence
MIT. See `LICENSE` and `CITATION.cff`.
