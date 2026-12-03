function fig = interfaz()
%INTERFAZ Interfaz grafica del simulador M/G/1 multiclase.
%
%   interfaz() abre una ventana desde la que se pueden modificar los
%   parametros de la simulacion (tecnologia, capacidades, carga o demanda,
%   distribucion del tamano, numero de solicitudes, pesos DPS y
%   algoritmos), ejecutar la simulacion y ver los resultados, las tablas
%   de validacion y un barrido de carga.
%
%   Requiere MATLAB R2020a o posterior (uifigure, uigridlayout).

cfg0 = configuracion();

%% 1. VENTANA PRINCIPAL

fig = uifigure('Name', 'Simulador de redes moviles - M/G/1 multiclase', ...
    'Position', [40 40 1500 860]);

principal = uigridlayout(fig, [1 2]);
principal.ColumnWidth = {320, '1x'};

%% 2. PANEL DE PARAMETROS

panel = uipanel(principal, 'Title', 'Parametros de la simulacion');
panel.Layout.Row = 1;
panel.Layout.Column = 1;

filas = 21;
g = uigridlayout(panel, [filas 4]);
g.RowHeight = repmat({22}, 1, filas);
g.RowHeight{end} = '1x';
g.ColumnWidth = {'1.4x', '1x', '1x', '1x'};
g.RowSpacing = 6;

fila = 0;

% --- Tecnologia
fila = fila + 1;
etiqueta(g, fila, 'Tecnologia');
ddTecnologia = uidropdown(g, 'Items', {'3G','4G','5G'}, ...
    'Value', cfg0.tecnologia, ...
    'ValueChangedFcn', @(~,~) cambiarTecnologia());
colocar(ddTecnologia, fila, [2 4]);

% --- Capacidades
fila = fila + 1;
etiqueta(g, fila, 'Capacidad (Mbps)');
efCapacidad = gobjects(1,3);
for k = 1:3
    efCapacidad(k) = uieditfield(g, 'numeric', ...
        'Value', cfg0.capacidad(k), 'Limits', [1e-3 Inf], ...
        'Tooltip', sprintf('Clase %s', cfg0.clases{k}));
    colocar(efCapacidad(k), fila, k + 1);
end

fila = fila + 1;
etiqueta(g, fila, '');
for k = 1:3
    l = uilabel(g, 'Text', cfg0.clases{k}, 'FontSize', 10, ...
        'HorizontalAlignment', 'center');
    colocar(l, fila, k + 1);
end

% --- Modo de carga
fila = fila + 1;
etiqueta(g, fila, 'Definir la carga por');
ddModo = uidropdown(g, 'Items', {'Carga rho', 'Demanda lambda'}, ...
    'Value', 'Carga rho', ...
    'ValueChangedFcn', @(~,~) cambiarModo());
colocar(ddModo, fila, [2 4]);

% --- Carga rho
fila = fila + 1;
etiqueta(g, fila, 'Carga rho');
slRho = uislider(g, 'Limits', [0.05 0.95], 'Value', cfg0.rho, ...
    'MajorTicks', [], 'MinorTicks', [], ...
    'ValueChangedFcn', @(~,~) sliderRhoCambiado());
colocar(slRho, fila, [2 3]);
efRho = uieditfield(g, 'numeric', 'Value', cfg0.rho, ...
    'Limits', [0.01 0.99], ...
    'ValueChangedFcn', @(~,~) campoRhoCambiado());
colocar(efRho, fila, 4);

% --- Demanda lambda
fila = fila + 1;
etiqueta(g, fila, 'Demanda (sol/s)');
efLambda = uieditfield(g, 'numeric', 'Value', round(cfg0.lambda, 3), ...
    'Limits', [1e-6 Inf], 'Enable', 'off');
colocar(efLambda, fila, [2 4]);

% --- Distribucion del tamano
fila = fila + 1;
etiqueta(g, fila, 'Tamano de archivo');
ddDistribucion = uidropdown(g, ...
    'Items', {'uniforme','exponencial','hiperexponencial'}, ...
    'Value', cfg0.distribucion, ...
    'ValueChangedFcn', @(~,~) cambiarDistribucion());
colocar(ddDistribucion, fila, [2 4]);

fila = fila + 1;
etiqueta(g, fila, 'Min / Max (MB)');
efMin = uieditfield(g, 'numeric', 'Value', cfg0.tamanoMin, ...
    'Limits', [0 Inf], 'Tooltip', ...
    'Exponencial y H2 usan la media (min + max)/2');
colocar(efMin, fila, 2);
efMax = uieditfield(g, 'numeric', 'Value', cfg0.tamanoMax, ...
    'Limits', [1e-3 Inf]);
colocar(efMax, fila, 3);

fila = fila + 1;
etiqueta(g, fila, 'CV^2 (H2)');
efCv2 = uieditfield(g, 'numeric', 'Value', cfg0.cv2, ...
    'Limits', [1.01 1000], 'Enable', 'off');
colocar(efCv2, fila, 2);

% --- Simulacion
fila = fila + 1;
etiqueta(g, fila, 'Solicitudes');
efN = uieditfield(g, 'numeric', 'Value', cfg0.numSolicitudes, ...
    'Limits', [500 1e6], 'RoundFractionalValues', 'on');
colocar(efN, fila, [2 3]);

fila = fila + 1;
etiqueta(g, fila, 'Semilla');
efSemilla = uieditfield(g, 'numeric', 'Value', cfg0.semilla, ...
    'Limits', [0 2^32-1], 'RoundFractionalValues', 'on');
colocar(efSemilla, fila, [2 3]);

% --- Pesos DPS
fila = fila + 1;
etiqueta(g, fila, 'Pesos DPS');
efPesos = gobjects(1,3);
for k = 1:3
    efPesos(k) = uieditfield(g, 'numeric', ...
        'Value', cfg0.pesosDPS(k), 'Limits', [1e-6 Inf], ...
        'Tooltip', sprintf('Peso de la clase %s', cfg0.clases{k}));
    colocar(efPesos(k), fila, k + 1);
end

% --- Algoritmos
fila = fila + 1;
etiqueta(g, fila, 'Algoritmos');

fila = fila + 1;
nombresAlg = {'FIFO','PS','SRPT','DPS'};
cbAlg = gobjects(1,4);
for a = 1:4
    cbAlg(a) = uicheckbox(g, 'Text', nombresAlg{a}, 'Value', true);
    colocar(cbAlg(a), fila, a);
end

% --- Botones
fila = fila + 2;
btSimular = uibutton(g, 'Text', 'Simular', ...
    'FontWeight', 'bold', ...
    'ButtonPushedFcn', @(~,~) simular());
colocar(btSimular, fila, [1 4]);

fila = fila + 1;
btBarrido = uibutton(g, 'Text', 'Barrido de carga', ...
    'ButtonPushedFcn', @(~,~) barrido());
colocar(btBarrido, fila, [1 4]);

fila = fila + 1;
btExperimentos = uibutton(g, 'Text', 'Ejecutar todos los experimentos', ...
    'ButtonPushedFcn', @(~,~) lanzarExperimentos());
colocar(btExperimentos, fila, [1 4]);

% --- Resumen
fila = fila + 2;
txtResumen = uitextarea(g, 'Editable', 'off', 'FontName', 'Consolas', ...
    'Value', {'Pulse "Simular" para empezar.'});
txtResumen.Layout.Row = [fila filas];
txtResumen.Layout.Column = [1 4];

%% 3. PESTANAS DE RESULTADOS

pestanas = uitabgroup(principal);
pestanas.Layout.Row = 1;
pestanas.Layout.Column = 2;

% --- Graficas
tabGraficas = uitab(pestanas, 'Title', 'Resultados');
gGraf = uigridlayout(tabGraficas, [2 3]);

ejes = gobjects(6,1);
for i = 1:6
    ejes(i) = uiaxes(gGraf);
    ejes(i).Layout.Row = ceil(i/3);
    ejes(i).Layout.Column = mod(i-1, 3) + 1;
end

% --- Tablas
tabTablas = uitab(pestanas, 'Title', 'Tablas y validacion');
gTab = uigridlayout(tabTablas, [4 1]);
gTab.RowHeight = {22, '1x', 22, '2x'};

uilabel(gTab, 'Text', 'Resultados globales', 'FontWeight', 'bold');
tablaGlobal = uitable(gTab);
uilabel(gTab, 'Text', ...
    'Validacion por clase (simulacion frente a teoria, IC 95 % por medias por lotes)', ...
    'FontWeight', 'bold');
tablaValidacion = uitable(gTab);

% --- Barrido de carga
tabBarrido = uitab(pestanas, 'Title', 'Barrido de carga');
gBar = uigridlayout(tabBarrido, [1 2]);
ejeBarrido = uiaxes(gBar);
ejeBarridoClase = uiaxes(gBar);
title(ejeBarrido, 'Pulse "Barrido de carga"');

%% ======================================================================
%  CALLBACKS
%  ======================================================================

    function cfg = leerConfiguracion()
        % Construye cfg a partir de los controles.

        args = { ...
            'tecnologia', ddTecnologia.Value, ...
            'capacidad', arrayfun(@(e) e.Value, efCapacidad), ...
            'distribucion', ddDistribucion.Value, ...
            'tamanoMin', efMin.Value, ...
            'tamanoMax', efMax.Value, ...
            'cv2', efCv2.Value, ...
            'numSolicitudes', efN.Value, ...
            'semilla', efSemilla.Value, ...
            'pesosDPS', arrayfun(@(e) e.Value, efPesos)};

        if strcmp(ddModo.Value, 'Carga rho')
            args = [args, {'rho', efRho.Value}];
        else
            args = [args, {'lambdaFija', efLambda.Value}];
        end

        if efMax.Value <= efMin.Value
            error('El tamano maximo debe ser mayor que el minimo.');
        end

        cfg = configuracion(args{:});

    end

    function algs = algoritmosSeleccionados()
        algs = nombresAlg(arrayfun(@(c) c.Value, cbAlg));
        if isempty(algs)
            error('Seleccione al menos un algoritmo.');
        end
    end

    function simular()

        try
            cfg = leerConfiguracion();
            algs = algoritmosSeleccionados();
        catch err
            uialert(fig, err.message, 'Parametros no validos');
            return;
        end

        if cfg.rho >= 1
            uialert(fig, sprintf(['La carga resultante es rho = %.2f >= 1: ', ...
                'el sistema es inestable. Reduzca la demanda.'], cfg.rho), ...
                'Sistema inestable');
            return;
        end

        dlg = uiprogressdlg(fig, 'Title', 'Simulando', ...
            'Message', 'Generando usuarios y trafico...');

        try
            ejecutarSimulacion(cfg, algs, dlg);
        catch err
            uialert(fig, err.message, 'Error en la simulacion');
        end

        close(dlg);

    end

    function ejecutarSimulacion(cfg, algs, dlg)

        rng(cfg.semilla);

        red = escenarioRed(cfg);
        usr = usuarios(cfg, red);
        tr = trafico(cfg, usr);

        metCelda = cell(1, numel(algs));
        simCelda = cell(1, numel(algs));

        for a = 1:numel(algs)

            dlg.Value = (a - 1)/numel(algs);
            dlg.Message = sprintf('Simulando %s...', algs{a});
            drawnow;

            cfg.algoritmo = algs{a};

            simCelda{a} = modeloMG1(cfg, usr, tr, @planificador);
            metCelda{a} = metricas(cfg, usr, tr, simCelda{a});

        end

        met = [metCelda{:}];
        sim = [simCelda{:}];

        dlg.Message = 'Dibujando resultados...';
        dlg.Value = 1;
        drawnow;

        visualizacion(cfg, red, usr, met, sim, ejes);

        actualizarTablas(cfg, met);

        % Sincroniza rho / lambda con el modo no seleccionado
        efLambda.Value = max(cfg.lambda, 1e-6);
        efRho.Value = min(max(cfg.rho, 0.01), 0.99);
        slRho.Value = min(max(cfg.rho, 0.05), 0.95);

        lineas = {
            sprintf('Tecnologia:   %s', cfg.tecnologia)
            sprintf('Capacidades:  %s Mbps', mat2str(cfg.capacidad))
            sprintf('Carga rho:    %.3f', cfg.rho)
            sprintf('Demanda:      %.4f sol/s', cfg.lambda)
            sprintf('Max. demanda: %.4f sol/s', cfg.lambdaMax)
            sprintf('E[S] clases:  %s s', mat2str(cfg.servicioMedio, 3))
            ''
            'E[T] simulado / teorico (s):'
            };

        for a = 1:numel(met)
            lineas{end+1, 1} = sprintf('  %-5s %8.4f / %8.4f', ...
                met(a).algoritmo, met(a).tiempoMedio, met(a).tiempoTeorico); %#ok<AGROW>
        end

        txtResumen.Value = lineas;

        pestanas.SelectedTab = tabGraficas;

    end

    function actualizarTablas(cfg, met)

        tablaGlobal.Data = table( ...
            {met.algoritmo}', ...
            [met.tiempoMedio]', ...
            [met.icTiempoMedio]', ...
            [met.tiempoTeorico]', ...
            [met.errorTiempo]', ...
            [met.tiempoMaximo]', ...
            [met.throughputGlobal]', ...
            [met.utilizacion]'*100, ...
            [met.usuariosMedios]', ...
            [met.usuariosTeoricos]', ...
            [met.indiceJain]', ...
            'VariableNames', {'Algoritmo','E[T] sim (s)','IC95 (s)', ...
            'E[T] teo (s)','Error (%)','T max (s)','Throughput (Mbps)', ...
            'Utilizacion (%)','E[N] sim','E[N] teo','Indice Jain'});

        filasV = {};

        for a = 1:numel(met)
            for k = 1:cfg.numClases

                if met(a).teoricoExacto
                    tipo = 'exacta';
                else
                    tipo = 'aproximada';
                end

                filasV(end+1,:) = { ...
                    met(a).algoritmo, cfg.clases{k}, ...
                    met(a).numUsuariosClase(k), ...
                    met(a).tiempoMedioClase(k), ...
                    met(a).icTiempoClase(k), ...
                    met(a).tiempoTeoricoClase(k), ...
                    met(a).errorTiempoClase(k), ...
                    logical(met(a).dentroICClase(k)), ...
                    met(a).throughputClase(k), ...
                    met(a).throughputTeoricoClase(k), ...
                    met(a).retardoNormalizadoClase(k), ...
                    tipo}; %#ok<AGROW>

            end
        end

        tablaValidacion.Data = cell2table(filasV, 'VariableNames', ...
            {'Algoritmo','Clase','Solicitudes','E[T] sim (s)','IC95 (s)', ...
            'E[T] teo (s)','Error (%)','Teo. dentro IC', ...
            'Throughput sim (Mbps)','Throughput teo (Mbps)', ...
            'Retardo normalizado','Formula'});

    end

    function barrido()

        try
            cfgBase = leerConfiguracion();
            algs = algoritmosSeleccionados();
        catch err
            uialert(fig, err.message, 'Parametros no validos');
            return;
        end

        dlg = uiprogressdlg(fig, 'Title', 'Barrido de carga', ...
            'Message', 'Simulando...');

        try
            ejecutarBarrido(cfgBase, algs, dlg);
        catch err
            uialert(fig, err.message, 'Error en el barrido');
        end

        close(dlg);

    end

    function ejecutarBarrido(cfgBase, algs, dlg)

        rhos = 0.1:0.1:0.9;
        rhosTeo = 0.02:0.01:0.95;

        colores = lines(4);

        cla(ejeBarrido);
        cla(ejeBarridoClase);
        hold(ejeBarrido, 'on');
        hold(ejeBarridoClase, 'on');

        total = numel(algs)*numel(rhos);
        paso = 0;

        for a = 1:numel(algs)

            color = colores(strcmp(nombresAlg, algs{a}), :);

            simT = nan(size(rhos));
            icT = nan(size(rhos));
            simAlejada = nan(size(rhos));

            for i = 1:numel(rhos)

                paso = paso + 1;
                dlg.Value = paso/total;
                dlg.Message = sprintf('%s, rho = %.1f', algs{a}, rhos(i));
                drawnow;

                cfg = configuracionConCarga(cfgBase, rhos(i));
                cfg.algoritmo = algs{a};

                rng(cfg.semilla);
                red = escenarioRed(cfg);
                usr = usuarios(cfg, red);
                tr = trafico(cfg, usr);
                s = modeloMG1(cfg, usr, tr, @planificador);
                m = metricas(cfg, usr, tr, s);

                simT(i) = m.tiempoMedio;
                icT(i) = m.icTiempoMedio;
                simAlejada(i) = m.throughputClase(end);

            end

            teoT = nan(size(rhosTeo));
            teoAlejada = nan(size(rhosTeo));

            for i = 1:numel(rhosTeo)
                cfg = configuracionConCarga(cfgBase, rhosTeo(i));
                teo = modeloTeorico(cfg, algs{a});
                teoT(i) = teo.tiempoMedio;
                teoAlejada(i) = teo.throughputClase(end);
            end

            plot(ejeBarrido, rhosTeo, teoT, '-', 'Color', color, ...
                'LineWidth', 1.5, 'DisplayName', [algs{a} ' teoria']);
            errorbar(ejeBarrido, rhos, simT, icT, 'o', 'Color', color, ...
                'MarkerFaceColor', color, 'DisplayName', [algs{a} ' simulacion']);

            plot(ejeBarridoClase, rhosTeo, teoAlejada, '-', 'Color', color, ...
                'LineWidth', 1.5, 'DisplayName', [algs{a} ' teoria']);
            plot(ejeBarridoClase, rhos, simAlejada, 'o', 'Color', color, ...
                'MarkerFaceColor', color, 'DisplayName', [algs{a} ' simulacion']);

        end

        hold(ejeBarrido, 'off');
        hold(ejeBarridoClase, 'off');

        set(ejeBarrido, 'YScale', 'log');
        grid(ejeBarrido, 'on');
        xlabel(ejeBarrido, 'Carga \rho');
        ylabel(ejeBarrido, 'E[T] (s)');
        title(ejeBarrido, sprintf('Tiempo medio de descarga (%s, %s)', ...
            cfgBase.tecnologia, cfgBase.distribucion));
        legend(ejeBarrido, 'Location', 'northwest');

        grid(ejeBarridoClase, 'on');
        xlabel(ejeBarridoClase, 'Carga \rho');
        ylabel(ejeBarridoClase, 'Throughput (Mbps)');
        title(ejeBarridoClase, sprintf('Throughput de la clase %s', ...
            cfgBase.clases{end}));
        legend(ejeBarridoClase, 'Location', 'northeast');

        pestanas.SelectedTab = tabBarrido;

    end

    function cfg = configuracionConCarga(cfgBase, rho)
        % Copia de cfgBase con la carga rho (recalcula lambda).
        cfg = configuracion( ...
            'tecnologia', cfgBase.tecnologia, ...
            'capacidad', cfgBase.capacidad, ...
            'distribucion', cfgBase.distribucion, ...
            'tamanoMin', cfgBase.tamanoMin, ...
            'tamanoMax', cfgBase.tamanoMax, ...
            'cv2', cfgBase.cv2, ...
            'numSolicitudes', cfgBase.numSolicitudes, ...
            'semilla', cfgBase.semilla, ...
            'pesosDPS', cfgBase.pesosDPS, ...
            'rho', rho);
    end

    function lanzarExperimentos()
        dlg = uiprogressdlg(fig, 'Title', 'Experimentos', ...
            'Message', ['Ejecutando experimentos.m (puede tardar unos ', ...
            'minutos). Las figuras se guardan en ./resultados'], ...
            'Indeterminate', 'on');
        try
            experimentos(efN.Value);
        catch err
            close(dlg);
            uialert(fig, err.message, 'Error en los experimentos');
            return;
        end
        close(dlg);
    end

    function cambiarTecnologia()
        c = configuracion('tecnologia', ddTecnologia.Value);
        for kk = 1:3
            efCapacidad(kk).Value = c.capacidad(kk);
        end
    end

    function sliderRhoCambiado()
        efRho.Value = round(slRho.Value, 2);
    end

    function campoRhoCambiado()
        slRho.Value = min(max(efRho.Value, 0.05), 0.95);
    end

    function cambiarModo()
        porRho = strcmp(ddModo.Value, 'Carga rho');
        slRho.Enable = onOff(porRho);
        efRho.Enable = onOff(porRho);
        efLambda.Enable = onOff(~porRho);
    end

    function cambiarDistribucion()
        efCv2.Enable = onOff(strcmp(ddDistribucion.Value, 'hiperexponencial'));
    end

end

%% ========================================================================
%  FUNCIONES AUXILIARES DE MAQUETACION
%  ========================================================================

function etiqueta(g, fila, texto)
l = uilabel(g, 'Text', texto);
l.Layout.Row = fila;
l.Layout.Column = 1;
end

function colocar(control, fila, columnas)
control.Layout.Row = fila;
control.Layout.Column = columnas;
end

function valor = onOff(condicion)
if condicion
    valor = 'on';
else
    valor = 'off';
end
end
