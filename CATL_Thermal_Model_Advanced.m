%% CATL Advanced Transient Thermal Model with Visualization
% Author: Saurabh Patankar
% Date: 27-Oct-2025
% Goal: Real-time temperature variation for 800V battery module
% Includes heat generation and coolant coupling

clc; clear; close all;

%% Parameters
N_rows = 8; N_cols = 12;
N_cells = N_rows * N_cols;

m_cell = 0.45;              % kg per cell
Cp_cell = 900;              % J/kgK
Q_gen_cell = 8;             % W
T_amb = 298;                % K

rho_cool = 1050;            % kg/m³
Cp_cool = 3600;             % J/kgK
A_channel = pi*(0.01/2)^2;  % m²
N_channels = 4;

v_cool = 0.6;               % m/s
m_dot = rho_cool * A_channel * v_cool * N_channels;

t_end = 600; dt = 1;
time = 0:dt:t_end;

%% Initialize
T = ones(N_rows, N_cols) * T_amb;
T_store = zeros(N_rows, N_cols, length(time));

%% Simulation Loop
for k = 1:length(time)
    % Heat generation (W)
    Q_gen_total = Q_gen_cell; % per cell
    
    % Cooling modeled as column-wise temperature drop (flow direction)
    for j = 1:N_cols
        for i = 1:N_rows
            % Heat removal proportional to temperature difference
            Q_cool = m_dot * Cp_cool * (T(i,j) - T_amb) / (N_rows * N_cols * 100);
            
            % Temperature derivative
            dTdt = (Q_gen_total - Q_cool) / (m_cell * Cp_cell);
            T(i,j) = T(i,j) + dTdt * dt;
            
            % Simulate coolant warming as it moves right → increasing inlet temp
            if j > 1
                T(i,j) = T(i,j) + 0.02 * (T(i,j-1) - T_amb);
            end
        end
    end
    T_store(:,:,k) = T;
end

%% Visualization — Animated Temperature Field
figure('Color','w','Position',[100 100 800 500]);
colormap('hot');

for k = 1:20:length(time)
    imagesc(T_store(:,:,k));
    colorbar;
    caxis([T_amb 340]);
    title(sprintf('CATL 800V Battery Module | t = %.0f s | Coolant v = %.1f m/s', time(k), v_cool));
    xlabel('Cell Column (Coolant Flow →)');
    ylabel('Cell Row');
    hold on;
    for ch = 1:2:N_rows
        plot([0.5 N_cols+0.5],[ch ch],'b--','LineWidth',1.2);
    end
    hold off;
    pause(0.05);
end

%% Temperature vs Time Graph for Sample Cells
figure('Color','w','Position',[100 100 700 400]);
plot(time, squeeze(T_store(1,1,:)), 'LineWidth',2);
hold on;
plot(time, squeeze(T_store(4,6,:)), 'LineWidth',2);
plot(time, squeeze(T_store(8,12,:)), 'LineWidth',2);
xlabel('Time [s]');
ylabel('Temperature [K]');
title('Temperature Evolution at Sample Cells');
legend('Inlet Cell (1,1)','Middle Cell (4,6)','Outlet Cell (8,12)');
grid on;

%% Heat Rejection Over Time
Q_cool_total = zeros(length(time),1);
for k = 1:length(time)
    avg_T = mean(T_store(:,:,k), 'all');
    Q_cool_total(k) = m_dot * Cp_cool * (avg_T - T_amb);
end

figure('Color','w','Position',[100 100 700 400]);
plot(time, Q_cool_total, 'LineWidth',2);
xlabel('Time [s]');
ylabel('Heat Rejection [W]');
title('Total Heat Rejection Over Time');
grid on;

%% Save Final Heatmap Snapshot
figure('Color','w','Position',[100 100 800 500]);
imagesc(T_store(:,:,end));
colorbar;
caxis([T_amb 340]);
title(sprintf('Final Temperature Map | v = %.1f m/s', v_cool));
xlabel('Cell Column (Coolant Flow →)');
ylabel('Cell Row');
for ch = 1:2:N_rows
    hold on; plot([0.5 N_cols+0.5],[ch ch],'b--','LineWidth',1.2); hold off;
end
text(1,0.5,'Coolant Inlet','Color','b','FontWeight','bold');
text(N_cols-2,N_rows+0.3,'Outlet','Color','r','FontWeight','bold');
exportgraphics(gcf,'CATL_Final_Temperature_Map.png','Resolution',300);
