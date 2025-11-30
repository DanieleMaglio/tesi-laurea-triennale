function [Revenue_hourly, Revenue_annual] = miningRevenue(Pminer, params)

    % Hashrate [hash/s]
    % eff_miner = J/TH -> J per 1e12 hash
    Hashrate_miner = ((Pminer * 1e3 ) ./ params.eff_miner) * 1e12;

    % Ricavo orario
    Revenue_hourly = (params.BlockReward .* params.BTC_price .* ...
                      Hashrate_miner .* 3600) ./ ...
                     (params.NetworkDiff .* 2^32);

    % Ricavo annuale
    Revenue_annual = sum(Revenue_hourly);

    fprintf('--- Mining Revenue ---\n');
    fprintf('Ricavo medio orario: %.6f USD\n', mean(Revenue_hourly));
    fprintf('Ricavo annuale: %.2f USD\n', Revenue_annual);
end
