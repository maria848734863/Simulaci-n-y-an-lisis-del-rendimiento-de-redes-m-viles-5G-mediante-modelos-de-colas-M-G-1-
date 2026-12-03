
function sim = modeloMG1(cfg, usr, tr, politica)

%% 1. POLITICA DE PLANIFICACION INICIAL

% Si no se proporciona un planificador,
% se utiliza Processor Sharing (PS)

if nargin < 4

    if ~strcmpi(cfg.algoritmo,'PS')
        error('Por ahora solo esta implementado PS');
    end

    politica = @(cfg,usr,activos,restante) ...
        ones(numel(activos),1)/numel(activos);

end

%% 2. INICIALIZACION

N = cfg.numSolicitudes;

% Tiempo actual de simulacion
t = 0;

% Indice de la siguiente solicitud
siguiente = 1;

% Usuarios activos en el sistema
activos = zeros(0,1);

% Tiempo de servicio restante
restante = tr.servicio;

% Instantes de finalizacion
salida = nan(N,1);

%% 3. SIMULACION DE EVENTOS DISCRETOS

while siguiente <= N || ~isempty(activos)

    %% Sistema vacio

    if isempty(activos)

        t = tr.llegada(siguiente);

        activos = siguiente;

        siguiente = siguiente + 1;

        continue;

    end

    %% Reparto de recursos

    fracciones = politica(cfg, usr, activos, ...
        restante(activos));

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

        % Finalizacion de una descarga
        t = t + dt;

        terminados = tiemposFin <= dt;

        salida(activos(terminados)) = t;

        activos(terminados) = [];

    else

        % Llegada de una nueva solicitud
        t = tr.llegada(siguiente);

        activos(end+1,1) = siguiente;

        siguiente = siguiente + 1;

    end

end

%% 4. RESULTADOS DE LA SIMULACION

sim.llegada = tr.llegada;

sim.salida = salida;

sim.tiempoDescarga = salida - tr.llegada;

sim.tiempoTotal = t;

sim.clase = usr.clase;

sim.algoritmo = cfg.algoritmo;

end
