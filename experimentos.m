function resultados = experimentos(numSolicitudes, numReplicas)
%EXPERIMENTOS Barridos de parametros para el informe.
%
%   experimentos() ejecuta los cinco experimentos del proyecto, muestra
%   las figuras y las guarda (PNG) junto con las tablas (CSV) en la
%   carpeta resultados/ del proyecto.
%
%   experimentos(N) usa N solicitudes por simulacion (por defecto 10000).
%   experimentos(N, R) repite cada punto con R replicas independientes
%   (por defecto 5). Con experimentos(5000, 2) se obtiene una version
%   rapida para pruebas.
%
%   Cada punto simulado es la media de R replicas independientes (semillas
%   consecutivas) y su intervalo de confianza del 95 % se calcula entre
%   replicas con la t de Student. Como el tiempo de relajacion de la cola
%   crece como 1/(1-rho)^2, con cargas altas se simulan mas solicitudes
%   (ver factorCarga).
%
%   E1  Validacion: tiempo medio frente a la carga para FIFO, PS, SRPT
%       y DPS (simulacion con IC 95 % frente a teoria).
%   E2  Distancia y congestion: throughput de cada clase frente a la
%       carga con PS (velocidad efectiva C_k (1 - rho)).
%   E3  Evolucion 3G -> 4G -> 5G: tiempo medio frente a la demanda
%       (solicitudes/s) y demanda maxima admisible.
%   E4  DPS: efecto del peso de los usuarios alejados en el tiempo de
%       cada clase y en la equidad.
%   E5  Sensibilidad a la distribucion del tamano: PS es insensible,
%       FIFO no. Con tamanos muy variables la media converge despacio,
%       por eso se simulan 5 veces mas solicitudes.

if nargin < 1 || isempty(numSolicitudes)
    numSolicitudes = 10000;
end

if nargin < 2 || isempty(numReplicas)
    numReplicas = 5;
end

% Carpeta resultados/ junto a este archivo (no depende de pwd)
carpeta = fullfile(fileparts(mfilename('fullpath')), 'resultados');

if ~exist(carpeta, 'dir')
    mkdir(carpeta);
end

algoritmos = {'FIFO','PS','SRPT','DPS'};

colores = lines(4);

tInicio = tic;

fprintf('\nExperimentos con %d solicitudes y %d replicas por punto.\n', ...
    numSolicitudes, numReplicas);

%% ======================================================================
%  E1. VALIDACION: TIEMPO MEDIO FRENTE A LA CARGA
%  ======================================================================

fprintf('\nE1: tiempo medio frente a la carga...\n');

rhos = 0.1:0.1:0.9;
rhosTeo = 0.02:0.01:0.95;

simE1 = nan(numel(rhos), numel(algoritmos));
icE1 = nan(size(simE1));
teoE1 = nan(numel(rhosTeo), numel(algoritmos));
etiquetaTeo = cell(1, numel(algoritmos));

for a = 1:numel(algoritmos)

    for i = 1:numel(rhos)

        cfg = configuracion('rho', rhos(i), ...
            'numSolicitudes', factorCarga(rhos(i))*numSolicitudes, ...
            'algoritmo', algoritmos{a});

        r = ejecutarReplicas(cfg, numReplicas);

        simE1(i,a) = r.tiempoMedio;
        icE1(i,a) = r.icTiempoMedio;

    end

    for i = 1:numel(rhosTeo)

        cfg = configuracion('rho', rhosTeo(i));

        teo = modeloTeorico(cfg, algoritmos{a});

        teoE1(i,a) = teo.tiempoMedio;

    end

    % DPS con tamanos uniformes: la formula es una aproximacion
    if teo.exacto
        etiquetaTeo{a} = [algoritmos{a} ' (teoria)'];
    else
        etiquetaTeo{a} = [algoritmos{a} ' (teoria aprox.)'];
    end

end

fig = figure('Name','E1 - Validacion frente a la carga','Color','w');
temaClaro(fig);
ax = axes(fig);
hold(ax, 'on');

for a = 1:numel(algoritmos)

    plot(ax, rhosTeo, teoE1(:,a), '-', 'Color', colores(a,:), ...
        'LineWidth', 1.5, 'DisplayName', etiquetaTeo{a});

    errorbar(ax, rhos, simE1(:,a), icE1(:,a), 'o', ...
        'Color', colores(a,:), 'MarkerFaceColor', colores(a,:), ...
        'DisplayName', [algoritmos{a} ' (simulacion)']);

end

hold(ax, 'off');
set(ax, 'YScale', 'log', 'YTick', [0.2 0.3 0.5 1 2 3 5 10 20], ...
    'YTickLabel', {'0.2','0.3','0.5','1','2','3','5','10','20'});
grid(ax, 'on');
xlabel(ax, 'Carga \rho');
ylabel(ax, 'Tiempo medio de descarga E[T] (s)');
title(ax, 'E1: validacion del modelo M/G/1 multiclase (5G, tamano uniforme)');
legend(ax, 'Location', 'northwest', 'NumColumns', 2);

guardar(fig, carpeta, 'E1_validacion_carga');

tabla = array2table([rhos(:), simE1, icE1], 'VariableNames', ...
    [{'rho'}, strcat('T_', algoritmos), strcat('IC_', algoritmos)]);

writetable(tabla, fullfile(carpeta, 'E1_validacion_carga.csv'));

resultados.E1 = tabla;

%% ======================================================================
%  E2. DISTANCIA Y CONGESTION: THROUGHPUT POR CLASE CON PS
%  ======================================================================

fprintf('E2: throughput por clase frente a la carga...\n');

cfg = configuracion();
K = cfg.numClases;
clases = cfg.clases;

simE2 = nan(numel(rhos), K);
tiempoE2 = nan(numel(rhos), K);
icE2 = nan(numel(rhos), K);

for i = 1:numel(rhos)

    cfg = configuracion('rho', rhos(i), ...
        'numSolicitudes', factorCarga(rhos(i))*numSolicitudes, ...
        'algoritmo', 'PS');

    r = ejecutarReplicas(cfg, numReplicas);

    simE2(i,:) = r.throughputClase';
    tiempoE2(i,:) = r.tiempoMedioClase';
    icE2(i,:) = r.icTiempoClase';

end

fig = figure('Name','E2 - Distancia y congestion','Color','w', ...
    'Position', [100 100 1100 420]);
temaClaro(fig);

ax = subplot(1,2,1, 'Parent', fig);
hold(ax, 'on');

for k = 1:K

    plot(ax, rhosTeo, cfg.capacidad(k)*(1 - rhosTeo), '-', ...
        'Color', colores(k,:), 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s: C_k(1-\\rho)', clases{k}));

    plot(ax, rhos, simE2(:,k), 'o', 'Color', colores(k,:), ...
        'MarkerFaceColor', colores(k,:), ...
        'DisplayName', sprintf('%s (simulacion)', clases{k}));

end

hold(ax, 'off');
grid(ax, 'on');
xlabel(ax, 'Carga \rho');
ylabel(ax, 'Throughput de flujo (Mbps)');
title(ax, 'Velocidad efectiva por clase (5G, PS)');
legend(ax, 'Location', 'northeast');

ax = subplot(1,2,2, 'Parent', fig);
hold(ax, 'on');

for k = 1:K

    plot(ax, rhosTeo, cfg.servicioMedio(k)./(1 - rhosTeo), '-', ...
        'Color', colores(k,:), 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s: E[S_k]/(1-\\rho)', clases{k}));

    errorbar(ax, rhos, tiempoE2(:,k), icE2(:,k), 'o', ...
        'Color', colores(k,:), 'MarkerFaceColor', colores(k,:), ...
        'DisplayName', sprintf('%s (simulacion)', clases{k}));

end

hold(ax, 'off');
grid(ax, 'on');
xlabel(ax, 'Carga \rho');
ylabel(ax, 'Tiempo medio de descarga (s)');
title(ax, 'Tiempo de descarga por clase (5G, PS)');
legend(ax, 'Location', 'northwest');

guardar(fig, carpeta, 'E2_distancia_congestion');

tabla = array2table([rhos(:), simE2, tiempoE2, icE2], 'VariableNames', ...
    [{'rho'}, strcat('Throughput_', clases), strcat('T_', clases), ...
    strcat('IC_', clases)]);

writetable(tabla, fullfile(carpeta, 'E2_distancia_congestion.csv'));

resultados.E2 = tabla;

%% ======================================================================
%  E3. EVOLUCION 3G -> 4G -> 5G
%  ======================================================================

fprintf('E3: evolucion tecnologica...\n');

tecnologias = {'3G','4G','5G'};

fig = figure('Name','E3 - Evolucion 3G a 5G','Color','w', ...
    'Position', [100 100 1100 420]);
temaClaro(fig);

% (a) Tiempo medio con PS frente a la demanda (solicitudes/s)
ax = subplot(1,2,1, 'Parent', fig);
hold(ax, 'on');

filas = cell(numel(tecnologias), 1);
tiemposFijos = nan(numel(tecnologias), K);

% Demanda de referencia: la que carga una red 3G al 80 %
cfg3G = configuracion('tecnologia', '3G', 'rho', 0.8);
lambdaRef = cfg3G.lambda;

for t = 1:numel(tecnologias)

    cfg = configuracion('tecnologia', tecnologias{t});

    lambdas = logspace(log10(0.02*cfg.lambdaMax), ...
        log10(0.95*cfg.lambdaMax), 80);

    curva = nan(size(lambdas));

    for i = 1:numel(lambdas)
        c = configuracion('tecnologia', tecnologias{t}, ...
            'lambdaFija', lambdas(i));
        teo = modeloTeorico(c, 'PS');
        curva(i) = teo.tiempoMedio;
    end

    plot(ax, lambdas, curva, '-', 'Color', colores(t,:), ...
        'LineWidth', 1.5, 'DisplayName', [tecnologias{t} ' (teoria)']);

    % Algunos puntos simulados (cargas 0.2, 0.5 y 0.8)
    cargasSim = [0.2 0.5 0.8];
    lambdasSim = cargasSim*cfg.lambdaMax;
    puntos = nan(size(lambdasSim));
    ic = nan(size(lambdasSim));

    for i = 1:numel(lambdasSim)
        c = configuracion('tecnologia', tecnologias{t}, ...
            'lambdaFija', lambdasSim(i), 'algoritmo', 'PS', ...
            'numSolicitudes', factorCarga(cargasSim(i))*numSolicitudes);
        r = ejecutarReplicas(c, numReplicas);
        puntos(i) = r.tiempoMedio;
        ic(i) = r.icTiempoMedio;
    end

    errorbar(ax, lambdasSim, puntos, ic, 'o', 'Color', colores(t,:), ...
        'MarkerFaceColor', colores(t,:), ...
        'DisplayName', [tecnologias{t} ' (simulacion)']);

    % Misma demanda en todas las tecnologias
    c = configuracion('tecnologia', tecnologias{t}, ...
        'lambdaFija', lambdaRef, 'algoritmo', 'PS');
    c = configuracion('tecnologia', tecnologias{t}, ...
        'lambdaFija', lambdaRef, 'algoritmo', 'PS', ...
        'numSolicitudes', factorCarga(c.rho)*numSolicitudes);
    r = ejecutarReplicas(c, numReplicas);
    tiemposFijos(t,:) = r.tiempoMedioClase';

    filas{t} = {tecnologias{t}, cfg.lambdaMax, ...
        mat2str(cfg.capacidad), c.rho, r.tiempoMedio, r.icTiempoMedio};

end

xline(ax, lambdaRef, 'k--', 'Demanda de referencia', ...
    'HandleVisibility', 'off');

hold(ax, 'off');
set(ax, 'XScale', 'log', 'YScale', 'log');
grid(ax, 'on');
xlabel(ax, 'Demanda \lambda (solicitudes/s)');
ylabel(ax, 'Tiempo medio de descarga E[T] (s)');
title(ax, 'Tiempo de descarga frente a la demanda (PS)');
legend(ax, 'Location', 'northwest');

% (b) Tiempo por clase con la misma demanda
ax = subplot(1,2,2, 'Parent', fig);

bar(ax, categorical(tecnologias, tecnologias), tiemposFijos);
set(ax, 'YScale', 'log');
grid(ax, 'on');
ylabel(ax, 'Tiempo medio de descarga (s)');
title(ax, sprintf('Misma demanda (\\lambda = %.3f sol/s), PS', lambdaRef));
legend(ax, clases, 'Location', 'northeast');

guardar(fig, carpeta, 'E3_evolucion_tecnologica');

tabla = cell2table(vertcat(filas{:}), 'VariableNames', ...
    {'Tecnologia','DemandaMaxima_sol_s','Capacidades_Mbps', ...
    'CargaConDemandaRef','TiempoMedioConDemandaRef_s','IC95_s'});

writetable(tabla, fullfile(carpeta, 'E3_evolucion_tecnologica.csv'));

resultados.E3 = tabla;

%% ======================================================================
%  E4. DPS: PESO DE LOS USUARIOS ALEJADOS
%  ======================================================================

fprintf('E4: pesos de DPS...\n');

% Se usan tamanos exponenciales para que la formula de DPS sea exacta
pesosAlejada = [0.25 0.5 1 2 4 8 16];
pesosTeo = logspace(log10(0.2), log10(20), 60);

simE4 = nan(numel(pesosAlejada), K);
icE4 = nan(numel(pesosAlejada), K);
jainE4 = nan(numel(pesosAlejada), 1);
teoE4 = nan(numel(pesosTeo), K);

for i = 1:numel(pesosAlejada)

    cfg = configuracion('numSolicitudes', numSolicitudes, ...
        'algoritmo', 'DPS', ...
        'distribucion', 'exponencial', ...
        'pesosDPS', [1 1 pesosAlejada(i)]);

    r = ejecutarReplicas(cfg, numReplicas);

    simE4(i,:) = r.tiempoMedioClase';
    icE4(i,:) = r.icTiempoClase';
    jainE4(i) = r.indiceJain;

end

for i = 1:numel(pesosTeo)

    cfg = configuracion('distribucion', 'exponencial', ...
        'pesosDPS', [1 1 pesosTeo(i)]);

    teo = modeloTeorico(cfg, 'DPS');

    teoE4(i,:) = teo.tiempoMedioClase';

end

fig = figure('Name','E4 - Pesos DPS','Color','w', ...
    'Position', [100 100 1100 420]);
temaClaro(fig);

ax = subplot(1,2,1, 'Parent', fig);
hold(ax, 'on');

for k = 1:K

    plot(ax, pesosTeo, teoE4(:,k), '-', 'Color', colores(k,:), ...
        'LineWidth', 1.5, 'DisplayName', [clases{k} ' (teoria)']);

    errorbar(ax, pesosAlejada, simE4(:,k), icE4(:,k), 'o', ...
        'Color', colores(k,:), 'MarkerFaceColor', colores(k,:), ...
        'DisplayName', [clases{k} ' (simulacion)']);

end

hold(ax, 'off');
set(ax, 'XScale', 'log');
grid(ax, 'on');
xlabel(ax, 'Peso de la clase alejada (pesos [1 1 w])');
ylabel(ax, 'Tiempo medio de descarga (s)');
title(ax, 'DPS: tiempo por clase (5G, \rho = 0.7, exponencial)');
legend(ax, 'Location', 'best');

ax = subplot(1,2,2, 'Parent', fig);

semilogx(ax, pesosAlejada, jainE4, 'ko-', 'LineWidth', 1.5, ...
    'MarkerFaceColor', 'k');
grid(ax, 'on');
xlabel(ax, 'Peso de la clase alejada (pesos [1 1 w])');
ylabel(ax, 'Indice de Jain del throughput');
title(ax, 'Equidad entre clases');

guardar(fig, carpeta, 'E4_pesos_DPS');

tabla = array2table([pesosAlejada(:), simE4, icE4, jainE4], ...
    'VariableNames', [{'PesoAlejada'}, strcat('T_', clases), ...
    strcat('IC_', clases), {'IndiceJain'}]);

writetable(tabla, fullfile(carpeta, 'E4_pesos_DPS.csv'));

resultados.E4 = tabla;

%% ======================================================================
%  E5. SENSIBILIDAD A LA DISTRIBUCION DEL TAMANO
%  ======================================================================

fprintf('E5: sensibilidad a la distribucion del tamano...\n');

distribuciones = {'uniforme', 'exponencial', 'hiperexponencial', ...
    'hiperexponencial'};
cv2 = [nan, 1, 4, 10];
etiquetas = {'Uniforme (CV^2=0.08)', 'Exponencial (CV^2=1)', ...
    'H2 (CV^2=4)', 'H2 (CV^2=10)'};

algE5 = {'FIFO','PS','SRPT'};

% Con tamanos muy variables la media muestral converge despacio
% (depende de momentos altos del tamano): se simulan mas solicitudes.
numSolicitudesE5 = 5*numSolicitudes;

simE5 = nan(numel(distribuciones), numel(algE5));
icE5 = nan(size(simE5));
teoE5 = nan(size(simE5));

for d = 1:numel(distribuciones)

    args = {'numSolicitudes', numSolicitudesE5, ...
        'distribucion', distribuciones{d}};

    if strcmp(distribuciones{d}, 'hiperexponencial')
        args = [args, {'cv2', cv2(d)}]; %#ok<AGROW>
    end

    for a = 1:numel(algE5)

        cfg = configuracion(args{:}, 'algoritmo', algE5{a});

        r = ejecutarReplicas(cfg, numReplicas);

        simE5(d,a) = r.tiempoMedio;
        icE5(d,a) = r.icTiempoMedio;
        teoE5(d,a) = r.tiempoTeorico;

    end

end

fig = figure('Name','E5 - Distribucion del tamano','Color','w');
temaClaro(fig);
ax = axes(fig);

b = bar(ax, simE5);
hold(ax, 'on');

anchoGrupo = min(0.8, numel(algE5)/(numel(algE5) + 1.5));

for a = 1:numel(algE5)

    x = (1:numel(distribuciones)) - anchoGrupo/2 + ...
        (2*a - 1)*anchoGrupo/(2*numel(algE5));

    errorbar(ax, x, simE5(:,a), icE5(:,a), 'k.', 'LineWidth', 1, ...
        'HandleVisibility', 'off');

    plot(ax, x, teoE5(:,a), 'kd', 'MarkerFaceColor', 'y', ...
        'HandleVisibility', 'off');

end

hold(ax, 'off');
set(ax, 'XTick', 1:numel(distribuciones), 'XTickLabel', etiquetas);
grid(ax, 'on');
ylabel(ax, 'Tiempo medio de descarga E[T] (s)');
title(ax, 'E5: misma media, distinta variabilidad (5G, \rho = 0.7; rombos: teoria)');
legend(ax, b, algE5, 'Location', 'northwest');

guardar(fig, carpeta, 'E5_distribucion_tamano');

tabla = array2table([simE5, icE5, teoE5], 'VariableNames', ...
    [strcat('Sim_', algE5), strcat('IC_', algE5), strcat('Teo_', algE5)], ...
    'RowNames', strrep(etiquetas, '^', ''));

writetable(tabla, fullfile(carpeta, 'E5_distribucion_tamano.csv'), ...
    'WriteRowNames', true);

resultados.E5 = tabla;

fprintf('\nExperimentos completados en %.1f s. Resultados en %s\n', ...
    toc(tInicio), carpeta);

end

%% ========================================================================
%  FUNCIONES LOCALES
%  ========================================================================

function met = ejecutar(cfg)
% Ejecuta una simulacion completa con la configuracion dada.

rng(cfg.semilla);

red = escenarioRed(cfg);
usr = usuarios(cfg, red);
tr = trafico(cfg, usr);

sim = modeloMG1(cfg, usr, tr, @planificador);
met = metricas(cfg, usr, tr, sim);

end

function r = ejecutarReplicas(cfg, numReplicas)
% Ejecuta numReplicas simulaciones independientes (semillas consecutivas
% a partir de cfg.semilla) y devuelve la media de cada metrica y el
% semiancho del IC 95 % entre replicas (t de Student con R-1 g.l.).
% Con una sola replica se usa el IC por medias por lotes de metricas.m.

semilla0 = cfg.semilla;

lista = cell(1, numReplicas);

for i = 1:numReplicas
    cfg.semilla = semilla0 + i - 1;
    lista{i} = ejecutar(cfg);
end

m = [lista{:}];

tiempos = [m.tiempoMedio];                % 1 x R
tiemposClase = [m.tiempoMedioClase];      % K x R

r.tiempoMedio = mean(tiempos);
r.tiempoMedioClase = mean(tiemposClase, 2);
r.throughputClase = mean([m.throughputClase], 2);
r.indiceJain = mean([m.indiceJain]);
r.tiempoTeorico = m(1).tiempoTeorico;
r.tiempoTeoricoClase = m(1).tiempoTeoricoClase;

if numReplicas >= 2
    t = tStudent975(numReplicas - 1);
    r.icTiempoMedio = t*std(tiempos)/sqrt(numReplicas);
    r.icTiempoClase = t*std(tiemposClase, 0, 2)/sqrt(numReplicas);
else
    r.icTiempoMedio = m.icTiempoMedio;
    r.icTiempoClase = m.icTiempoClase;
end

end

function f = factorCarga(rho)
% Multiplicador del numero de solicitudes segun la carga: 1 hasta
% rho = 0.7, 2 con rho = 0.8 y 3 con rho = 0.9. El tiempo de relajacion
% de la cola crece como 1/(1-rho)^2 y sin este ajuste los IC de las
% cargas altas son muy anchos.

f = max(1, ceil(0.3/(1 - rho) - 1e-9));

end

function temaClaro(fig)
% Fuerza el tema claro (MATLAB R2025a o posterior sigue el tema del
% sistema operativo; con tema oscuro las figuras exportadas no se leen).

if isprop(fig, 'Theme')
    fig.Theme = 'light';
end

end

function guardar(fig, carpeta, nombre)
% Guarda la figura en formato PNG.

saveas(fig, fullfile(carpeta, [nombre '.png']));

end
