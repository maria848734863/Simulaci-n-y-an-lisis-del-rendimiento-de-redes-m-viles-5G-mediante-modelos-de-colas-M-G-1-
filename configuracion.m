function cfg = configuracion(varargin)
%CONFIGURACION Parametros de la simulacion.
%
%   cfg = configuracion() devuelve la configuracion por defecto.
%
%   cfg = configuracion('nombre', valor, ...) sustituye los parametros
%   indicados y recalcula los parametros derivados. Ejemplos:
%
%       cfg = configuracion('tecnologia','4G','rho',0.5);
%       cfg = configuracion('distribucion','exponencial');
%       cfg = configuracion('lambdaFija',0.5);   % carga fija en sol/s
%
%   Parametros modificables:
%       tecnologia     '3G' | '4G' | '5G'
%       capacidad      [C1 C2 C3] en Mbps (vacio = tabla de la tecnologia)
%       probClases     probabilidad de cada clase (suma 1)
%       distribucion   'uniforme' | 'exponencial' | 'hiperexponencial'
%       tamanoMin      MB (distribucion uniforme)
%       tamanoMax      MB (distribucion uniforme)
%       cv2            coef. de variacion al cuadrado (hiperexponencial)
%       rho            carga ofrecida (0 < rho < 1)
%       lambdaFija     tasa de llegada fija (sol/s); si no esta vacia
%                      tiene prioridad sobre rho
%       numSolicitudes numero de solicitudes simuladas
%       fraccionTransitorio fraccion inicial descartada en las metricas
%       numLotes       numero de lotes para los intervalos de confianza
%       semilla        semilla del generador aleatorio
%       algoritmo      'FIFO' | 'PS' | 'SRPT' | 'DPS'
%       pesosDPS       pesos de cada clase en DPS

%% 1. PARAMETROS POR DEFECTO

% Tecnologia de red movil
cfg.tecnologia = '5G';

% Capacidad por clase (Mbps). Vacio = valores de la tecnologia
cfg.capacidad = [];

% Clases de usuarios
cfg.numClases = 3;
cfg.clases = {'Cercana', 'Intermedia', 'Alejada'};
cfg.probClases = [1/3, 1/3, 1/3];

% Tamano de los archivos (MB)
cfg.distribucion = 'uniforme';
cfg.tamanoMin = 5;
cfg.tamanoMax = 15;
cfg.cv2 = 4;

% Carga de la red
cfg.rho = 0.7;
cfg.lambdaFija = [];

% Parametros de simulacion
cfg.numSolicitudes = 10000;
cfg.fraccionTransitorio = 0.1;
cfg.numLotes = 20;
cfg.semilla = 42;

% Algoritmo de planificacion
cfg.algoritmo = 'PS';
cfg.pesosDPS = [3, 2, 1];

%% 2. PARAMETROS INDICADOS POR EL USUARIO

if mod(numel(varargin), 2) ~= 0
    error('configuracion: los parametros deben ir en parejas nombre/valor');
end

for i = 1:2:numel(varargin)

    nombre = varargin{i};

    if ~isfield(cfg, nombre)
        error('configuracion: parametro desconocido "%s"', nombre);
    end

    cfg.(nombre) = varargin{i+1};

end

%% 3. CAPACIDAD DE TRANSMISION SEGUN LA TECNOLOGIA

if isempty(cfg.capacidad)

    switch upper(cfg.tecnologia)

        case '3G'
            cfg.capacidad = [10, 5, 2];

        case '4G'
            cfg.capacidad = [100, 50, 20];

        case '5G'
            cfg.capacidad = [500, 250, 100];

        otherwise
            error('Tecnologia no valida');

    end

end

cfg.capacidad = cfg.capacidad(:)';
cfg.probClases = cfg.probClases(:)' / sum(cfg.probClases);
cfg.pesosDPS = cfg.pesosDPS(:)';

if numel(cfg.capacidad) ~= cfg.numClases || ...
        numel(cfg.probClases) ~= cfg.numClases || ...
        numel(cfg.pesosDPS) ~= cfg.numClases
    error('configuracion: capacidad, probClases y pesosDPS deben tener %d valores', ...
        cfg.numClases);
end

%% 4. DISTRIBUCION DEL TAMANO DE LOS ARCHIVOS

cfg.tamanoMedio = (cfg.tamanoMin + cfg.tamanoMax)/2;

switch lower(cfg.distribucion)

    case 'uniforme'

        % X ~ U(a,b)
        cfg.tamanoMomento2 = (cfg.tamanoMin^2 + ...
            cfg.tamanoMin*cfg.tamanoMax + cfg.tamanoMax^2)/3;

    case 'exponencial'

        % X ~ Exp con la misma media que la uniforme
        cfg.tamanoMomento2 = 2*cfg.tamanoMedio^2;

    case 'hiperexponencial'

        % H2 con medias equilibradas y coeficiente de variacion cv2
        if cfg.cv2 <= 1
            error('configuracion: la hiperexponencial requiere cv2 > 1');
        end

        cfg.tamanoMomento2 = (1 + cfg.cv2)*cfg.tamanoMedio^2;

    otherwise

        error('Distribucion de tamanos no valida');

end

%% 5. TIEMPOS DE SERVICIO Y CARGA

% Tiempo medio de servicio por clase (s): E[S_k] = 8 E[X] / C_k
cfg.servicioMedio = (cfg.tamanoMedio * 8)./cfg.capacidad;

% Segundo momento del tiempo de servicio por clase (s^2)
cfg.servicioMomento2 = (64 * cfg.tamanoMomento2)./cfg.capacidad.^2;

% Tiempo medio de servicio global
servicioGlobal = sum(cfg.probClases .* cfg.servicioMedio);

if isempty(cfg.lambdaFija)

    % Carga fijada: se calcula la tasa de llegada
    cfg.lambda = cfg.rho / servicioGlobal;

else

    % Tasa de llegada fijada: se calcula la carga resultante
    cfg.lambda = cfg.lambdaFija;
    cfg.rho = cfg.lambda * servicioGlobal;

end

% Tasa de llegada de cada clase
cfg.lambdaClases = cfg.lambda * cfg.probClases;

% Capacidad maxima: tasa de llegada con la que rho = 1
cfg.lambdaMax = 1 / servicioGlobal;

if cfg.rho >= 1
    warning('configuracion:inestable', ...
        'Carga rho = %.2f >= 1: el sistema es inestable', cfg.rho);
end

end
