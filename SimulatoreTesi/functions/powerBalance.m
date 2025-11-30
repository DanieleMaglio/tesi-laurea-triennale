function [Pavail, Putl, Psurplus, UTL] = powerBalance(Pwind, Psolar, Pminer, Php, params)
% powerBalance - Bilancio energetico e termico
%
% OUTPUT:
%   Pavail   : potenza rinnovabile disponibile [kW]
%   Putl     : potenza realmente utilizzata [kW]
%   Psurplus : potenza non utilizzata [kW]
%   UTL      : utilizzo medio dell’energia rinnovabile [%]

    Pavail = Pwind + Psolar;

    % potenza usata
    Putl = Pminer + Php;

    % surplus (no negativi)
    Psurplus = Pavail - Putl;
    Psurplus(Psurplus < 0) = 0;

    den = sum(Pavail);
    if den > 0
        UTL = sum(Putl) / den * 100;
    else
        UTL = 0;
    end
end
