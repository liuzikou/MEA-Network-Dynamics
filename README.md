# MEA-LoDA Method Code

MATLAB code for the MEA-LoDA workflow used to analyse neuronal network bursts from multi-electrode array (MEA) recordings.

The repository can:

1. redraw the eight manuscript figures from the saved `results/` files, or
2. recompute those results from the three input recordings in `data/`, then redraw the figures.

## Requirements

- MATLAB R2023b
- Statistics and Machine Learning Toolbox (`fitrm`, `ranova`, `multcompare`, `ttest`, `ttest2`, `corrcoef`)

No other toolboxes were required for the verified runs.

## Input data

| File | Contents |
|---|---|
| `data/data_dev.mat` | Developmental recordings. Table `data_dev` with `ChannelLabel`, `WellID`, `Timestamp_ms`, `Spike_amp_μV`, and `Timepoint`. |
| `data/data_stim_pre.mat` | Pre-stimulation recordings. Table `data_stim_pre` with `ChannelLabel`, `WellID`, `Timestamp_ms`, `Spike_amp_μV`, and `Treatment`. |
| `data/data_stim_post.mat` | Post-stimulation recordings. Table `data_stim_post` with the same fields as the pre-stimulation table. |

`Timestamp_ms` is in milliseconds. `Spike_amp_μV` is in microvolts. The manuscript analyses use 300000 ms windows.

## Quick start

From the repository root in MATLAB R2023b:

```matlab
run_all_figures
```

This reads the saved results and writes the eight official TIFF files to `figures/`. It overwrites those TIFF files.

To recompute the saved results from `data/` and then redraw the figures:

```matlab
run_all_analysis
run_all_figures
```

`run_all_analysis` writes the nine root-level MAT files in `results/` and the Figure 6 statistics files in `results/statistics/AnalysisDevNB/`. It overwrites those outputs.

Each analysis or plotting script can also be run on its own from the repository.

## Pipeline map

| Figure | Analysis script(s) | Saved results | Plotting script |
|---|---|---|---|
| Fig. 1 | `scripts/example_LoDA_sync.m` | `results/LoDA_sync_example.mat` | `scripts/plot_Fig1_LoDA_sync.m` |
| Fig. 2 | `scripts/example_NB_SW_ST.m` | `results/NBP_SW_ST_example.mat` | `scripts/plot_Fig2_NBP_SW_NBST.m` |
| Fig. 3 | `scripts/MethodValidationSync52wells.m` | `results/MethodValidationA52wells.mat` | `scripts/plot_Fig3AMethodValidationSync.m` |
| Fig. 4 | `scripts/MethodValidationNB36wells.m`, `scripts/MethodValidationNB36wells5min.m` | `results/MethodValidationB36wells.mat`, `results/MethodValidationC36wells5min.mat` | `scripts/plot_Fig4MethodValidationNB.m` |
| Fig. 5 | `scripts/Analysis_dev_sync.m` | `results/AnalysisDevSync.mat` | `scripts/plot_Fig5AnalysisDevSync.m` |
| Fig. 6 | `scripts/Analysis_dev_NBST.m`, `scripts/stats_Fig6_cycle.m` | `results/AnalysisDevNB.mat`, `results/statistics/AnalysisDevNB/` | `scripts/plot_Fig6AnalysisDevNB.m` |
| Fig. 7 | `scripts/Analysis_stim_sync_NB.m` | `results/AnalysisStimSyncNB.mat` | `scripts/plot_Fig7AnalysisStimSyncNB.m` |
| Fig. 8 | `scripts/Analysis_stim_NBST.m` | `results/AnalysisStimNBST.mat` | `scripts/plot_Fig8AnalysisStimNBST.m` |

## Figure 1 example fields

`results/LoDA_sync_example.mat` stores:

- `w_LoDA`, `w_sync`: LoDA and synchrony results for the example well
- `r2Raster`: channel-by-channel Pearson r² from the raster matrix, used by Fig. 1B
- `r2AmpRaster`: channel-by-channel Pearson r² from the amplitude-raster matrix, used by Fig. 1E
- `w_sync.r2channelPair`: channel-by-channel Pearson r² from LoDA, used by Fig. 1H

If `r2Raster` or `r2AmpRaster` is missing, run `scripts/example_LoDA_sync.m` before plotting Figure 1.

## Statistics currently stored or computed at plot time

- Figure 6 C–F use a one-way repeated-measures ANOVA across DIV29, DIV32, and DIV35, with Bonferroni correction of the three pairwise comparisons within each metric. The saved tables are `AnalysisDevNB_summary.csv`, `AnalysisDevNB_anova.csv`, and `AnalysisDevNB_pairwise.csv`.
- Figures 3, 5, and 7 still compute their displayed tests inside the plotting scripts. Those tests are not written to a separate statistics archive.

## Known limits

- The repository redraws the eight manuscript figures. It does not regenerate every manuscript table.
- Figure 1F uses the unweighted mean of channel MSA values. Well-level MSA in later analyses uses a spike-weighted definition.
- Figure 3 grouping, cross-timepoint electrode matching, Figure 4/8 minute windows, and Figure 8 colour limits are unchanged from the saved manuscript analysis.
- No license file is included in this release.

## Repository layout

```text
MEA_LoDA_method_code/
├── data/                 Input recordings
├── results/              Saved analysis outputs
├── figures/              Official manuscript TIFFs
├── scripts/              Analysis and plotting scripts
├── src/                  Shared analysis and plotting functions
├── run_all_analysis.m    Recompute saved results from data/
└── run_all_figures.m     Redraw the eight figures from results/
```
