
function tr = trafico(cfg, usr)

%% 1. NUMERO DE SOLICITUDES

N = cfg.numSolicitudes;

%% 2. GENERACION DE LLEGADAS (PROCESO DE POISSON)

% Tiempos entre llegadas consecutivas (s)
tr.entreLlegadas = -log(rand(N,1))/cfg.lambda;

% Instantes de llegada de las solicitudes (s)
tr.llegada = cumsum(tr.entreLlegadas);

%% 3. TAMANO DE LOS ARCHIVOS (MB)

switch lower(cfg.distribucion)

    case 'uniforme'

        % Distribucion uniforme entre tamanoMin y tamanoMax
        tr.tamanoMB = cfg.tamanoMin + ...
            (cfg.tamanoMax - cfg.tamanoMin)*rand(N,1);

    case 'exponencial'

        % Distribucion exponencial de media tamanoMedio
        tr.tamanoMB = -cfg.tamanoMedio*log(rand(N,1));

    case 'hiperexponencial'

        % Hiperexponencial H2 con medias equilibradas:
        % mezcla de dos exponenciales con la misma media global
        % y coeficiente de variacion al cuadrado cv2
        p1 = 0.5*(1 + sqrt((cfg.cv2 - 1)/(cfg.cv2 + 1)));
        p2 = 1 - p1;

        media1 = cfg.tamanoMedio/(2*p1);
        media2 = cfg.tamanoMedio/(2*p2);

        rama1 = rand(N,1) < p1;

        medias = media2*ones(N,1);
        medias(rama1) = media1;

        tr.tamanoMB = -medias.*log(rand(N,1));

    otherwise

        error('Distribucion de tamanos no valida');

end

% Conversion de MB a Mbit
tr.tamanoMbit = 8*tr.tamanoMB;

%% 4. TIEMPO DE SERVICIO

% Tiempo necesario si el usuario dispone
% de todos los recursos de transmision
tr.servicio = tr.tamanoMbit ./ usr.capacidad;

end
