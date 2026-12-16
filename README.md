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

To run an experiment, select the desired script in MATLAB and click Run.

Note: The experiment scripts use scaled down simulation parameters, including fewer simulation rounds and trials, to reduce execution time and make the experiments easier to reproduce. The full experiments presented in the report require significantly longer execution times. Therefore, the generated results may differ numerically from those in the report while demonstrating the same experimental comparisons.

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