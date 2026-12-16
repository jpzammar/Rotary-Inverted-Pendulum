# Final numerical parameters and state-space coefficients

This file supersedes the earlier numerical example based on $J_r=m_r r^2/3$. The final report adopts $J_r=m_r r^2/12$ to reproduce the course reference matrices. This is a course-model assumption, not an end-pivot slender-rod formula.

## Input parameters

| MATLAB name | Value | Unit |
| --- | ---: | --- |
| `mr` | 0.095 | kg |
| `r` | 0.085 | m |
| `m` | 0.024 | kg |
| `Lp` | 0.129 | m |
| `l` | 0.0645 | m |
| `g` | 9.81 | m/s² |
| `br` | 0.001 | N·m·s/rad |
| `bp` | 0.00005 | N·m·s/rad |
| `Rm` | 7.5 | Ω |
| `kt` | 0.0422 | N·m/A |
| `ke` | 0.0422 | V·s/rad |

Hardware constants follow the parameter table cited in the final report and README; damping follows the course brief. Gravity and the inertia approximation are stated modeling choices.

## Derived quantities

| Quantity | Formula | Numerical value |
| --- | --- | ---: |
| $J_r$ | $m_r r^2/12$ | 5.71979166667e-05 |
| $J_c$ | $mL_p^2/12$ | 3.3282e-05 |
| $J_p$ | $J_c+ml^2$ | 0.000133128 |
| $J_a$ | $J_r+mr^2$ | 0.000230597916667 |
| $h$ | $mrl$ | 0.00013158 |
| $\gamma$ | $mgl$ | 0.01518588 |
| $k_v$ | $k_t/R_m$ | 0.00562666666667 |
| $b_{\mathrm{eff}}$ | $b_r+k_tk_e/R_m$ | 0.00123744533333 |
| $\Delta$ | $J_aJ_p-h^2$ | 1.338574305e-08 |

The first five quantities have units kg·m²; $\gamma$ has units N·m (equivalently J), $k_v$ has units N·m/V, $b_{\mathrm{eff}}$ has units N·m·s/rad, and $\Delta$ has units kg²·m⁴.

## Upright entries

For the state order $[\theta,\alpha,\dot\theta,\dot\alpha]$:

| Entry | Formula | Numerical value |
| --- | --- | ---: |
| $A_{32}$ | $h\gamma/\Delta$ | 149.2750968651 |
| $A_{33}$ | $-J_pb_{\mathrm{eff}}/\Delta$ | -12.3070211135 |
| $A_{34}$ | $-hb_p/\Delta$ | -0.4914930740 |
| $A_{42}$ | $J_a\gamma/\Delta$ | 261.6091073667 |
| $A_{43}$ | $-hb_{\mathrm{eff}}/\Delta$ | -12.1639162168 |
| $A_{44}$ | $-J_ab_p/\Delta$ | -0.8613564290 |
| $B_3$ | $J_pk_v/\Delta$ | 55.9600522139 |
| $B_4$ | $hk_v/\Delta$ | 55.3093539324 |

$A_{13}=A_{24}=1$. All other entries of $A$ and the first two entries of $B$ are zero. The README displays the complete numerical matrices.

## Downward sign changes

With $\delta=\alpha-\pi$, use the downward state order $[\theta,\delta,\dot\theta,\dot\delta]$. Relative to the upright matrices, reverse the signs of $A_{34}$, $A_{42}$, $A_{43}$, and $B_4$. All other entries retain their values. The second angle output is then $\delta$.

## Output matrices and LQR

For two angle outputs:

$$
C=
\begin{bmatrix}
1 & 0 & 0 & 0 \\
0 & 1 & 0 & 0
\end{bmatrix}
$$

$$
D=
\begin{bmatrix}
0 \\
0
\end{bmatrix}
$$

For full-state simulation output, use `C_states=eye(4)` and `D_states=zeros(4,1)`.

With $Q=\mathrm{diag}(25,100,1,1)$ and $R=1$, an independent continuous Riccati calculation using the unrounded coefficients gives approximately:

$$
K=\begin{bmatrix}-5&46.77382877&-2.38586945&4.06158693\end{bmatrix}.
$$

The submitted `Values.m` instead contains `[-5, 46.77386762, -2.38587173, 4.06158930]`; the difference is very small. `init_project.m` preserves that submitted gain vector. Ideal closed-loop poles are approximately $-81.8533$, $-10.3488$, and $-6.0483\pm j1.0470$.

These are calculated model coefficients and ideal poles, not new hardware measurements. MATLAB/Simulink execution was not performed while preparing this documentation.
