//PARA generarlo :  cfg = configuracion()
function cfg = configuracion()

%% 1. TECNOLOGIA DE RED MOVIL

cfg.tecnologia = '5G';

switch cfg.tecnologia

    case '3G'
        cfg.capacidad = [10, 5, 2];

    case '4G'
        cfg.capacidad = [100, 50, 20];

    case '5G'
        cfg.capacidad = [500, 250, 100];

    otherwise
        error('Tecnologia no valida');

end

%% 2. CLASES DE USUARIOS

cfg.numClases = 3;

cfg.clases = {'Cercana', 'Intermedia', 'Alejada'};

cfg.probClases = [1/3, 1/3, 1/3];

%% 3. GENERACION DE TRAFICO

% Tamano de los archivos en MB
cfg.tamanoMin = 5;
cfg.tamanoMax = 15;

cfg.tamanoMedio = ...
    (cfg.tamanoMin + cfg.tamanoMax)/2;

%% 4. CARGA DE LA RED

cfg.rho = 0.7;

% Tiempo medio de servicio por clase (segundos)
cfg.servicioMedio = ...
    (cfg.tamanoMedio * 8)./cfg.capacidad;

% Tasa total de llegada (solicitudes/segundo)
cfg.lambda = cfg.rho / ...
    sum(cfg.probClases .* cfg.servicioMedio);

% Tasa de llegada de cada clase
cfg.lambdaClases = cfg.lambda * cfg.probClases;

%% 5. PARAMETROS DE SIMULACION

cfg.numSolicitudes = 10000;

cfg.semilla = 42;

%% 6. ALGORITMO DE PLANIFICACION

cfg.algoritmo = 'PS';

% Pesos para el algoritmo DPS
cfg.pesosDPS = [3, 2, 1];

end
