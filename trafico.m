
function tr = trafico(cfg, usr)

%% 1. NUMERO DE SOLICITUDES

N = cfg.numSolicitudes;

%% 2. GENERACION DE LLEGADAS

% Tiempos entre llegadas consecutivas (s)
tr.entreLlegadas = -log(rand(N,1))/cfg.lambda;

% Instantes de llegada de las solicitudes (s)
tr.llegada = cumsum(tr.entreLlegadas);

%% 3. TAMANO DE LOS ARCHIVOS

% Distribucion uniforme entre 5 y 15 MB
tr.tamanoMB = cfg.tamanoMin + ...
    (cfg.tamanoMax - cfg.tamanoMin)*rand(N,1);

% Conversion de MB a Mbit
tr.tamanoMbit = 8*tr.tamanoMB;

%% 4. TIEMPO DE SERVICIO

% Tiempo necesario si el usuario dispone
% de todos los recursos de transmision
tr.servicio = tr.tamanoMbit ./ usr.capacidad;

end
