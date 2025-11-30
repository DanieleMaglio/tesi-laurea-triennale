function sensitivityAnalysis()
    clc; close all;
    addpath('functions');  % ✅ accesso ai moduli MATLAB

    fprintf('\n--- ANALISI DI SENSITIVITÀ ---\n');

    % === 1. Caricamento parametri base ===
    [Pr_wind, vcin, vr, vcout, muPV, S_PV, params] = getUserInputs_GUI();

    % === 2. Download dati meteo reali ===
    data = getWeatherData(params);
    wind_speed = data.wind_speed;
    solar_rad  = data.solar_rad;

    % === 3. Definizione dei parametri da variare ===
    variables = {
        'ACminer',     'Costo unitario Miner',       'scale', [0.7, 1.3];
        'AChp',        'Costo unitario Pompa',       'scale', [0.7, 1.3];
        'BTC_price',   'Prezzo Bitcoin',             'scale', [0.7, 1.3];
        'NetworkDiff', 'Difficoltà di Rete',         'scale', [0.7, 1.3];
    };

    nVars = size(variables,1);
    results = zeros(nVars,3); % [min base max]

    % === 4. Simulazione base ===
    [CAPEX_base, OPEX_total_base, SALVAGE_base, PROFIT_base] = ...
        runSimulation(wind_speed, solar_rad, Pr_wind, vcin, vr, vcout, muPV, S_PV, params);

    fprintf('\n=== RISULTATI SINTETICI (Base) ===\n');
    fprintf('CAPEX: %.2f USD\n', CAPEX_base);
    fprintf('OPEX totale: %.2f USD\n', OPEX_total_base);
    fprintf('SALVAGE: %.2f USD\n', SALVAGE_base);
    fprintf('PROFIT base: %.2f USD\n', PROFIT_base);
    fprintf('==================================\n');

    % === 5. Loop sui parametri ===
    for i = 1:nVars
        field   = variables{i,1};
        label   = variables{i,2};
        mode    = variables{i,3};
        range   = variables{i,4};

        fprintf('\nAnalizzando %s...\n', label);

        % Copie dei parametri
        p_min = params;
        p_max = params;

        switch mode
            case 'scale'
                p_min.(field) = params.(field) * range(1);
                p_max.(field) = params.(field) * range(2);
            case 'set'
                p_min.(field) = range(1);
                p_max.(field) = range(2);
        end

        % Esegue simulazioni min / max
        [~, ~, ~, PROFIT_min] = runSimulation(wind_speed, solar_rad, Pr_wind, vcin, vr, vcout, muPV, S_PV, p_min);
        [~, ~, ~, PROFIT_max] = runSimulation(wind_speed, solar_rad, Pr_wind, vcin, vr, vcout, muPV, S_PV, p_max);

        results(i,:) = [PROFIT_min, PROFIT_base, PROFIT_max];

        fprintf('%s → PROFIT min: %.2f | base: %.2f | max: %.2f\n', ...
                label, PROFIT_min, PROFIT_base, PROFIT_max);
    end

    % === 6. Analisi dell’impatto ===
    impact = abs(results(:,3) - results(:,1));  % ampiezza variazione profitto
    [~, idx] = sort(impact, 'descend');
    labelsSorted = variables(idx,2);

    % === 7. Grafico Tornado ===
    figure('Name','Analisi di Sensitività','NumberTitle','off');
    hold on; grid on;

    % Calcola differenze rispetto al base
    diff_min = results(:,1) - PROFIT_base;
    diff_max = results(:,3) - PROFIT_base;

    % Colori: rosso per perdita, verde per guadagno
    col_neg = [0.85 0.33 0.1];  
    col_pos = [0.2  0.6  0.2]; 

    % Disegna
    for j = 1:nVars
        % barra per variazione negativa
        barh(j, diff_min(j), ...
            'FaceColor', col_neg, 'FaceAlpha', 0.6, 'EdgeColor', 'none');
        % barra per variazione positiva
        barh(j, diff_max(j), ...
        'FaceColor', col_pos, 'FaceAlpha', 0.6, 'EdgeColor', 'none');
    end

    % Assi e stile
    yticks(1:nVars);
    yticklabels(variables(:,2));
    xlabel('Variazione del Profitto Totale [USD]');
    ylabel('Parametri variati');
    title('Analisi di Sensitività');
    set(gca, 'YDir', 'reverse', 'FontSize', 11, 'FontName', 'Helvetica');
    xline(0, 'k--', 'LineWidth', 1);
    box on;
    hold off;




    fprintf('\n✅ Analisi completata.\n');
end

%% ======================================================================
function [CAPEX, OPEX_total, SALVAGE, PROFIT] = ...
         runSimulation(wind_speed, solar_rad, Pr_wind, vcin, vr, vcout, muPV, S_PV, params)
% runSimulation - Esegue la simulazione completa come in main_simulation
% ma ora utilizza dati meteo reali (Open-Meteo) passati come input.
% ======================================================================

    % === Calcolo potenze ===
    Pwind  = computeWindPower(wind_speed, Pr_wind, vcin, vr, vcout);
    Psolar = computeSolarPower(solar_rad, muPV, S_PV);

    % === Sistema mining + pompe di calore ===
    [Pminer, Php] = miningSystem(Pwind, Psolar, params);
    [Pavail, Putl, Psurplus, UTL] = powerBalance(Pwind, Psolar, Pminer, Php, params);

    % === Ricavi e analisi economica ===
    [Revenue_hourly, Revenue_annual] = miningRevenue(Pminer, params);
    [CAPEX, OPEX_total, SALVAGE, PROFIT, Revenue_total] = economicAnalysis(Putl, Revenue_annual, params, Php);
end
