%% Initialize the final-report rotary pendulum model (base workspace)
% Added for GitHub reproducibility; original submitted models are unchanged.
% Run this script from the repository root before opening a model.
% Angles: rad; time: s; voltage: V. Alpha=0 upright; alpha=pi downward.
mr = 0.095;
r = 0.085;
m = 0.024;
Lp = 0.129;
l = Lp/2;
g = 9.81;
br = 1e-3;
bp = 5e-5;
Rm = 7.5;
kt = 0.0422;
ke = 0.0422;

% Final report's course-model assumption, not an end-pivot rod formula.
Jr = mr*r^2/12;
Jc = m*Lp^2/12;
Jp = Jc + m*l^2;
Ja = Jr + m*r^2;
h = m*r*l;
gamma = m*g*l;
kv = kt/Rm;
beff = br + kt*ke/Rm;
Delta = Ja*Jp - h^2;

A_up = [0, 0, 1, 0;
        0, 0, 0, 1;
        0, h*gamma/Delta, -Jp*beff/Delta, -h*bp/Delta;
        0, Ja*gamma/Delta, -h*beff/Delta, -Ja*bp/Delta];
B_up = [0; 0; Jp*kv/Delta; h*kv/Delta];

% Downward state order: [theta; delta; theta_dot; delta_dot], delta=alpha-pi.
A_down = [0, 0, 1, 0;
          0, 0, 0, 1;
          0, h*gamma/Delta, -Jp*beff/Delta, h*bp/Delta;
          0, -Ja*gamma/Delta, h*beff/Delta, -Ja*bp/Delta];
B_down = [0; 0; Jp*kv/Delta; -h*kv/Delta];
C = [1, 0, 0, 0; 0, 1, 0, 0];
D = zeros(2,1);
C_states = eye(4);
D_states = zeros(4,1);

Q = diag([25, 100, 1, 1]);
R = 1;
% Preserve the submitted gain vector. Recompute only when intentionally tuning:
% [K, S, poles_LQR] = lqr(A_up, B_up, Q, R);
K = [-5, 46.77386762, -2.38587173, 4.06158930];

% Default: 4-degree upright recovery. Set x0=zeros(4,1) for reference/pulse tests.
x0 = [0; 4*pi/180; 0; 0];
x0_down = zeros(4,1);

mu = 100;
Vs = 5;
kc = 0.1;
sw_sign = 1;
sw_angle = 10*pi/180;

% Do not load the archived matlab.mat: it contains the earlier inertia model.
% For Downward_Simulation, explicitly set State-Space A/B to A_down/B_down
% and Initial conditions to x0_down before running. See README.md.
