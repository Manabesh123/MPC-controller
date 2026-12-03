# Two-Area Microgrid Load-Frequency Control

This project models load-frequency control (LFC) in a two-area microgrid and compares three controllers:

- Conventional PID
- PSO-tuned PID (PSO-PID)
- Model Predictive Control (MPC)

The model is implemented in MATLAB/Simulink. It studies how the controllers respond to load and renewable-power disturbances by comparing frequency deviations in both areas and tie-line power deviation.

## Project objectives

- Build a two-area microgrid model with frequency and tie-line dynamics.
- Implement and compare PID, PSO-PID and MPC control.
- Tune PID parameters using Particle Swarm Optimization.
- Evaluate controller responses under multiple simulation scenarios.
- Compare performance using response plots and error-based indices such as IAE, ISE, ITAE and ITSE.

## Model overview

The Simulink model represents two interconnected microgrid areas. Each area includes its modeled generation and frequency-response dynamics. A tie-line connects the areas and allows power exchange.

The main outputs examined are:

- `delF1` — frequency deviation in Area 1
- `delF2` — frequency deviation in Area 2
- `delPtie` — tie-line power deviation

The MPC plant model uses the following signal ordering:

**Manipulated inputs**

1. `DeltaPc1` — Area 1 control command
2. `DeltaPc2` — Area 2 control command

**Measured disturbances**

1. `DeltaPL1` — Area 1 load disturbance
2. `DeltaPL2` — Area 2 load disturbance
3. `PVcmd` — PV command or disturbance signal
4. `Windcmd` — wind command or disturbance signal

**MPC measured outputs**

1. `delF1`
2. `delF2`
3. `delPtie`
4. `intF1` — integrated Area 1 frequency deviation
5. `intF2` — integrated Area 2 frequency deviation
6. `intPtie` — integrated tie-line power deviation

Keep this ordering consistent between the state-space model, MPC object and Simulink connections.

## Controllers

### PID

The baseline PID controller acts on the control error. Its proportional, integral and derivative terms respond to present error, accumulated error and error rate, respectively. The resulting control command influences the generation response through the governor and turbine paths.

### PSO-PID

The PSO-PID controller uses Particle Swarm Optimization to search for PID parameter values. Each particle represents a candidate parameter vector. The Simulink model is simulated for each candidate, and the objective function scores its response using the logged performance signal. The particles update their positions using their own best result and the swarm's best result until the iteration limit or stopping criterion is reached.

Check `PSOwithboundingvelocity1.m` and `ObjectiveFunction.m` for the exact parameter order, search bounds, objective calculation and stopping settings used in a particular run.

### MPC

The MPC controller uses a state-space prediction model to forecast future output behavior. At each sample, it optimizes future control moves subject to its weights and constraints, applies the first move, then repeats using updated measurements.

The saved design metadata lists a sample time of 0.02 s, a prediction horizon of 150 samples and a control horizon of 50 samples. These correspond to a 3 s prediction horizon and a 1 s control horizon. Confirm the actual values in the loaded MPC object before reporting them as the settings used in a simulation.

## Performance measures

For an error signal \(e(t)\), the project considers these integral performance indices:

- **IAE** — Integral of Absolute Error: \(\int_0^T |e(t)|\,dt\)
- **ISE** — Integral of Squared Error: \(\int_0^T e^2(t)\,dt\)
- **ITAE** — Integral of Time-weighted Absolute Error: \(\int_0^T t|e(t)|\,dt\)
- **ITSE** — Integral of Time-weighted Squared Error: \(\int_0^T te^2(t)\,dt\)

The objective function determines which signal or combination of signals contributes to the optimization score. Review its implementation before interpreting or comparing reported objective values.

## Repository contents

Files may include:

- `adaptive_mpc_vs_mpc_vs_pid.slx` — Simulink model
- `PSOwithboundingvelocity1.m` — PSO optimization script
- `ObjectiveFunction.m` — objective function called by the PSO script
- `mpc_LFC_advanced.mat` — saved MPC controller and design data
- `mpc_LFC_advanced_ABCD.mat` — MPC state-space matrices and related metadata, if included
- `mpc_LFC_adaptive_robust.mat` — additional MPC controller data, if included
- `figures/` — exported comparison plots and MATLAB `.fig` files, if included

Confirm that the repository contains each listed file before publishing this README.

## Requirements

- MATLAB with Simulink
- Model Predictive Control Toolbox for the MPC controller
- Any additional MATLAB toolboxes required by the model or optimization scripts
- A MATLAB release compatible with the Simulink model and saved controller object

MATLAB `.mat` files containing toolbox objects may depend on the MATLAB release and installed toolboxes. If MATLAB reports a class or compatibility error, recreate the MPC object in the target MATLAB release using the saved numeric matrices and design settings.

## Running the simulations

1. Clone or download this repository.
2. Open MATLAB and set the Current Folder to the repository directory.
3. Check that the required MATLAB toolboxes are installed.
4. Open `adaptive_mpc_vs_mpc_vs_pid.slx`.
5. Load or create the required controller variables and confirm the MPC Controller block points to the intended MPC object.
6. Select the desired controller and scenario using the model's switches or configuration.
7. Run the simulation.
8. Inspect the logged outputs and compare `delF1`, `delF2` and `delPtie`.

Run the PSO optimization separately using `PSOwithboundingvelocity1.m`. Confirm the model name, objective signal, simulation duration and parameter bounds in the script before starting an optimization run.

## Reproducibility notes

- Use the same disturbance scenario, simulation duration, solver settings and initial conditions when comparing controllers.
- Confirm the objective function uses the intended logged signal and output channels.
- Record the selected PID parameters, PSO settings and MPC object properties for each reported run.
- Treat the saved `design` structure as metadata. Inspect the actual MPC object to confirm its weights, limits, horizons and sample time.
- Do not infer stability or robustness from a single response plot or one optimization run. Evaluate the model across the selected scenarios and parameter variations.

## Results

Add the final comparison figures and performance tables here after confirming that each plot and metric corresponds to the same scenario and controller configuration.

## Limitations and future work

Further work can assess closed-loop stability and robustness under parameter uncertainty, renewable-generation variation, load changes, measurement noise and model mismatch. The controller comparison can also be extended by examining actuator limits, control effort and repeated PSO runs.

