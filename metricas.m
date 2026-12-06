
function met = metricas(cfg, usr, tr, sim)
%METRICAS Indicadores de rendimiento de una simulacion.
%
%   Los tiempos medios se calculan descartando el periodo transitorio
%   inicial (cfg.fraccionTransitorio) y se acompanan de un intervalo de
%   confianza del 95 % obtenido por el metodo de medias por lotes
%   (cfg.numLotes lotes). Ademas se calcula el resultado teorico del
%   algoritmo simulado (modeloTeorico.m) y el error relativo.

%% 1. INFORMACION GENERAL

met.tecnologia = cfg.tecnologia;
met.algoritmo = sim.algoritmo;

met.numSolicitudes = numel(sim.tiempoDescarga);

% Solicitudes validas: se descarta el transitorio inicial
N = met.numSolicitudes;
inicio = floor(cfg.fraccionTransitorio * N) + 1;

validas = false(N,1);
validas(inicio:end) = true;

T = sim.tiempoDescarga;

%% 2. TIEMPOS DE DESCARGA

met.tiempoMedio = mean(T(validas));

met.icTiempoMedio = mediasPorLotes(T(validas), cfg.numLotes);

met.tiempoMaximo = max(T(validas));

met.tiempoMinimo = min(T(validas));

% Ventana de observacion: llegadas posteriores al transitorio. Todas las
% metricas globales se calculan sobre las mismas solicitudes validas que
% los tiempos medios.
ventana = tr.llegada(end) - tr.llegada(inicio);

% Tasa de llegada observada en la ventana
lambdaObservada = (N - inicio)/ventana;

%% 3. RENDIMIENTO GLOBAL DE LA RED

% Bits transmitidos por unidad de tiempo (en regimen estacionario lo que
% sale es igual a lo que entra)
met.throughputGlobal = ...
    sum(tr.tamanoMbit(validas))/ventana;

%% 4. UTILIZACION DE LA RED

% Fraccion de tiempo en que la estacion base transmite (la politica es
% conservativa: el servidor solo descansa cuando no hay descargas)
met.utilizacion = ...
    sum(tr.servicio(validas))/ventana;

%% 5. CARGA DE TRAFICO GENERADA

met.cargaReal = ...
    sum(tr.servicio)/tr.llegada(end);

%% 6. NUMERO MEDIO DE USUARIOS ACTIVOS

% Ley de Little: E[N] = lambda * E[T]
met.usuariosMedios = ...
    lambdaObservada * met.tiempoMedio;

%% 7. METRICAS POR CLASE

K = cfg.numClases;

met.numUsuariosClase = zeros(K,1);
met.tiempoMedioClase = nan(K,1);
met.icTiempoClase = nan(K,1);
met.throughputClase = nan(K,1);
met.retardoNormalizadoClase = nan(K,1);

for k = 1:K

    indices = usr.clase == k;

    met.numUsuariosClase(k) = sum(indices);

    indicesValidos = indices & validas;

    if any(indicesValidos)

        met.tiempoMedioClase(k) = ...
            mean(T(indicesValidos));

        met.icTiempoClase(k) = ...
            mediasPorLotes(T(indicesValidos), cfg.numLotes);

        % Throughput de flujo: E[tamano] / E[tiempo de descarga]
        met.throughputClase(k) = ...
            mean(tr.tamanoMbit(indicesValidos)) / ...
            met.tiempoMedioClase(k);

        % Retardo normalizado (slowdown): E[T] / E[S]
        met.retardoNormalizadoClase(k) = ...
            met.tiempoMedioClase(k) / ...
            mean(tr.servicio(indicesValidos));

    end

end

%% 8. EQUIDAD ENTRE CLASES

% Indice de Jain sobre el throughput de cada clase (1 = equitativo)
x = met.throughputClase(~isnan(met.throughputClase));

met.indiceJain = sum(x)^2/(numel(x)*sum(x.^2));

%% 9. COMPARACION CON EL MODELO TEORICO

teo = modeloTeorico(cfg, sim.algoritmo);

met.teoricoExacto = teo.exacto;
met.tiempoTeorico = teo.tiempoMedio;
met.tiempoTeoricoClase = teo.tiempoMedioClase;
met.throughputTeoricoClase = teo.throughputClase;
met.usuariosTeoricos = teo.usuariosMedios;

met.errorTiempoClase = 100*abs(met.tiempoMedioClase - ...
    teo.tiempoMedioClase)./teo.tiempoMedioClase;

met.errorTiempo = 100*abs(met.tiempoMedio - teo.tiempoMedio) / ...
    teo.tiempoMedio;

% El valor teorico esta dentro del intervalo de confianza
met.dentroICClase = abs(met.tiempoMedioClase - ...
    teo.tiempoMedioClase) <= met.icTiempoClase;

%% 10. TABLA DE RESULTADOS POR CLASE

met.tablaClases = table( ...
    cfg.clases(:), ...
    met.numUsuariosClase, ...
    met.tiempoMedioClase, ...
    met.icTiempoClase, ...
    met.tiempoTeoricoClase, ...
    met.errorTiempoClase, ...
    met.throughputClase, ...
    met.retardoNormalizadoClase, ...
    'VariableNames', ...
    {'Clase','Solicitudes','TiempoMedio_s','IC95_s', ...
    'TiempoTeorico_s','Error_pct','Throughput_Mbps', ...
    'RetardoNormalizado'});

end

%% ========================================================================
%  FUNCIONES LOCALES
%  ========================================================================

function semiancho = mediasPorLotes(muestras, numLotes)
% Semiancho del intervalo de confianza del 95 % de la media mediante el
% metodo de medias por lotes (lotes consecutivos en orden de llegada).

n = numel(muestras);
numLotes = min(numLotes, floor(n/2));

if numLotes < 2
    semiancho = nan;
    return;
end

tamLote = floor(n/numLotes);

lotes = reshape(muestras(1:tamLote*numLotes), tamLote, numLotes);

mediasLote = mean(lotes, 1);

semiancho = tStudent975(numLotes - 1) * ...
    std(mediasLote)/sqrt(numLotes);

end
