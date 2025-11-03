%% CATL Project: Transient Thermal Modeling of 800V Battery Module
% Author: Saurabh Patankar
% Date: 27-Oct-2025
% Goal: Analyze effect of coolant velocity on cell temperature rise

clc; clear; close all;

%% Module Parameters
N_cells = 96;                     % Number of cells (for 800 V pack, ~8.3V per cell)
m_cell = 0.45;                    % kg, mass per cell
Cp_cell = 900;                    % J/kgK, specific heat (Li-ion)
Q_gen_cell = 8;                   % W, internal heat generation per cell
A_contact = 0.002;                % m², area per cell in contact with coolant plate
h_coeff = 150;                    % W/m²K, initial guess for convection coefficient

T_amb = 298;                      % K, ambient/coolant inlet temperature
T0 = T_amb;                       % Initial cell temperature

%% Coolant Properties (water-glycol mix)
rho_cool = 1050;                  % kg/m³
Cp_cool = 3600;                   % J/kgK
mu_cool = 0.001;                  % Pa·s (for Reynolds calc)

v_range = linspace(0.1, 1.0, 5);  % Coolant velocity range (m/s)
D_channel = 0.01;                 % m, hydraulic diameter
A_channel = pi * (D_channel/2)^2; % m², cross-sectional area per channel
N_channels = 4;                   % Number of parallel cooling channels

%% Time Settings
t_end = 600;                      % seconds
dt = 1;                           % time step
time = 0:dt:t_end;

%% Preallocate
T_cells = zeros(length(v_range), length(time));

%% Simulation Loop
for i = 1:length(v_range)
    v_cool = v_range(i);
    m_dot = rho_cool * A_channel * v_cool * N_channels;  % kg/s

    T = T0;
    for k = 2:length(time)
        Q_gen_total = Q_gen_cell * N_cells;
        Q_cool = m_dot * Cp_cool * (T - T_amb);          % approximate linear cooling
        dTdt = (Q_gen_total - Q_cool) / (m_cell*N_cells*Cp_cell);
        T = T + dTdt * dt;
        T_cells(i,k) = T;
    end
end

%% Plot Results
figure;
plot(time, T_cells, 'LineWidth', 2);
xlabel('Time [s]'); ylabel('Temperature [K]');
legend(arrayfun(@(v) sprintf('v = %.1f m/s', v), v_range, 'UniformOutput', false));
title('Transient Temperature Response vs Coolant Velocity');
grid on;

%% Heat Rejection Analysis
T_out = T_cells(:, end);
Q_coolant = rho_cool * A_channel * v_range' * N_channels .* Cp_cool .* (T_out - T_amb);
figure;
plot(v_range, Q_coolant, '-o', 'LineWidth', 2);
xlabel('Coolant Velocity [m/s]');
ylabel('Heat Rejection [W]');
title('Effect of Coolant Flow Rate on Heat Removal');
grid on;

%% Display Summary
fprintf('\n--- CATL 800V Module Thermal Summary ---\n');
for i = 1:length(v_range)
    fprintf('Velocity %.2f m/s --> Final T = %.2f K | Q_cool = %.1f W\n', ...
        v_range(i), T_cells(i,end), Q_coolant(i));
end
