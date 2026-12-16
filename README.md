# Rotary Inverted Pendulum — Modeling, PD, LQR and Swing-Up

Mathematical modeling, Simulink simulation, and experimental control of a **Quanser QUBE-Servo 3 rotary inverted pendulum**, developed for **ELE 443 — Control Systems Lab, Fall 2026, Lebanese American University**.

**Authors:** Jean Paul Zammar and Christopher Issa.

The project progresses from a nonlinear mechanical model to upright and downward linearizations, PD and LQR balancing controllers, reference-tracking and disturbance-rejection simulations, hardware experiments, and energy-based swing-up with switching to LQR near upright.

The report records upright balancing on hardware and successful swing-up. Sustained automatic capture and balancing after swing-up is not established by the supplied evidence. Simulation results and hardware observations are distinguished below.

## Project contents

| File or folder | Purpose |
| --- | --- |
| [Control_Project_Report.docx](Control_Project_Report.docx) | Final report with derivation, model diagrams, plots, tuning, and experimental discussion |
| [QUBE_Servo3_Final_Project.pptx](QUBE_Servo3_Final_Project.pptx) | Final project presentation |
| [docs/notation.md](docs/notation.md) | Coordinates, units, inertia definitions, and assumptions |
| [docs/modeling.md](docs/modeling.md) | Detailed derivation and both equilibrium linearizations |
| [docs/parameters.md](docs/parameters.md) | Final parameters, derived constants, and numerical matrices |
| [init_project.m](init_project.m) | Added reproducibility script: defines both models, outputs, initial conditions, LQR gains, and swing-up settings |
| [Values.m](Values.m) | Original submitted swing-up parameter and LQR-gain script |
| [Simulation_Diagrams](Simulation_Diagrams) | Original simulation models |
| [Hardware_Diagrams](Hardware_Diagrams) | Original QUARC hardware models |

The report, presentation, `Values.m`, and `.slx` files are preserved as submitted. The Markdown documentation and `init_project.m` align the repository with the final report and identify saved-model configuration issues.

## System and conventions

The motor rotates a horizontal arm, while an unactuated pendulum swings about the hinge at its end. The motor voltage is the only control input.

| Quantity | Definition | Unit |
| --- | --- | --- |
| $\theta$ | Arm angle about the vertical motor axis | rad |
| $\alpha$ | Pendulum angle measured from upward vertical | rad |
| $\delta=\alpha-\pi$ | Small deviation from downward | rad |
| $V_m$ | Applied motor voltage | V |
| $r$ | Motor-axis-to-hinge distance | m |
| $l=L_p/2$ | Hinge-to-pendulum-center-of-mass distance | m |

At $\theta=0$, the arm points along $+X$ and positive $\alpha$ tilts toward $-Y$. Upright is $\alpha=0$; downward is $\alpha=\pi$.

The upright state and measured angle outputs are:

$$
x=\begin{bmatrix}\theta&\alpha&\dot\theta&\dot\alpha\end{bmatrix}^{T},\qquad
u=V_m,\qquad
y=\begin{bmatrix}\theta&\alpha\end{bmatrix}^{T}.
$$

Control calculations use radians. Most balancing plots display degrees; the report's downward square-wave plots use radians. Encoder measurements in hardware pass through scaling, sign conversion, and pendulum-angle wrapping.

## Mathematical model

### Parameters and inertia assumption

| Parameter | Value | Meaning |
| --- | ---: | --- |
| $m_r$ | 0.095 kg | Arm mass |
| $r$ | 0.085 m | Arm radius |
| $m$ | 0.024 kg | Pendulum mass |
| $L_p$ | 0.129 m | Full pendulum length |
| $l$ | 0.0645 m | Pendulum center-of-mass distance |
| $g$ | 9.81 m/s² | Gravity |
| $b_r$ | $1.0\times10^{-3}$ N·m·s/rad | Arm damping |
| $b_p$ | $5.0\times10^{-5}$ N·m·s/rad | Pendulum damping |
| $R_m$ | 7.5 Ω | Motor resistance |
| $k_t$ | 0.0422 N·m/A | Torque constant |
| $k_e$ | 0.0422 V·s/rad | Back-EMF constant |

To match the final report and reference course matrices, this repository adopts:

$$
J_r=\frac{m_r r^2}{12}.
$$

This is an explicit **course-model assumption**. A uniform slender arm rotating about an end pivot would instead have inertia $m_r r^2/3$. The appropriate physical value depends on the actual geometry and axis. The earlier repository used the end-pivot expression; its numerical matrices are superseded here.

For the pendulum and the grouped coefficients:

$$
J_c=\frac{mL_p^2}{12},\qquad J_p=J_c+ml^2=\frac{mL_p^2}{3},
$$

$$
J_a=J_r+mr^2,\qquad h=mrl,\qquad\gamma=mgl,\qquad\Delta=J_aJ_p-h^2.
$$

$J_c$ is pendulum inertia about its center of mass; $J_p$ is pendulum inertia about its hinge. They are not interchangeable. The numerical model neglects separate rotor/hub inertia, motor inductance, and pendulum longitudinal inertia, and uses viscous friction.

### Geometry and energies

The pendulum center of mass is:

$$
X_G=r\cos\theta+l\sin\alpha\sin\theta,\quad
Y_G=r\sin\theta-l\sin\alpha\cos\theta,\quad
Z_G=l\cos\alpha.
$$

Differentiating gives:

$$
v_G^2=(r^2+l^2\sin^2\alpha)\dot\theta^2+l^2\dot\alpha^2-2rl\cos\alpha\dot\theta\dot\alpha.
$$

Adding arm rotation, pendulum translation, and pendulum rotation gives:

$$
T=\frac12(J_a+J_p\sin^2\alpha)\dot\theta^2+\frac12J_p\dot\alpha^2-h\cos\alpha\dot\theta\dot\alpha,
\qquad V=\gamma\cos\alpha.
$$

Apply Euler–Lagrange to $\mathcal L=T-V$ with $Q_\theta=\tau-b_r\dot\theta$ and $Q_\alpha=-b_p\dot\alpha$.

Neglecting motor inductance:

$$
V_m=R_mi+k_e\dot\theta,\qquad\tau=k_ti=k_vV_m-\frac{k_tk_e}{R_m}\dot\theta,
$$

$$
k_v=\frac{k_t}{R_m},\qquad b_{\mathrm{eff}}=b_r+\frac{k_tk_e}{R_m}.
$$

### Nonlinear voltage-input equations

$$
(J_a+J_p\sin^2\alpha)\ddot\theta-h\cos\alpha\ddot\alpha
+2J_p\sin\alpha\cos\alpha\dot\theta\dot\alpha+h\sin\alpha\dot\alpha^2
+b_{\mathrm{eff}}\dot\theta=k_vV_m,
$$

$$
J_p\ddot\alpha-h\cos\alpha\ddot\theta-J_p\sin\alpha\cos\alpha\dot\theta^2
-\gamma\sin\alpha+b_p\dot\alpha=0.
$$

### Upright linearization

For small deviations about $\alpha=0$ at rest:

$$
J_a\ddot\theta-h\ddot\alpha+b_{\mathrm{eff}}\dot\theta=k_vV_m,
\qquad
-h\ddot\theta+J_p\ddot\alpha+b_p\dot\alpha-\gamma\alpha=0.
$$

Writing $\dot x=A_{\mathrm{up}}x+B_{\mathrm{up}}u$ gives:

$$
A_{\mathrm{up}}=\begin{bmatrix}
0&0&1&0\\
0&0&0&1\\
0&149.27510&-12.30702&-0.49149\\
0&261.60911&-12.16392&-0.86136
\end{bmatrix},\qquad
B_{\mathrm{up}}=\begin{bmatrix}0\\0\\55.96005\\55.30935\end{bmatrix}.
$$

$$
C=\begin{bmatrix}1&0&0&0\\0&1&0&0\end{bmatrix},\qquad D=\begin{bmatrix}0\\0\end{bmatrix}.
$$

The positive gravitational term reflects upright instability. The linear model describes local motion and does not validate behavior over a full swing-up trajectory.

### Downward linearization

With $\delta=\alpha-\pi$ and $x_d=[\theta,\delta,\dot\theta,\dot\delta]^T$:

$$
J_a\ddot\theta+h\ddot\delta+b_{\mathrm{eff}}\dot\theta=k_vV_m,
\qquad
h\ddot\theta+J_p\ddot\delta+b_p\dot\delta+\gamma\delta=0.
$$

$$
A_{\mathrm{down}}=\begin{bmatrix}
0&0&1&0\\
0&0&0&1\\
0&149.27510&-12.30702&0.49149\\
0&-261.60911&12.16392&-0.86136
\end{bmatrix},\qquad
B_{\mathrm{down}}=\begin{bmatrix}0\\0\\55.96005\\-55.30935\end{bmatrix}.
$$

$C$ and $D$ retain the same dimensions and entries, but the second output is $\delta$. Recover the absolute angle with $\alpha=\pi+\delta$.

## Controllers

### PD balancing

Two PD loops regulate arm position and pendulum tilt. Their combined voltage command is limited to ±10 V.

| Setting discussed in the report | Arm proportional | Arm derivative | Pendulum proportional | Pendulum derivative |
| --- | ---: | ---: | ---: | ---: |
| Initial simulation tuning | −2 | −2 | 30 | 2.5 |
| Selected simulation tuning | −2 | −1 | 30 | 2.5 |
| First hardware setting | −2 | −1 | 30 | 2.4 |
| Alternative hardware setting | −2.8 | −1.4 | 20 | 2.8 |

These are gains in the report's feedback arrangement; the summing signs and signal units in the diagrams are part of the controller definition. The saved models represent particular tuning snapshots rather than every reported experiment.

The arm derivative change reduced simulated peak excursions, with a longer settling transient. Integral action was not needed for the initial balancing simulations; hardware tests still showed position offsets. Hardware balancing is enabled within ±10° of upright.

### LQR balancing

The LQR minimizes:

$$
J=\int_0^\infty(x^TQx+RV_m^2)\,dt,\qquad Q=\operatorname{diag}(25,100,1,1),\quad R=1.
$$

The zero-reference law is $V_m=-Kx$. The implemented reference form is $V_m=K(x_{\mathrm{ref}}-x)$, with an arm-position target and zero pendulum/velocity targets.

```matlab
Q = diag([25, 100, 1, 1]);
R = 1;
[K, S, poles_LQR] = lqr(A_up, B_up, Q, R);
```

The submitted gain vector in `Values.m` is:

$$
K=\begin{bmatrix}-5&46.77386762&-2.38587173&4.06158930\end{bmatrix}.
$$

Recomputing from the unrounded parameters gives nearly identical gains; the small difference is consistent with numerical rounding in the design matrices. The ideal closed-loop poles are approximately $-81.85$, $-10.35$, and $-6.05\pm j1.05$.

Simulations expose all four states using `C_states = eye(4)` and `D_states = zeros(4,1)`. Hardware measures the two angles and estimates velocities with filtered derivatives. The final motor command is limited to ±10 V.

### Energy-based swing-up

The swing-up controller estimates pendulum energy relative to upright at rest:

$$
E=\frac12J_p\dot\alpha^2+\gamma(\cos\alpha-1).
$$

Thus $E=-2\gamma$ at rest downward and $E=0$ at rest upright. This is a simplified pendulum-energy estimate, not the complete coupled mechanical energy.

$$
s=\operatorname{sign}(\dot\alpha\cos\alpha),\qquad
V_E=-\mathrm{sw\_sign}\,\mu E s.
$$

If $s=0$, the implementation replaces it with 1 to initiate motion. After limiting $V_E$ to ±5 V, it adds arm centering and clamps the total command:

$$
V_m=\operatorname{sat}_{\pm10}\!\left(\operatorname{sat}_{\pm5}(V_E)-k_c\theta\right).
$$

| Parameter | Submitted value |
| --- | ---: |
| $\mu$ | 100 V/J |
| $V_s$ | 5 V |
| $k_c$ | 0.1 V/rad |
| `sw_sign` | 1 |
| `sw_angle` | $10\pi/180$ rad |

Outside ±10° of upright, `bonus.slx` selects swing-up; inside the region, it selects LQR balancing. It returns to swing-up if the pendulum leaves the region. Capture also depends on angular velocity: an angle-only threshold does not guarantee sustained balance after swing-up.

## Experiments and reported results

The following values are approximate readings reported from the supplied plots, not a new automated benchmark.

| Experiment | Reported observation |
| --- | --- |
| Upright, zero input, initial tilt 0.5° | Open-loop response departs from upright, demonstrating local instability |
| Downward, ±1 V square wave at 1 Hz | Repeated forced response about downward; the second output is $\delta$ in radians |
| PD, initial tilt increased from 0.5° to 4° | Larger arm and pendulum excursions; recovery in both simulated cases |
| PD tuning at 4° initial tilt | Changing arm derivative gain from −2 to −1 reduced peak arm motion from about 11.8° to 7.7° and pendulum undershoot from about −7.5° to −3.4° |
| LQR versus PD, 4° initial tilt | LQR pendulum undershoot about −1.4° versus −3.4°; similar peak arm displacement around 7.5–7.7° |
| 5° arm-reference step at 2 s | LQR had negligible arm overshoot; PD reached about 8.5°. Peak pendulum tilt about 0.52° versus 2.8°, and peak voltage about 0.44 V versus 4.54 V, respectively |
| 0.5 V disturbance pulse, 2–2.1 s | LQR peak arm deviation about 1.4° versus PD 3.1°; pendulum deviation about 0.6° versus 0.85°; LQR settled sooner |
| Hardware PD | Upright balancing with persistent arm oscillations and offset; alternative gains reduced oscillations but weakened recovery after a push |
| Hardware LQR | Smoother arm motion, fewer oscillations, and a reported residual offset of roughly 1–2° |
| Swing-up | Successful swing-up reported with the settings above; sustained automatic post-swing-up balance is not established |

The hardware PD and LQR plots have different displayed reference traces, so their comparison is qualitative. Initial movements while manually raising the pendulum are not controller step responses. Possible sources of simulation/hardware differences include friction, model assumptions, encoder quantization, derivative noise, sampling, and delays. The plots do not identify a single cause.

## Software and hardware requirements

- MATLAB and Simulink. Simulation models are saved in **R2026b**; hardware models are saved in **R2024a**, according to embedded file metadata. They have not been verified in another release. An older release may require an export from a newer MATLAB installation.
- Control System Toolbox to recompute LQR gains with `lqr`. The supplied constant gain vector can be used without calling `lqr`.
- Quanser QUARC Targets, compatible QUBE-Servo 3 drivers, and the laboratory's supported compiler/target configuration for hardware builds.
- A QUBE-Servo 3 with rotary-pendulum attachment for physical experiments. Ordinary state-space simulations do not require the apparatus.

## Run the simulations

1. Download or clone this repository and set MATLAB's Current Folder to its root.
2. Initialize the final-report model in the base workspace:

   ```matlab
   run('init_project.m');
   ```

3. Select a model and set initial conditions for the intended experiment:

   | Model | Purpose | Workspace configuration |
   | --- | --- | --- |
   | `Simulation_Diagrams/ZeroInput_Simulation.slx` | Upright open-loop instability | `x0 = [0; 0.5*pi/180; 0; 0];` |
   | `Simulation_Diagrams/PD_Control.slx` | PD recovery | `x0 = [0; 4*pi/180; 0; 0];` or the report's 0.5° case |
   | `Simulation_Diagrams/lqr_simulation.slx` | LQR recovery/reference tracking | Use 4° initial tilt for recovery; use `x0 = zeros(4,1);` for an isolated reference-step test |
   | `Simulation_Diagrams/PD_Test.slx` | PD disturbance rejection | `x0 = zeros(4,1);` |
   | `Simulation_Diagrams/lqr_test.slx` | LQR disturbance rejection | `x0 = zeros(4,1);` |
   | `Simulation_Diagrams/Downward_Simulation.slx` | Downward forced response | Apply the block settings below |

4. Open the model, verify the input source and saturation settings for the selected test, then run it and inspect its scopes.

For an isolated recovery test in `lqr_simulation.slx`, disable the saved 5° reference step (set its final value to zero). For the reference test, retain the 5° step at 2 s and use zero initial conditions. `PD_Control.slx` is saved with constant references; recreating the report's PD tracking test requires an arm-reference Step block, with the appropriate degree/radian conversion for that diagram.

### Saved downward-model configuration

The submitted `Downward_Simulation.slx` still refers to `A_up`, `B_up`, and `x0`. Before running the downward test, change its State-Space block fields to:

| Field | Value |
| --- | --- |
| A | `A_down` |
| B | `B_down` |
| C | `C` |
| D | `D` |
| Initial conditions | `x0_down` |

Verify that the Signal Generator uses a square wave with amplitude 1 V, frequency 1 Hz, and frequency units set to Hz. The final report's downward equations describe the intended experiment; the original saved block references are preserved in this repository and require the adjustment above.

Do not load the original `Simulation_Diagrams/matlab.mat` as initialization. It stores the earlier inertia model under variables `A` and `B` and does not initialize the final `A_up`/`B_up` variables. It is omitted from this source distribution. `Values.m` alone also does not define the state-space matrices; use `init_project.m`.

### Hardware models

| Model | Purpose |
| --- | --- |
| `Hardware_Diagrams/qs3_balance.slx` | PD balancing |
| `Hardware_Diagrams/hardwarelqr.slx` | LQR balancing |
| `Hardware_Diagrams/bonus.slx` | Energy-based swing-up and switching to LQR |

Run `init_project.m`, open the selected hardware model, and verify the QUARC target, QUBE board connection, encoder signs, references, and tuning. Hardware models are saved with a fixed step of **0.002 s**. Confirm solver and target compatibility in the laboratory installation before building and connecting. Keep the arm's travel area clear and be ready to stop the motor during physical tests.

## Limitations and further work

- Linear balancing simulations use local models; they do not establish large-angle recovery.
- The adopted arm inertia is a course-model assumption and could be refined using hardware identification.
- The submitted diagrams are snapshots; some test inputs and gains must be configured to reproduce individual report figures.
- Hardware comparisons lack identical recorded references and raw time-series logs for a controlled numerical benchmark.
- The archive contains report/presentation figures but no standalone demonstration video or complete exported experiment dataset.
- Swing-up capture could be improved by considering angular velocity and switching hysteresis in addition to angle.

## References and attribution

- Final ELE 443 project report and presentation included above: project-specific derivation, settings, and observations.
- [Quanser QUBE-Servo 3 User Manual, Table 2.2](https://www.made-for-science.com/en/quanser/?df=made-for-science-quanser-qube-servo-3-usermanual.pdf): hardware parameters; manufacturer-authored manual hosted by a distributor.
- ELE 443 course project brief: assignment objectives and specified damping values. The original handout is not redistributed here.
- Hardware diagrams use Quanser QUARC blocks and contain pre-existing template metadata. Their presence does not imply that the underlying libraries or template framework were authored by this project's team. Third-party tools retain their respective ownership and licensing terms.
