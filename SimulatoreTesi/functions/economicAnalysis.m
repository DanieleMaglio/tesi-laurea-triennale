function [CAPEX, OPEX_total, SALVAGE, PROFIT, Revenue_total] = economicAnalysis(Putil, ...
    Revenue_annual, params, Php)
% =====================================================================
% economicAnalysis - Valuta la redditività complessiva del sistema.
% Compatibile con il modello proposto da Lal et al. (2023).
% =====================================================================

    % === CAPEX ===
    Cminer = params.nminer * params.ACminer;
    Chp    = params.nhp * params.AChp;
    CAPEX  = Cminer + Chp;

    % === SALVAGE ===
    SALminer = params.sMiner * Cminer;
    SALhp    = params.sHP * Chp;
    SALVAGE  = SALminer + SALhp;

    % === OPEX ENERGETICO ===
    dt_h = 1; % passo orario

    % OPEX rinnovabili (aderente a Lal et al., eq. 19):
    % OPEX_renew = sum(Putil(t) * opfac_renew)
    OPEX_renew_annual = sum(Putil) * params.opfac_renew * dt_h;

    % OPEX pompe di calore (aderente a Lal et al., eq. 18):
    % OPEX_HP = sum(Php(t) * opfac_hp)
    OPEX_hp_annual = sum(Php) * params.opfac_hp * dt_h;

    % Somma annua e moltiplicazione per gli anni di progetto
    OPEX_annual = OPEX_hp_annual + OPEX_renew_annual;
    OPEX_total  = OPEX_annual * params.ProjectYears;

    % === RICAVI ===
    Revenue_total = Revenue_annual * params.ProjectYears;

    % === PROFITTO ===
    PROFIT = Revenue_total - CAPEX + SALVAGE - OPEX_total;

end
