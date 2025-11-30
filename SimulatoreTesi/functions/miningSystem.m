function [Pminer, Php] = miningSystem(Pwind, Psolar, params)
% miningSystem - Alloca la potenza rinnovabile a miner e pompe di calore

    Pavail = Pwind + Psolar;

    % limiti totali miner e pompe
    Pmax_miner_total = params.nminer * params.pmax_miner;
    Pmin_miner_total = params.nminer * params.pmin_miner;

    Pmax_hp_total = params.nhp * params.pmax_hp;
    Pmin_hp_total = params.nhp * params.pmin_hp;

    % fattori termici
    hf  = params.hf;
    COP = params.cop;
    load_factor = 1 + hf / COP;

    % init
    n = length(Pavail);
    Pminer = zeros(n,1);
    Php    = zeros(n,1);

    
    for t = 1:n
        Pmax_due_to_HP = (Pmax_hp_total * COP) / hf;
        Pmin_due_to_HP = (Pmin_hp_total * COP) / hf;

        Pmax_effective = min([Pmax_miner_total, Pmax_due_to_HP, Pavail(t) / load_factor]);
        Pmin_effective = max([Pmin_miner_total, Pmin_due_to_HP]);

        % opzionale: spegnimento per disponibilità trascurabile (notte)
        if Pavail(t) < 1  % kW
            Pminer(t)=0; Php(t)=0; continue
        end

    %i minimi superano i massimi
        if Pmax_effective < Pmin_effective
        Pminer(t)=0; Php(t)=0; continue
        end

        if Pavail(t) < Pmin_effective * load_factor
            % disponibile ma insufficiente a rispettare i minimi → spegni
            Pminer(t)=0; Php(t)=0;
        else
            % opera al massimo consentito
            Pminer(t) = Pmax_effective;
            Php(t)    = Pminer(t) * hf / COP;  % eq. (8)
        end
    end

end
