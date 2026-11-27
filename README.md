# Grey-box dynamic equivalent of a low-voltage Active Distribution Network

MATLAB/Simulink code of the Master's thesis *"Developing a grey-box dynamic equivalent model of modern power distribution networks"* (Cyril Baudoux, UMONS, Faculté Polytechnique, 2026).

Promoter: Prof. Bashir Bakhshideh Zad. Co-promoters: Prof. Olivier Deblecker and Dr. Ir. Jean-François Toubeau.

## Overview

The goal is to reproduce the fast active and reactive power response of an inverter-rich LV network, seen from the Point of Common Coupling (PCC), with a reduced-order and physically interpretable model. Parameters are identified with a Genetic Algorithm (`ga`) followed by a local refinement (`fmincon`), by comparing EMT simulations with a reference ("ground truth").

Four converter controls are studied:

| Name in the code | Control | Suffix of variables |
|---|---|---|
| `PQ_GFL` | Grid-following, P-Q control | `pq` |
| `PV_GFL` | Grid-following, P-V control | `pv` |
| `VC_GFM` | Grid-forming, voltage controlled | `vc` |
| `CC_GFM` | Grid-forming, current controlled | `cc` |

The composite equivalents are `PV_CC` (pvGFL + ccGFM) and `PV_CC_ERM` (pvGFL + ccGFM + Exponential Recovery load Model).

## Requirements

- MATLAB / Simulink **R2023b**
- Simscape and Simscape Electrical
- Global Optimization Toolbox (`ga`)
- Optimization Toolbox (`fmincon`)
- Parallel Computing Toolbox (`parsim`, `gcp`)
- Statistics and Machine Learning Toolbox (`lhsdesign`, `corr`)
- [VSC_Lib](https://github.com/l2ep-epmlab/VSC_Lib) (L2EP), required by the converter blocks and the load flow. It is not included in this repository.

## Repository structure

```
.
├── init.m                      Parameters for the single and multi-converter models
├── init_ADN.m                  Parameters for the ADN reference network
├── Single_Converter_Models/    One converter connected to the grid equivalent (.slx)
├── Multi_Converter_Models/     Composite models, ADN, and pre-initialised PV_CC models
├── GT_generation/              Ground truth scripts and saved results (.mat)
├── 0 - Sensitivity Analyses/   One-At-A-Time and Latin Hypercube / Spearman analyses
├── 1 - GA for a Single Converter/
└── 2 - GA for Multiconverter systems/
```

## Getting started

1. Install VSC_Lib and add it to the MATLAB path.
2. Clone this repository and open its root folder in MATLAB.
3. Set up the path and the base workspace:

```matlab
addpath(genpath(pwd));
init            % use init_ADN for the ADN reference network
```

Scripts save their outputs in sub-folders of the **current folder**.

Some scripts of step 2 contain absolute paths (`C:\Users\...`) in `wrapperDir` and `sweepDir`. Replace them with your own folders.

## Workflow

### Ground truth generation

The reference results are already provided as `.mat` files. To regenerate them:

| Script | Model | Provided file |
|---|---|---|
| `PQ_GT.m`, `PV_GT.m`, `VC_GT.m`, `CC_GT.m` | Single converters | `GT_PQ`, `GT_PV`, `GT_VC`, `GT_CC` |
| `PV_CC_GT.m` | pvGFL + ccGFM | `GT_PV_CC` (the script saves it as `GT_Combined.mat`) |
| `complex_composition_GT.m` | Four converters | `GT_complex_composition` |
| `ADN_GT.m` | Active Distribution Network | `GT_ADN` |

### Step 0: Sensitivity analyses

- `One At A Time/OAT_*.m`: each parameter is set to its minimum and maximum while the others stay at mid-range (MAE and RMSE).
- `Spearman Correlation/Spearman_sensitivity_Analysis_*.m`: 200 Latin Hypercube samples per scenario, ITAE indicator and Spearman rank correlation.

### Step 1: Single converter identification

`MSE_PQ_for_<target>.m` fits the `PQ_GFL` model to the ground truth of `<target>` (`PQ`, `PV`, `VC` or `CC`). `comparison_MSE_PQ_for_<target>.m` plots the result.

Define the downsampling ratio before running them:

```matlab
downsample_step = 100;
MSE_PQ_for_CC
comparison_MSE_PQ_for_CC
```

### Step 2: Multi-converter identification

**Four-converter reference, fitted with `PV_CC` (10 variables)**

1. The 81 pre-initialised models `PV_CC_Ppv*_Pcc*.slx` are provided (regenerate with `Sweep_Generation_PV_CC.m`).
2. Run `GA_PV_CC_on_complex_composition_Pop50_Gen50.m`.
3. Run `comparison_PV_CC_on_complex_50_50.m`.

**ADN reference, fitted with `PV_CC_ERM` (18 variables)**

1. `Sweep_PV_CC_ERM_NOpu_Generation.m` creates the initialised models.
2. Run `GA_PV_CC_ERM_on_ADN.m` (population 60, up to 100 generations).
3. Run `Comparison_PV_CC_ERM_on_ADN.m`.

## Disturbance scenarios

All identification scenarios start at t = 0.5 s and the simulations stop at 1.5 s. The time step of the ground truth and identification study is 50 µs.

| Run | Voltage step ΔE (pu) | Phase jump Δθ (°) | Load step, single and multi-converter (W / var) | Load step, ADN (W / var) |
|---|---|---|---|---|
| 1 | -0.10 | 0 | none | none |
| 2 | -0.05 | 10 | none | none |
| 3 | +0.05 | 5 | none | none |
| 4 | 0 | 0 | 1000 / 0 | 2000 / 0 |
| 5 | 0 | 0 | 400 / 200 | 500 / 10 |
| 6 | 0 | 0 | 600 / 400 | 800 / 50 |

Load values are the block settings (`P_fault`, `Q_fault`) at nominal voltage.

The sensitivity analyses use their own four scenarios, defined at the top of each script.

## Test system

- 400 V, 50 Hz
- Thévenin grid equivalent: base power 100 kVA, SCR = 3, R/X = 0.1
- ADN: one grid-forming converter (6 kVA), two grid-following converters (3 and 4 kVA), static and dynamic loads, R-L lines

## Known limitations

- The following files are used by the scripts but are not in this repository:
  - `log_GA_Evolution_wrapper.m` (GA logging, used by the GA scripts)
  - `PV_CC_ERM_NOpu.slx` (base model of the ADN equivalent), so the ADN identification cannot be run as is
- The equivalent is identified and evaluated on the same disturbances.
- Reactive power is reproduced less accurately than active power.

## Author

Cyril Baudoux, UMONS. Contact: Cyril.BAUDOUX@umons.ac.be
