clear; clc; close all;
addpath('functions');

%% 1. Input utente / parametri base
[Pr_wind, vcin, vr, vcout, muPV, S_PV, params] = getUserInputs_GUI();

%% 2. Dati meteorologici reali (Open-Meteo ERA5, anno 2024)
fprintf('\n--- Acquisizione e elaborazione dati meteo 2024 ---\n');
data_meteo = getWeatherData(params);

% Usa direttamente i dati orari (8760 ore)
wind_speed = data_meteo.wind_speed;     % [m/s]
solar_rad  = data_meteo.solar_rad;      % [W/m^2]
hours_year = (1:length(wind_speed))';   % ore 1–8760

% Verifica dimensioni e statistiche base
fprintf('Dati meteo caricati: %d ore (%.1f giorni)\n', length(wind_speed), length(wind_speed)/24);
fprintf('Velocità media vento: %.2f m/s\n', mean(wind_speed));
fprintf('Irradianza solare media: %.2f W/m^2\n', mean(solar_rad));

%% 3. Calcolo potenze rinnovabili (usando dati orari reali)
Pwind  = computeWindPower(wind_speed, Pr_wind, vcin, vr, vcout);
Psolar = computeSolarPower(solar_rad, muPV, S_PV);

%% 4. Allocazione a mining + pompe di calore
[Pminer, Php] = miningSystem(Pwind, Psolar, params);

%% 5. Bilancio energetico
[Pavail, Putl, Psurplus, UTL] = powerBalance(Pwind, Psolar, Pminer, Php, params);

%% 6. Ricavi dal mining (8760 ore)
[Revenue_hourly, Revenue_annual] = miningRevenue(Pminer, params);

%% 7. Analisi economica complessiva
[CAPEX, OPEX_total, SALVAGE, PROFIT, Revenue_total] = economicAnalysis(Putl, Revenue_annual, params, Php);

%% 8. Risultati finali e grafici energetici
plotResultsGUI(hours_year, Pwind, Psolar, Pavail, Putl, Psurplus, ...
               Pminer, Php, Revenue_hourly, ...
               Revenue_annual, CAPEX, OPEX_total, PROFIT, params.ProjectYears, SALVAGE, ...
               Revenue_total, wind_speed, solar_rad);


fprintf('\n✅ Simulazione completata con successo.\n');
