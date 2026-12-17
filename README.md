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
  
### 2. Experiment Reproduction Scripts

The following scripts are pre-configured to reproduce the experiments presented in the project report:

| Script Name | Associated Figure | Experiment |
|---|---|---|
| `f4_multi_hop_test.m` | Figure 15 (Appendix) | Multi-Hop Candidacy Factor (f4) |
| `f5_dynamic_energy_test.m` | Figure 11 | Residual Energy Factor (f5) |
| `IDE_optimization_interval_test.m` | Figure 12 | IDE Optimization Interval |
| `IDE_population_size_test.m` | Figure 13 | IDE Population Size |
| `IDE_iteration_count_test.m` | Figure 14 | IDE Iteration Count |
| `CRPIDE_Recreation.m` | Figure 7 | CRPIDE Reproduction of Paper Results|
| `test_area_100x100.m` | Figures 8–10 | Network Size (100 x 100 m) |
| `test_area_200x200.m` | Figures 8–10 | Network Size (200 x 200 m) |
| `test_area_400x400.m` | Figures 8–10 | Network Size (400 x 400 m) |
| `test_area_800x800.m` | Figures 8–10 | Network Size (800 x 800 m) |
| `test_area_1600x1600.m` | Figures 8–10 | Network Size (1600 x 1600 m) |

To run an experiment, select the desired script in MATLAB and click Run.

Note: Some experiment scripts use scaled down simulation parameters, including fewer simulation rounds and trials, to reduce execution time and make the experiments easier to reproduce.

The network size experiment scripts (`test_area_*.m`) use the full simulation parameters presented in the report, including 1500 simulation rounds and 10 trials. Only the network dimensions are varied between these scripts. These experiments may require several hours to complete.

Due to randomized network generation and optimization, the generated results may differ numerically from those presented in the report.

The original network size experiment results are provided in the `Area Experiment Results/` directory. These results can be used to recreate the figures presented in the report without rerunning the MATLAB simulations.

### 3. Custom Simulation Configuration

For running custom configurations outside the predefined experiments, use `WSN_LEACH_Simulator.m`.

This allows users to configure which algorithms to run and modify general simulation settings, such as the WSN setup and number of trials.

1. Open `WSN_LEACH_Simulator.m`.
2. Adjust the `Simulations` configuration to select the desired algorithms and parameters.
3. Modify the global simulation settings as needed.
4. Run the simulator.

### 4. Custom Experiment Parameters

The experiment reproduction scripts can also be modified to test different parameter values.

1. Open the desired experiment script.
2. Locate the experiment configuration section near the beginning of the script.
3. Adjust the parameters as needed, such as population size, IDE iteration count, optimization interval, simulation rounds, or number of trials.
4. Save and run the script.

**Changes made to an individual experiment script do not automatically affect the configurations in the other scripts.**