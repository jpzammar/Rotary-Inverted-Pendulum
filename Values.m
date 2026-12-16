%% Physical parameters
m = 0.024;          % Pendulum mass (kg)
Lp = 0.129;         % Full pendulum length (m)
l = Lp/2;           % Hinge-to-centre-of-mass distance (m)
g = 9.81;           % Gravity (m/s^2)

Jp = m*Lp^2/3;      % Pendulum inertia about hinge (kg*m^2)
gamma = m*g*l;      % Gravity energy coefficient (J)

%% Provisional swing-up tuning parameters
mu = 100;           % Energy pumping gain (V/J)
Vs = 5;            % Pumping voltage limit (V)
kc = 0.1;          % Arm-centering gain (V/rad)
sw_sign = 1;       % Provisional direction multiplier

%% Switch to balancing within 10 degrees of upright
sw_angle = 10*pi/180;
K=[-5, 46.77386762, -2.38587173, 4.06158930];