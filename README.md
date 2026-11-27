# Urban law and federal housing finance in São Paulo, 2014–2018: replication material

Replication material for the article *Urban Law and Federal Housing Finance Policy: Diverging Scales in São Paulo's Popular Housing Production (2014–2018)*, by Leticia Takeda Lodi and Hugo Louro e Silva, prepared for the ARES Annual Conference 2027.

*Draft of 27 Nov 2026. Items in square brackets are to be completed before the repository is deposited.*

## What this repository contains

- R scripts that read two open administrative files, build the annual series used in the article and check every number written in the text.
- The tables produced by the scripts, including the table behind Figure 1.
- The run log and the software versions.

The raw files are not redistributed here. See "Data sources" for where to obtain them and for the checksums of the exact files used.

## Research question

Without formal articulation, do municipal urban regulation and federal housing finance grow together in São Paulo between 2014 and 2018, and do they move away from the national trajectory? The analysis is descriptive. It compares annual aggregates and reads the result as a covariation of trends, not as a causal effect.

## How to reproduce

1. Place the two raw files in `data/raw/` with the names given below.
2. Open R with the working directory set to the project root (the folder that contains `scripts/`).
3. Run `source("scripts/00_run_all.R")`.

The master script runs steps 01 to 03 in order and takes about one minute. It writes the log to `outputs/run_log.txt` and the software versions to `outputs/sessionInfo.txt`. At the end, the log must show `NUMBERS OF THE ARTICLE: 37 of 37 match` and `All steps ran.` The scripts use relative paths and have no random step.

## Folder structure

```
scripts/        R scripts, numbered in the order of execution (00 runs all)
data/raw/       the two raw files (not included)
data/processed/ clean copies written by step 01 (not included)
outputs/        tables (.csv), numeric check and run log
```

## Data sources

1. **Licensed developments, SISACOE.** Prefeitura de São Paulo, Secretaria Municipal de Urbanismo e Licenciamento (SMUL). Platform *Monitoramento e Avaliação do Plano Diretor Estratégico*, open data page: https://monitoramentopde.gestaourbana.prefeitura.sp.gov.br/dados-abertos/ (Creative Commons license, as stated on the site). File used: `msp_empreendimentos_sisacoe_1.xlsx` (9,091 rows, 45 columns). Observation unit: building permit for a new building. Used by year of issue of the permit, 2014 to 2018. Accessed on [4 October 2026].
2. **MCMV Financed (FGTS), synthetic data.** Ministério das Cidades, Secretaria Nacional de Habitação. Page: https://www.gov.br/cidades/pt-br/acesso-a-informacao/acoes-e-programas/habitacao/programa-minha-casa-minha-vida/bases-de-dados-do-programa-minha-casa-minha-vida (the page does not state a license; check the terms of use before reusing the data). File used: `mcmv_financ_sintetico_20260724_v2.csv`, inside `mcmv_financ_sintetico_20260724_v2.zip` (795,684 rows; reference date 24 Jul 2026). Observation unit: contracts aggregated by municipality, year, month and income bracket. Used by year of contract, 2014 to 2018. Accessed on [4 October 2026].

Data dictionary: Ministério das Cidades, SNH, *Dicionários de Dados*, version 2.4, 9 Oct 2025 (`Dicionarios_SNH_2025_10_09.pdf`, on the same page). The synthetic FGTS file used here also contains the columns `num_mes` and `txt_compatibilidade_faixa_renda`, which are not listed in the dictionary for this dataset. The article uses only year, municipality and units financed.

### Checksums (SHA-256)

| File | SHA-256 |
|---|---|
| `msp_empreendimentos_sisacoe_1.xlsx` | `3104597cd7b1b9629475ffe6c991272cd4f49beeaa9f83f42a73119aa5070721` |
| `mcmv_financ_sintetico_20260724_v2.csv` | `ff48729182cc43627c567f300ccd7db6617d6ddac08bc353efba17c46af35236` |
| `mcmv_financ_sintetico_20260724_v2.zip` | `481b7c13e95288833ab061cc1c94fbbba397ee59d6af0f79fd8b3518b49fa7bd` |

Open data portals change over time and the SISACOE dataset is discontinued, so a file downloaded later may differ. The checksums identify the exact files behind the numbers of the article.

## Scripts (order of execution)

| Script | What it does | Main output |
|---|---|---|
| `00_run_all.R` | Runs steps 01 to 03; saves the log and the software versions | `run_log.txt`, `sessionInfo.txt` |
| `01_read_data.R` | Reads both raw files as text and converts the numeric fields (decimal comma, thousands point) | `data/processed/sisacoe.rds`, `fgts.rds` |
| `02_build_series.R` | Builds the annual series, the changes between 2014 and 2018 and the table behind Figure 1 | `series_2014_2018.csv`, `changes_first_last_year.csv`, `figure1_table.csv` |
| `03_check_numbers.R` | Compares 37 numbers of the article with the computed values and stops if one differs | `check_numbers.csv` |

Every table comes from a script. No table is built by hand. Figure 1 was drawn from `figure1_table.csv`; the drawing script is not part of this version.

## Main decisions in the data treatment

- **Municipal series.** All records in the SISACOE file are summed by year of issue of the permit (`alvara_ano_emissao`), without filtering by permit type. Residential units, HIS units and HMP units come from the fields `unidades_residenciais`, `unidades_his` and `unidades_hmp`. Empty cells count as zero in the sums.
- **Federal series.** Units financed (`qtd_uh_financiadas`) are summed by year of contract (`num_ano`). The city of São Paulo is identified by the IBGE code `355030`. The national series is the sum over all municipalities in the file, without filter. The national series without the city is the difference between the two.
- **The two sources are never added.** The municipal and federal series are read side by side. They measure partially overlapping universes of developments and have no common identifier, so the article reads the result as a covariation of aggregate trends, not as a unit-by-unit correspondence.
- **Percentages** in the article are rounded to the precision written in the text. The check compares values after that rounding.

## Requirements

R 4.5.3 with the packages readxl 1.6.0, readr 2.2.0 and dplyr 1.2.1 (see `outputs/sessionInfo.txt`).

## Limits of the data

The SISACOE file contains issued permits only. The dataset is discontinued, and the article reads it as a record of licensed production, not of completed buildings. The FGTS file counts housing units contracted, not delivered. The results describe aggregate trends for one city and five years.

## Data availability statement (for the article)

The data used in this study are open administrative data. The licensed developments (SISACOE) come from the São Paulo City Hall open data portal, and the units financed through the FGTS come from the Ministry of Cities (MCMV Financed, synthetic data). Both were accessed on [access date]. The raw files are not redistributed. Scripts, derived tables and checksums of the files used are available at [repository DOI].

## How to cite

Lodi, L. T., & Louro e Silva, H. (2026). *Replication material: Urban law and federal housing finance in São Paulo, 2014–2018* [Computer software]. [Repository and DOI to be added after deposit.]

## License

[Code license and terms of use to be defined. The terms of the original data sources apply to the raw data.]

## Contact

Leticia Takeda Lodi (ORCID 0000-0002-0853-9436).
