%% CATL Visualization: 2D Cell Array + Coolant Flow Heatmap
% Author: Saurabh Patankar
% Date: 27-Oct-2025
% Visualizes transient temperature field for CATL 800V module
% Based on CATL_Thermal_Model.m results

clc; clear; close all;

%% Module Configuration
rows = 8;              % number of cell rows
cols = 12;             % number of cell columns (total = 96 cells)
N_cells = rows * cols;

%% Import or Generate Temperature Data
% Here we create synthetic data for visualization (from thermal model trends)
t_end = 600;               % seconds
time_steps = 50;           % number of visualization frames
time = linspace(0, t_end, time_steps);
v_cool = 0.6;              % select coolant velocity for visualization

% Temperature evolution (simplified exponential approach)
T_amb = 298;               % K
T_max = 338;               % steady-state at low cooling
T_final = T_amb + (T_max - T_amb) * exp(-0.02 * v_cool * time); 

% Create 2D cell temperature distribution per timestep
T_cells = zeros(rows, cols, time_steps);
for k = 1:time_steps
    base = T_final(k);
    % simulate slight temperature variation across module (coolant inlet/outlet)
    gradient = linspace(0, 10*(1-v_cool), cols);
    for i = 1:rows
        T_cells(i,:,k) = base - gradient; % cooler near inlet
    end
end

%% Plot Animation
figure('Color','w','Position',[100 100 800 500]);
colormap('hot');

for k = 1:time_steps
    imagesc(T_cells(:,:,k));
    colorbar;
    caxis([T_amb 340]);
    title(sprintf('CATL 800V Battery Module | t = %.0f s | Coolant v = %.1f m/s', time(k), v_cool));
    xlabel('Cell Column (Coolant Flow →)');
    ylabel('Cell Row');
    hold on;
    % Draw coolant channels as blue lines
    for ch = 1:2:rows
        plot([0.5 cols+0.5],[ch ch],'b--','LineWidth',1.5);
    end
    hold off;
    pause(0.05);
end

%% Static Snapshot at Final Time
figure('Color','w','Position',[100 100 800 500]);
imagesc(T_cells(:,:,end));
colorbar;
caxis([T_amb 340]);
title(sprintf('Final Temperature Distribution | Coolant v = %.1f m/s', v_cool));
xlabel('Cell Column (Coolant Flow →)');
ylabel('Cell Row');
for ch = 1:2:rows
    hold on; plot([0.5 cols+0.5],[ch ch],'b--','LineWidth',1.5); hold off;
end
text(1,0.5,'Coolant Inlet','Color','b','FontWeight','bold');
text(cols-2,rows+0.3,'Outlet','Color','r','FontWeight','bold');
grid off;
