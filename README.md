# MEA Network Dynamics

A network-oriented MATLAB framework for characterizing neuronal synchrony, network burst dynamics, and spatiotemporal organization in multi-electrode array (MEA) recordings.

## Overview

Neuronal network activity is characterized by how individual recording sites coordinate their firing, how network bursts evolve over time, and how spatial and temporal patterns of activity are organized across the network.

This framework uses Local Density of Amplitude (LoDA) to integrate spike timing and amplitude information, identify synchronized channels, and reconstruct network-level activity. It further characterizes network burst waveforms, burst-cycle structure, and the relative contribution and temporal sequence of individual channels.

The accompanying datasets demonstrate its application to neuronal network maturation and acute pharmacological stimulation with 4-aminopyridine (4-AP).

## Key features

- Channel-level spike rate and amplitude analysis
- LoDA-based identification of synchronized neuronal activity
- Network burst detection and waveform reconstruction
- Quantification of network burst dynamics and cycle structure
- Spatiotemporal characterization of channel contribution and sequence
- Longitudinal and pharmacological analysis of neuronal networks

## Associated publication

The accompanying manuscript is in preparation.

## Requirements

- MATLAB R2023b (tested version)
- Statistics and Machine Learning Toolbox (`fitrm`, `ranova`, `multcompare`, `ttest`, `ttest2`, `tiedrank`, `corr`)
- Signal Processing Toolbox (`findpeaks`)

The Signal Processing Toolbox is required when network bursts are recomputed from event data, because `src/NBP/computeNetworkBurstPeriod.m` calls `findpeaks`. Pairwise Pearson correlations use MATLAB `corrcoef`.

## Quick start

Run MATLAB from the repository root.

To redraw the eight manuscript figures from the saved files in `results/`:

```matlab
run_all_figures
```

This writes the eight TIFF files in `figures/` and overwrites any existing copies.

To recompute the saved results from `data/` and then redraw the figures:

```matlab
run_all_analysis
run_all_figures
```

`run_all_analysis` writes the nine root-level MAT files in `results/` and the Figure 6 statistics files in `results/statistics/AnalysisDevNB/`. It overwrites those outputs.

Run these commands on a copy of the repository if the saved results or figures should be kept unchanged. Each analysis or plotting script can also be run on its own from the repository.

## Input data

The three MAT files contain preprocessed spike-event tables.

| File | Table | Fields |
|---|---|---|
| `data/data_dev.mat` | `data_dev` | `ChannelLabel`, `WellID`, `Timestamp_ms`, `Spike_amp_\muV`, `Timepoint` |
| `data/data_stim_pre.mat` | `data_stim_pre` | `ChannelLabel`, `WellID`, `Timestamp_ms`, `Spike_amp_\muV`, `Treatment` |
| `data/data_stim_post.mat` | `data_stim_post` | `ChannelLabel`, `WellID`, `Timestamp_ms`, `Spike_amp_\muV`, `Treatment` |

`Timestamp_ms` is in milliseconds. The amplitude field is stored as `Spike_amp_\muV` and is in µV.

In the developmental table, `Timepoint` values 1–5 correspond to DIV21, DIV28, DIV29, DIV32, and DIV35. The developmental dataset contains 36 wells.

In the stimulation tables, `Treatment` 1 is Water and `Treatment` 2 is 4-AP. Each group contains 8 wells. The same well before and after stimulation is identified by `Treatment` and `WellID`.

Most analyses use a 300,000 ms recording window. The Figure 4 minute-level analysis and the Figure 8 analysis use 60,000 ms windows.

## Analysis pipeline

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

Figure 2 analysis depends on the Figure 1 example file `results/LoDA_sync_example.mat`. Figure 2 plotting reads `results/NBP_SW_ST_example.mat` and `results/LoDA_sync_example.mat`.

`results/LoDA_sync_example.mat` stores:

- `w_LoDA`, `w_sync`: LoDA and synchrony results for the example well
- `r2Raster`: channel-by-channel Pearson r² from the raster matrix, used by Fig. 1B
- `r2AmpRaster`: channel-by-channel Pearson r² from the amplitude-raster matrix, used by Fig. 1E
- `w_sync.r2channelPair`: channel-by-channel Pearson r² from LoDA, used by Fig. 1H

If `r2Raster` or `r2AmpRaster` is missing, run `scripts/example_LoDA_sync.m` before plotting Figure 1.

## Repository structure

```text
MEA-Network-Dynamics/
├── data/                 Input recordings
├── results/              Saved analysis outputs
├── figures/              Official manuscript TIFFs
├── scripts/              Analysis and plotting scripts
├── src/                  Shared analysis and plotting functions
├── run_all_analysis.m    Recompute saved results from data/
└── run_all_figures.m     Redraw the eight figures from results/
```

## Reproducibility

The repository can redraw the eight manuscript figures from the saved `results/` files, or recompute those results from the three input recordings in `data/` and then redraw the figures. It does not automatically regenerate every manuscript table.

Figure 6 C–F use a one-way repeated-measures ANOVA across DIV29, DIV32, and DIV35, with Bonferroni correction of the three pairwise comparisons within each metric. The saved tables are `results/statistics/AnalysisDevNB/AnalysisDevNB_summary.csv`, `AnalysisDevNB_anova.csv`, and `AnalysisDevNB_pairwise.csv`.

Figures 3, 5, and 7 compute their displayed tests inside the plotting scripts. Those tests are not written to a separate statistics archive.

Figure 1F uses the unweighted mean of channel MSA values. Well-level MSA in later analyses uses a spike-weighted definition.

Figure 3 grouping, cross-timepoint electrode matching, Figure 4/8 minute windows, and Figure 8 colour limits are unchanged from the saved manuscript analysis.

## Citation

Citation details will be added when the manuscript and software version are finalized.

## License

No license has been specified for this repository.
