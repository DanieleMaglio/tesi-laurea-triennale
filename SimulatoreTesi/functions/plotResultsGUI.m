function plotResultsGUI(hours, Pwind, Psolar, Pavail, Putl, Psurplus, ...
                        Pminer, Php, Revenue_hourly, ...
                        Revenue_annual, CAPEX, OPEX_total, PROFIT, projectYears, SALVAGE, ...
                        Revenue_total, wind_speed, solar_rad)

    % ===== 0. Preparazione dati =====
    n = length(hours);
    isAnnual = n > 1000;
    if isAnnual
        xLabel = 'Giorni dell''anno';
        days = n / 24;
        reshape24 = @(x) mean(reshape(x(1:24*floor(n/24)),24,[]),1)';
        t_plot = 1:days;
        Pwind = reshape24(Pwind);
        Psolar = reshape24(Psolar);
        Pavail = reshape24(Pavail);
        Putl = reshape24(Putl);
        Psurplus = reshape24(Psurplus);
        Pminer = reshape24(Pminer);
        Php = reshape24(Php);
        Revenue_hourly = reshape24(Revenue_hourly);
    else
        t_plot = hours;
        xLabel = 'Ore del giorno';
    end

    % ===== 1. Crea finestra principale =====
    fig = uifigure('Name','Mitigare il cambiamento climatico mediante il mining di Bitcoin: sviluppo e analisi di un sistema alimentato da fonti rinnovabili - Risultati', ...
                   'Position',[100 100 1250 700], 'Color','white');

    % ===== 2. Crea pannello principale per i grafici =====
    panelPlots = uipanel(fig, ...
        'Title','Risultati Energetici ed Economici', ...
        'FontWeight','bold', ...
        'Position',[20 50 850 600], ...
        'BackgroundColor','white');

    % ===== 3. Crea gruppo di tab all'interno del pannello =====
    tg = uitabgroup(panelPlots, 'Position',[10 10 830 550]);
    tab1 = uitab(tg, 'Title','Produzione');
    tab2 = uitab(tg, 'Title','Bilanci');
    tab3 = uitab(tg, 'Title','Mining e Calore');
    tab4 = uitab(tg, 'Title','Ricavi');
    tab5 = uitab(tg, 'Title','Economia');
    tab6 = uitab(tg, 'Title','Meteo');

    % ===== 4. Crea text area laterale =====
    results = struct('projectYears',projectYears, 'CAPEX',CAPEX, ...
                     'OPEX_total',OPEX_total, 'SALVAGE',SALVAGE, ...
                     'Revenue_annual',Revenue_annual, ...
                     'Revenue_total',Revenue_total, 'PROFIT',PROFIT);

    uitextarea(fig, 'Position',[900 80 320 540], 'Editable','off', ...
        'FontName','Consolas', 'FontSize',10, ...
        'Value', formatEconomicText(results));

    % ===== 5. Assi nei tab ====
    ax1 = uiaxes(tab1, 'Units','normalized', 'Position',[0.07 0.08 0.88 0.88]);
    ax2 = uiaxes(tab2, 'Units','normalized', 'Position',[0.07 0.08 0.88 0.88]);
    ax3 = uiaxes(tab3, 'Units','normalized', 'Position',[0.07 0.08 0.88 0.88]);
    ax4 = uiaxes(tab4, 'Units','normalized', 'Position',[0.07 0.08 0.88 0.88]);
    ax5 = uiaxes(tab5, 'Units','normalized', 'Position',[0.07 0.08 0.88 0.88]);
    ax6_1 = uiaxes(tab6, 'Units','normalized', ...
               'Position',[0.07 0.55 0.88 0.40]);

    ax6_2 = uiaxes(tab6, 'Units','normalized', ...
               'Position',[0.07 0.08 0.88 0.40]);


    % ===== 6. Disegno dei grafici =====
    plotRenewables(ax1, t_plot, Pwind, Psolar, Pavail, xLabel);
    plotEnergyBalance(ax2, t_plot, Putl, Psurplus, xLabel);
    plotMiningHeat(ax3, t_plot, Pminer, Php, xLabel);
    plotRevenue(ax4, t_plot, Revenue_hourly, xLabel);
    plotEconomics(ax5, Revenue_annual, CAPEX, OPEX_total, PROFIT);
    plotMeteo(ax6_1, ax6_2, hours, wind_speed, solar_rad);

end

% =====================================================================
% === Funzioni di supporto ============================================
% =====================================================================

function textLines = formatEconomicText(r)
    textLines = {
        '====================================================='
        '                📊  ECONOMIC EVALUATION              '
        '====================================================='
        sprintf('Durata progetto:           %2d anni', r.projectYears)
        '-----------------------------------------------------'
        sprintf(' CAPEX totale (una tantum):       %12.2f USD', r.CAPEX)
        sprintf(' 🔹  OPEX totale progetto:        %12.2f USD', r.OPEX_total)
        sprintf(' Salvage finale:                  %12.2f USD', r.SALVAGE)
        '-----------------------------------------------------'
        sprintf(' Ricavo annuale medio:            %12.2f USD', r.Revenue_annual)
        sprintf(' Ricavo totale progetto:          %12.2f USD', r.Revenue_total)
        '====================================================='
        sprintf(' PROFITTO NETTO TOTALE:           %12.2f USD', r.PROFIT)
        '====================================================='
    };
end

function plotRenewables(ax, t, Pwind, Psolar, Pavail, xLabel)
    plot(ax, t, Pwind,'Color',[0 0.45 0.74],'LineWidth',1.5); hold(ax,'on');
    plot(ax, t, Psolar,'Color',[0.85 0.33 0.10],'LineWidth',1.5);
    plot(ax, t, Pavail,'k','LineWidth',1.8);
    grid(ax,'on'); box(ax,'on');
    xlabel(ax,xLabel,'FontWeight','bold'); ylabel(ax,'Potenza [kW]','FontWeight','bold');
    title(ax,'Produzione da Fonti Rinnovabili','FontWeight','bold','FontSize',13);
    legend(ax,{'Eolico','Solare','Totale Disponibile'},'Location','best');
end

function plotEnergyBalance(ax, t, Putl, Psurplus, xLabel)
    area(ax, t, Putl, 'FaceColor',[0.47 0.67 0.19],'FaceAlpha',0.7); hold(ax,'on');
    area(ax, t, Psurplus, 'FaceColor',[0.85 0.33 0.10],'FaceAlpha',0.4);
    grid(ax,'on'); box(ax,'on');
    xlabel(ax,xLabel,'FontWeight','bold'); ylabel(ax,'Potenza [kW]','FontWeight','bold');
    title(ax,'Bilancio Energetico: Utilizzo e Surplus','FontWeight','bold','FontSize',13);
    legend(ax,{'Potenza Utilizzata','Surplus'},'Location','best');
end

function plotMiningHeat(ax, t, Pminer, Php, xLabel)
    plot(ax, t, Pminer, 'Color',[0.49 0.18 0.56], 'LineWidth',1.5); hold(ax,'on');
    plot(ax, t, Php, 'Color',[0.30 0.75 0.93], 'LineWidth',1.5);
    grid(ax,'on'); box(ax,'on');
    xlabel(ax,xLabel,'FontWeight','bold'); ylabel(ax,'Potenza [kW]','FontWeight','bold');
    title(ax,'Consumi Mining','FontWeight','bold','FontSize',13);
    legend(ax,{'Mining','Pompe di Calore'},'Location','best');
end

function plotRevenue(ax, t, Revenue_hourly, xLabel)
    plot(ax, t, Revenue_hourly, 'Color',[0.13 0.55 0.13], 'LineWidth',1.6);
    grid(ax,'on'); box(ax,'on');
    xlabel(ax,xLabel,'FontWeight','bold'); ylabel(ax,'Ricavo [USD/h]','FontWeight','bold');
    title(ax,'Ricavi Orari del Mining','FontWeight','bold','FontSize',13);
end

function plotEconomics(ax, Revenue_annual, CAPEX, OPEX_total, PROFIT)
    barData = [Revenue_annual, CAPEX, OPEX_total, PROFIT];
    barColors = [0.13 0.55 0.13; 0 0.45 0.74; 0.85 0.33 0.10; 0.49 0.18 0.56];
    b = bar(ax, barData, 'FaceColor','flat'); grid(ax,'on'); box(ax,'on');
    for i = 1:4
        b.CData(i,:) = barColors(i,:);
    end
    ylabel(ax,'Valore [USD]','FontWeight','bold');
    xticklabels(ax,{'Ricavo Annuale','CAPEX','OPEX Totale','Profitto Totale'});
    title(ax,'Analisi Economica del Progetto','FontWeight','bold','FontSize',13);
    yline(ax,0,'k--','LineWidth',1);
end
function plotMeteo(ax1, ax2, hours_year, wind_speed, solar_rad)
    % Primo asse (vento) 
    plot(ax1, hours_year, wind_speed, 'b', 'LineWidth',1);
    grid(ax1,'on');
    xlabel(ax1,'Ore dell''anno','FontWeight','bold');
    ylabel(ax1,'Velocità vento [m/s]','FontWeight','bold');
    title(ax1,'Profilo orario vento - 2024','FontWeight','bold');

    % Secondo asse (radiazione)
    plot(ax2, hours_year, solar_rad, 'r', 'LineWidth',1);
    grid(ax2,'on');
    xlabel(ax2,'Ore dell''anno','FontWeight','bold');
    ylabel(ax2,'Radiazione solare [W/m^2]','FontWeight','bold');
    title(ax2,'Profilo orario radiazione solare - 2024','FontWeight','bold');
end
