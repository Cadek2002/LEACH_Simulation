# LEACH_Simulation

MATLAB simulation for comparing clustering and routing algorithms in Wireless Sensor Networks (WSNs).

## Overview

This repository houses the code used to simulate and evaluate WSN clustering and routing protocols .

* **MATLAB Version:** MATLAB R2026a
* **Dependencies:** Standard MATLAB library only, no external toolboxes or third-party downloads required.

## MATLAB Setup & Runtime Instructions

### 1. Obtain and Open the Repository
1. Clone or download the `LEACH_Simulation` repository to a local directory (for example, `~/Documents/MATLAB/LEACH_Simulation`).
2. Launch **MATLAB R2026a**.
3. In the **Current Folder** pane, navigate to the root `LEACH_Simulation` directory.
4. The Following scripts were pre-configured to reproduce the partial results of the expiriment (the full results take hours to run)
  a. CRPIDE Reproduction of Paper Results in our Simulator: CRPIDE_Recreation.m
  b.

### 2. Custom Parameter Sets
For running custom sets of CRPIDE and our modifications, Run WSN_LEACH_Simulator.m, adjusting the "Simulations" Object to include whatever algorithms parameters are needed, adjust the global parameters (WSN setup, Trial number) in the struct above.
  
### 3. Experiment Reproduction Scripts
The following scripts are pre-configured to reproduce the experiments presented in the project report:

| Script Name | Associated Figure | Experiment |
|---|---|---|
| `f4_multi_hop_test.m` | Figure 15 (Appendix) | Multi-Hop Candidacy Factor (f4) |
| `f5_dynamic_energy_test.m` | Figure 11 | Residual Energy Factor (f5) |
| `IDE_optimization_interval_test.m` | Figure 12 | IDE Optimization Interval |
| `IDE_population_size_test.m` | Figure 13 | IDE Population Size |
| `IDE_iteration_count_test.m` | Figure 14 | IDE Iteration Count |

To run an experiment, select the desired script in MATLAB and click Run.

Note: The experiment scripts use scaled down simulation parameters, including fewer simulation rounds and trials, to reduce execution time and make the experiments easier to reproduce. The full experiments presented in the report require significantly longer execution times. Therefore, the generated results may differ numerically from those in the report while demonstrating the same experimental comparisons.