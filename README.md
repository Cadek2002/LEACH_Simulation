# LEACH_Simulation

MATLAB simulation for comparing clustering and routing algorithms in Wireless Sensor Networks (WSNs).

## Overview

`LEACH_Simulation` provides reproducible simulations for evaluating WSN clustering and routing protocols across network rounds and energy models.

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

###2. Custom Parameter Sets
For running custom sets of CRPIDE and our modifications, Run WSN_LEACH_Simulator.m, adjusting the "Simulations" Object to include whatever algorithms parameters are needed, adjust the global parameters (WSN setup, Trial number) in the struct above.
  
