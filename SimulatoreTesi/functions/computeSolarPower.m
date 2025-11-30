function Psolar = computeSolarPower(G, muPV, S_PV)
% computeSolarPower - Calcola la potenza solare disponibile
% INPUT:
%   G      : vettore irraggiamento solare [W/m²]
%   muPV   : efficienza dei pannelli FV [0–1]
%   S_PV   : superficie totale dei pannelli [m²]
% OUTPUT:
%   Psolar : potenza generata [kW]

    Psolar = muPV .* G .* S_PV / 1000;   % W → kW
    Psolar(Psolar < 0 | isnan(Psolar)) = 0;
end
