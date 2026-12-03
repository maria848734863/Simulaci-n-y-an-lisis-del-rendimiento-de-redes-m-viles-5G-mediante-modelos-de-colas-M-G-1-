
function visualizacion(cfg, red, usr, met, sim, ejes)
%VISUALIZACION Representacion grafica de los resultados.
%
%   visualizacion(cfg, red, usr, met) crea una figura con los resultados
%   de los algoritmos contenidos en el vector de estructuras met.
%
%   visualizacion(cfg, red, usr, met, sim) anade la evolucion del numero
%   de usuarios activos en el tiempo.
%
%   visualizacion(cfg, red, usr, met, sim, ejes) dibuja en los 6 ejes
%   indicados (se usa desde la interfaz grafica).

if nargin < 5
    sim = [];
end

%% 1. PREPARACION DE LOS RESULTADOS

algoritmos = {met.algoritmo};

nAlg = numel(algoritmos);

tiemposClase = [met.tiempoMedioClase];          % K x nAlg
icClase = [met.icTiempoClase];
teoricoClase = [met.tiempoTeoricoClase];

throughputClase = [met.throughputClase];
throughputTeorico = [met.throughputTeoricoClase];

tiemposGlobales = [met.tiempoMedio];
icGlobal = [met.icTiempoMedio];
tiemposTeoricos = [met.tiempoTeorico];

colores = lines(max(cfg.numClases, nAlg));

%% 2. CREACION DE LA VENTANA (SI NO SE INDICAN EJES)

if nargin < 6 || isempty(ejes)

    fig = figure('Name','Simulador de redes moviles', ...
        'NumberTitle','off', ...
        'Color','w', ...
        'Position',[60 60 1400 800]);

    ejes = gobjects(6,1);

    for i = 1:6
        ejes(i) = subplot(2,3,i, 'Parent', fig);
    end

    sgtitle(fig, sprintf( ...
        'Red %s - Modelo M/G/1 multiclase - Carga %.0f%% - Tamanos %s', ...
        cfg.tecnologia, cfg.rho*100, cfg.distribucion));

end

for i = 1:numel(ejes)
    limpiarEje(ejes(i));
end

%% 3. DISTRIBUCION DE USUARIOS

ax = ejes(1);

hold(ax, 'on');

theta = linspace(0,2*pi,300);

% Representacion de las zonas de cobertura
for k = 2:length(red.limites)

    radio = red.limites(k);

    plot(ax, red.estacionBase(1) + radio*cos(theta), ...
        red.estacionBase(2) + radio*sin(theta), ...
        'k--','LineWidth',1, ...
        'HandleVisibility','off');

end

% Mostrar una muestra de 300 solicitudes
Nmostrar = min(300,numel(usr.id));

x = usr.x(1:Nmostrar);
y = usr.y(1:Nmostrar);

for k = 1:cfg.numClases

    indices = usr.clase(1:Nmostrar) == k;

    scatter(ax, x(indices), y(indices), 25, ...
        colores(k,:), 'filled', ...
        'DisplayName', sprintf('%s (%g Mbps)', ...
        cfg.clases{k}, cfg.capacidad(k)));

end

% Estacion base
plot(ax, red.estacionBase(1), red.estacionBase(2), ...
    'kp','MarkerSize',15, ...
    'MarkerFaceColor','k', ...
    'DisplayName','Estacion base');

axis(ax, 'equal');
grid(ax, 'on');

xlabel(ax, 'Posicion X normalizada');
ylabel(ax, 'Posicion Y normalizada');

title(ax, sprintf('Distribucion de usuarios (%s)', cfg.tecnologia));

legend(ax, 'Location', 'southoutside', 'NumColumns', 2);

hold(ax, 'off');

%% 4. TIEMPO MEDIO DE DESCARGA POR CLASE (SIMULADO Y TEORICO)

barrasConTeoria(ejes(2), tiemposClase, icClase, teoricoClase, ...
    cfg.clases, algoritmos);

xlabel(ejes(2), 'Clase de usuario');
ylabel(ejes(2), 'Tiempo medio de descarga (s)');
title(ejes(2), 'Tiempo medio por clase (barras: simulado, \diamond: teorico)');

%% 5. THROUGHPUT POR CLASE

barrasConTeoria(ejes(3), throughputClase, [], throughputTeorico, ...
    cfg.clases, algoritmos);

xlabel(ejes(3), 'Clase de usuario');
ylabel(ejes(3), 'Throughput (Mbps)');
title(ejes(3), 'Throughput de flujo por clase');

%% 6. TIEMPO MEDIO GLOBAL

barrasConTeoria(ejes(4), tiemposGlobales, icGlobal, tiemposTeoricos, ...
    algoritmos, {'Simulado'});

xlabel(ejes(4), 'Algoritmo de planificacion');
ylabel(ejes(4), 'Tiempo medio de descarga (s)');
title(ejes(4), 'Comparacion global de algoritmos');

%% 7. USUARIOS ACTIVOS EN EL TIEMPO

ax = ejes(5);

if ~isempty(sim)

    hold(ax, 'on');

    % Ventana con las primeras 400 llegadas
    tFin = sim(1).llegada(min(400, numel(sim(1).llegada)));

    for i = 1:numel(sim)

        ventana = sim(i).tiempoEventos <= tFin;

        stairs(ax, sim(i).tiempoEventos(ventana), ...
            sim(i).usuariosEventos(ventana), ...
            'Color', colores(i,:), 'LineWidth', 1, ...
            'DisplayName', sim(i).algoritmo);

    end

    hold(ax, 'off');

    legend(ax, 'Location', 'best');

end

grid(ax, 'on');

xlabel(ax, 'Tiempo (s)');
ylabel(ax, 'Usuarios activos');
title(ax, 'Evolucion de la congestion');

%% 8. EQUIDAD Y NUMERO MEDIO DE USUARIOS

ax = ejes(6);

jain = [met.indiceJain];

bar(ax, 1:nAlg, jain, 0.5);

% Numero medio de usuarios en el sistema sobre cada barra
for i = 1:nAlg
    text(ax, i, jain(i) + 0.03, sprintf('E[N] = %.2f', ...
        met(i).usuariosMedios), 'HorizontalAlignment', 'center', ...
        'FontSize', 9);
end

ylim(ax, [0 1.15]);
ylabel(ax, 'Indice de Jain del throughput');

set(ax, 'XTick', 1:nAlg, 'XTickLabel', algoritmos);
xlim(ax, [0.5 nAlg + 0.5]);

grid(ax, 'on');

title(ax, 'Equidad entre clases (1 = equitativo)');

end

%% ========================================================================
%  FUNCIONES LOCALES
%  ========================================================================

function limpiarEje(ax)
% Deja el eje vacio y con las escalas por defecto (vale para axes y
% uiaxes sin modificar su posicion en la interfaz).

legend(ax, 'off');
cla(ax);
hold(ax, 'off');
axis(ax, 'normal');
set(ax, 'XScale', 'linear', 'YScale', 'linear', ...
    'XLimMode', 'auto', 'YLimMode', 'auto', ...
    'XTickMode', 'auto', 'XTickLabelMode', 'auto');
title(ax, '');
xlabel(ax, '');
ylabel(ax, '');

end

function barrasConTeoria(ax, Y, IC, Yteo, etiquetas, series)
% Barras agrupadas (simulacion) con intervalos de confianza y marcadores
% con el valor teorico.

Y = reshape(Y, numel(etiquetas), []);

nGrupos = size(Y,1);
nBarras = size(Y,2);

hold(ax, 'on');

if nGrupos == 1
    % Un solo grupo: se duplica para que bar dibuje barras agrupadas
    b = bar(ax, [Y; nan(1,nBarras)]);
    xlim(ax, [0.5 1.5]);
else
    b = bar(ax, Y);
end

% Posicion horizontal de cada barra
anchoGrupo = min(0.8, nBarras/(nBarras + 1.5));

posX = zeros(nGrupos, nBarras);

for i = 1:nBarras
    posX(:,i) = (1:nGrupos)' - anchoGrupo/2 + ...
        (2*i - 1)*anchoGrupo/(2*nBarras);
end

if nBarras == 1
    posX = (1:nGrupos)';
end

% Intervalos de confianza
if ~isempty(IC)

    IC = reshape(IC, nGrupos, nBarras);

    errorbar(ax, posX(:), Y(:), IC(:), 'k.', ...
        'LineWidth', 1, 'HandleVisibility', 'off');

end

% Valores teoricos
hTeo = plot(ax, posX(:), Yteo(:), 'kd', ...
    'MarkerFaceColor', 'y', 'MarkerSize', 7);

hold(ax, 'off');

set(ax, 'XTick', 1:nGrupos, 'XTickLabel', etiquetas);

grid(ax, 'on');

legend(ax, [b(:); hTeo], [series(:); {'Teorico'}], 'Location', 'best');

end
