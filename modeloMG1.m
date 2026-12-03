
function sim = modeloMG1(cfg, usr, tr, politica)
%MODELOMG1 Simulacion de eventos discretos de una cola M/G/1 multiclase.
%
%   La estacion base es un unico servidor que reparte su tiempo de
%   transmision entre las descargas activas. La fraccion de recursos de
%   cada descarga la decide la politica (por defecto, planificador.m con
%   el algoritmo cfg.algoritmo). Una descarga que recibe la fraccion f
%   avanza a velocidad f * C_k, es decir, su servicio restante (medido en
%   segundos de uso exclusivo de la estacion base) disminuye a ritmo f.

%% 1. POLITICA DE PLANIFICACION

if nargin < 4 || isempty(politica)
    politica = @planificador;
end

%% 2. INICIALIZACION

N = cfg.numSolicitudes;

% Tiempo actual de simulacion
t = 0;

% Indice de la siguiente solicitud
siguiente = 1;

% Usuarios activos en el sistema (en orden de llegada)
activos = zeros(0,1);

% Tiempo de servicio restante
restante = tr.servicio;

% Instantes de finalizacion
salida = nan(N,1);

% Evolucion del numero de usuarios activos (para la visualizacion)
tiempoEventos = zeros(2*N+1,1);
usuariosEventos = zeros(2*N+1,1);
numEventos = 1;

%% 3. SIMULACION DE EVENTOS DISCRETOS

while siguiente <= N || ~isempty(activos)

    %% Sistema vacio

    if isempty(activos)

        t = tr.llegada(siguiente);

        activos = siguiente;

        siguiente = siguiente + 1;

        numEventos = numEventos + 1;
        tiempoEventos(numEventos) = t;
        usuariosEventos(numEventos) = 1;

        continue;

    end

    %% Reparto de recursos

    fracciones = politica(cfg, usr, activos, ...
        restante(activos));

    fracciones = fracciones(:);

    %% Tiempo hasta la siguiente llegada

    dtLlegada = inf;

    if siguiente <= N

        dtLlegada = max(0, ...
            tr.llegada(siguiente) - t);

    end

    %% Tiempo hasta la siguiente finalizacion

    tiemposFin = inf(numel(activos),1);

    atendidos = fracciones > 0;

    tiemposFin(atendidos) = ...
        restante(activos(atendidos)) ./ ...
        fracciones(atendidos);

    dtFin = min(tiemposFin);

    %% Tiempo hasta el siguiente evento

    dt = min(dtLlegada, dtFin);

    %% Actualizacion del servicio restante

    restante(activos) = max(0, ...
        restante(activos) - dt*fracciones);

    %% Procesamiento del evento

    if dtFin <= dtLlegada

        % Finalizacion de una (o varias) descargas
        t = t + dt;

        terminados = tiemposFin <= dt;

        salida(activos(terminados)) = t;

        activos(terminados) = [];

    else

        % Llegada de una nueva solicitud
        t = tr.llegada(siguiente);

        activos(end+1,1) = siguiente; %#ok<AGROW>

        siguiente = siguiente + 1;

    end

    numEventos = numEventos + 1;
    tiempoEventos(numEventos) = t;
    usuariosEventos(numEventos) = numel(activos);

end

%% 4. RESULTADOS DE LA SIMULACION

sim.llegada = tr.llegada;

sim.salida = salida;

sim.tiempoDescarga = salida - tr.llegada;

sim.tiempoTotal = t;

sim.clase = usr.clase;

sim.algoritmo = cfg.algoritmo;

sim.tiempoEventos = tiempoEventos(1:numEventos);

sim.usuariosEventos = usuariosEventos(1:numEventos);

end
