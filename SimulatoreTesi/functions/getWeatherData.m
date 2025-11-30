function data = getWeatherData(params)

    lat = params.latitude;
    lon = params.longitude;

    % Costruzione URL (dataset ERA5, dati orari)
    url = sprintf(['https://archive-api.open-meteo.com/v1/era5?', ...
        'latitude=%.4f&longitude=%.4f&start_date=2024-01-01&end_date=2024-12-31&', ...
        'hourly=wind_speed_10m,shortwave_radiation&timezone=UTC'], lat, lon);

    % Scarica i dati come testo e decodifica manualmente
    raw_json = webread(url);
    if ischar(raw_json) || isstring(raw_json)
        raw = jsondecode(raw_json);
    else
        raw = raw_json;  % già una struct
    end

    % Controllo che la struttura contenga i campi previsti
    if ~isfield(raw, "hourly") || ~isfield(raw.hourly, "time")
        error("Errore nel download dei dati Open-Meteo: risposta inattesa.");
    end

    % Conversione in formato MATLAB
    data.time = datetime(raw.hourly.time, 'InputFormat','yyyy-MM-dd''T''HH:mm');
    data.wind_speed = raw.hourly.wind_speed_10m;
    data.solar_rad  = raw.hourly.shortwave_radiation;

    % Calcolo profilo medio giornaliero
    hour_of_day = hour(data.time);
    data.wind_mean  = accumarray(hour_of_day+1, data.wind_speed, [24 1], @mean);
    data.solar_mean = accumarray(hour_of_day+1, data.solar_rad,  [24 1], @mean);

end
