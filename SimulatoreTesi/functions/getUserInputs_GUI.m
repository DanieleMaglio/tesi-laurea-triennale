function [Pr_wind, vcin, vr, vcout, muPV, S_PV, params] = getUserInputs_GUI()

    % === Finestra principale ===
    fig = uifigure('Name', 'Inserisci i parametri di simulazione', ...
                   'Position', [100 100 600 700], ...
                   'Color', [0.95 0.95 0.95]);

    % Impedisce la chiusura accidentale con la X
    fig.CloseRequestFcn = @(src,event) uialert(fig, ...
        'Usa il pulsante "Conferma parametri" per continuare.', 'Attenzione');

    % === Pannello scrollabile ===
    scrollPanel = uipanel(fig, ...
        'Scrollable', 'on', ...
        'Position', [0 0 600 700], ...
        'BackgroundColor', [0.95 0.95 0.95]);

    % === Titolo ===
    uilabel(scrollPanel, 'Text', '⚙️ Parametri di simulazione', ...
        'FontSize', 18, 'FontWeight', 'bold', ...
        'Position', [150 970 300 30]);

    %% --- Inserimento dei campi (stessi valori predefiniti) ---
    y = 940;

    % --- PARAMETRI SOLE E VENTO ---
    uilabel(scrollPanel, 'Text', 'Latitudine:', 'Position', [50 y 200 22]);
    txtLat = uieditfield(scrollPanel, 'numeric', 'Value', 37.5027, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Longitudine:', 'Position', [50 y 200 22]);
    txtLon = uieditfield(scrollPanel, 'numeric', 'Value', 15.0873, 'Position', [250 y 100 22]);

    y = y - 40;
    uilabel(scrollPanel, 'Text', 'Potenza turbina [kW]:', 'Position', [50 y 200 22]);
    txtPr_wind = uieditfield(scrollPanel, 'numeric', 'Value', 3000, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Velocità cut-in [m/s]:', 'Position', [50 y 200 22]);
    txtVcin = uieditfield(scrollPanel, 'numeric', 'Value', 3, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Velocità nominale [m/s]:', 'Position', [50 y 200 22]);
    txtVr = uieditfield(scrollPanel, 'numeric', 'Value', 12, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Velocità cut-out [m/s]:', 'Position', [50 y 200 22]);
    txtVcout = uieditfield(scrollPanel, 'numeric', 'Value', 25, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Efficienza FV (0–1):', 'Position', [50 y 200 22]);
    txtMuPV = uieditfield(scrollPanel, 'numeric', 'Value', 0.20, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Superficie FV [m²]:', 'Position', [50 y 200 22]);
    txtSPV = uieditfield(scrollPanel, 'numeric', 'Value', 35000, 'Position', [250 y 100 22]);

    % --- PARAMETRI OPERATIVI ---
    y = y - 50;
    uilabel(scrollPanel, 'Text', 'Numero miner:', 'Position', [50 y 200 22]);
    txtNminer = uieditfield(scrollPanel, 'numeric', 'Value', 500, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Numero pompe di calore:', 'Position', [50 y 200 22]);
    txtNhp = uieditfield(scrollPanel, 'numeric', 'Value', 1, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Fattore hf:', 'Position', [50 y 200 22]);
    txthf = uieditfield(scrollPanel, 'numeric', 'Value', 0.38, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'COP pompe di calore:', 'Position', [50 y 200 22]);
    txtCOP = uieditfield(scrollPanel, 'numeric', 'Value', 1.5, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Pmax miner [kW]:', 'Position', [50 y 200 22]);
    txtPmaxMiner = uieditfield(scrollPanel, 'numeric', 'Value', 3.25, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Pmax HP [kW]:', 'Position', [50 y 200 22]);
    txtPmaxHP = uieditfield(scrollPanel, 'numeric', 'Value', 1000, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Durata progetto [anni]:', 'Position', [50 y 200 22]);
    txtYears = uieditfield(scrollPanel, 'numeric', 'Value', 10, 'Position', [250 y 100 22]);

    % --- PARAMETRI ECONOMICI ---
    y = y - 50;
    uilabel(scrollPanel, 'Text', 'Prezzo Bitcoin [USD/BTC]:', 'Position', [50 y 200 22]);
    txtBTC = uieditfield(scrollPanel, 'numeric', 'Value', 60000, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Reward blocco [BTC]:', 'Position', [50 y 200 22]);
    txtReward = uieditfield(scrollPanel, 'numeric', 'Value', 3.125, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Network Diff:', 'Position', [50 y 200 22]);
    txtDiff = uieditfield(scrollPanel, 'numeric', 'Value', 8e13, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Efficienza miner [J/TH]:', 'Position', [50 y 200 22]);
    txtEff = uieditfield(scrollPanel, 'numeric', 'Value', 29.5, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Costo unitario miner [USD]:', 'Position', [50 y 200 22]);
    txtACminer = uieditfield(scrollPanel, 'numeric', 'Value', 3395, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Costo unitario HP [USD]:', 'Position', [50 y 200 22]);
    txtAChp = uieditfield(scrollPanel, 'numeric', 'Value', 300000, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Valore residuo miner (0–1):', 'Position', [50 y 200 22]);
    txtsMiner = uieditfield(scrollPanel, 'numeric', 'Value', 0, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'Valore residuo HP (0–1):', 'Position', [50 y 200 22]);
    txtsHP = uieditfield(scrollPanel, 'numeric', 'Value', 0.242, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'OPEX HP [USD/kWh]:', 'Position', [50 y 200 22]);
    txtOPEXhp = uieditfield(scrollPanel, 'numeric', 'Value', 0.00207, 'Position', [250 y 100 22]);
    y = y - 30;
    uilabel(scrollPanel, 'Text', 'OPEX rinnovabili [USD/kWh]:', 'Position', [50 y 200 22]);
    txtOPEXren = uieditfield(scrollPanel, 'numeric', 'Value', 22.64/(365*24), 'Position', [250 y 100 22]);

    % === Pulsante conferma ===
    btn = uibutton(scrollPanel, 'push', 'Text', 'Conferma parametri', ...
        'FontSize', 14, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.2 0.6 1], 'FontColor', [1 1 1], ...
        'Position', [200 20 200 40], ...
        'ButtonPushedFcn', @(btn,event) uiresume(fig));

    % Attende conferma
    uiwait(fig);

    % Dopo la conferma → abilita chiusura normale
    fig.CloseRequestFcn = @(src,event) delete(fig);

    %% --- Raccolta output identica alla versione testuale ---
    Pr_wind = txtPr_wind.Value;
    vcin    = txtVcin.Value;
    vr      = txtVr.Value;
    vcout   = txtVcout.Value;
    muPV    = txtMuPV.Value;
    S_PV    = txtSPV.Value;

    params.latitude   = txtLat.Value;
    params.longitude  = txtLon.Value;
    params.nminer     = txtNminer.Value;
    params.nhp        = txtNhp.Value;
    params.hf         = txthf.Value;
    params.cop        = txtCOP.Value;
    params.pmin_miner = 0;
    params.pmax_miner = txtPmaxMiner.Value;
    params.pmin_hp    = 0;
    params.pmax_hp    = txtPmaxHP.Value;
    params.ProjectYears = txtYears.Value;

    params.BTC_price   = txtBTC.Value;
    params.BlockReward = txtReward.Value;
    params.NetworkDiff = txtDiff.Value;
    params.eff_miner   = txtEff.Value;
    params.ACminer     = txtACminer.Value;
    params.AChp        = txtAChp.Value;
    params.sMiner      = txtsMiner.Value;
    params.sHP         = txtsHP.Value;
    params.opfac_hp    = txtOPEXhp.Value;
    params.opfac_renew = txtOPEXren.Value;

    delete(fig);

    fprintf('\n✅ Parametri inseriti tramite GUI scrollabile.\n\n');
end
