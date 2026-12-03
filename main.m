
clc;
clear;
close all;

%% 1. CONFIGURACION INICIAL

% Los parametros se pueden cambiar aqui, p. ej.:
%   cfg = configuracion('tecnologia','4G','rho',0.9);
%   cfg = configuracion('distribucion','exponencial');
cfg = configuracion();

% Semilla para reproducir los resultados
rng(cfg.semilla);

%% 2. GENERACION DEL ESCENARIO DE RED

red = escenarioRed(cfg);

%% 3. GENERACION DE USUARIOS

usr = usuarios(cfg, red);

%% 4. GENERACION DE TRAFICO

tr = trafico(cfg, usr);

%% 5. INFORMACION DE LA SIMULACION

fprintf('\n========================================\n');
fprintf(' SIMULADOR DE REDES MOVILES M/G/1\n');
fprintf('========================================\n');

fprintf('Tecnologia: %s\n', cfg.tecnologia);
fprintf('Capacidades por clase: %s Mbps\n', mat2str(cfg.capacidad));
fprintf('Distribucion de tamanos: %s (media %.1f MB)\n', ...
    cfg.distribucion, cfg.tamanoMedio);
fprintf('Numero de solicitudes: %d\n', cfg.numSolicitudes);
fprintf('Numero de clases: %d\n', cfg.numClases);
fprintf('Carga configurada: %.2f %%\n', cfg.rho*100);
fprintf('Tasa de llegada: %.4f solicitudes/s\n', cfg.lambda);
fprintf('Tasa maxima admisible: %.4f solicitudes/s\n', cfg.lambdaMax);

%% 6. ALGORITMOS DE PLANIFICACION

algoritmos = {'FIFO','PS','SRPT','DPS'};

%% 7. EJECUCION DE LAS SIMULACIONES

% Todos los algoritmos se simulan con las mismas llegadas y tamanos
% (numeros aleatorios comunes), lo que hace la comparacion mas precisa.

for k = 1:numel(algoritmos)

    cfg.algoritmo = algoritmos{k};

    fprintf('\nSimulando algoritmo %s...\n', cfg.algoritmo);

    % Simulacion del modelo M/G/1
    sim(k) = modeloMG1(cfg, usr, tr, @planificador); %#ok<SAGROW>

    % Calculo de metricas (incluye la comparacion teorica)
    met(k) = metricas(cfg, usr, tr, sim(k)); %#ok<SAGROW>

    fprintf('Simulacion completada.\n');

end

%% 8. TABLA COMPARATIVA GLOBAL

tablaGlobal = table( ...
    algoritmos(:), ...
    [met.tiempoMedio]', ...
    [met.icTiempoMedio]', ...
    [met.tiempoTeorico]', ...
    [met.tiempoMaximo]', ...
    [met.throughputGlobal]', ...
    [met.utilizacion]'*100, ...
    [met.usuariosMedios]', ...
    [met.indiceJain]', ...
    'VariableNames', ...
    {'Algoritmo', ...
     'TiempoMedio_s', ...
     'IC95_s', ...
     'TiempoTeorico_s', ...
     'TiempoMaximo_s', ...
     'Throughput_Mbps', ...
     'Utilizacion_pct', ...
     'UsuariosMedios', ...
     'IndiceJain'});

fprintf('\n========================================\n');
fprintf(' RESULTADOS GLOBALES\n');
fprintf('========================================\n\n');

disp(tablaGlobal);

%% 9. RESULTADOS POR CLASE

for k = 1:numel(algoritmos)

    fprintf('\nRESULTADOS POR CLASE - %s\n', algoritmos{k});

    disp(met(k).tablaClases);

end

%% 10. VALIDACION TEORICA DE TODOS LOS ALGORITMOS

filas = {};

for k = 1:numel(algoritmos)

    for c = 1:cfg.numClases

        if met(k).teoricoExacto
            tipo = 'exacta';
        else
            tipo = 'aproximada';
        end

        filas(end+1,:) = { ...
            algoritmos{k}, ...
            cfg.clases{c}, ...
            met(k).tiempoTeoricoClase(c), ...
            met(k).tiempoMedioClase(c), ...
            met(k).icTiempoClase(c), ...
            met(k).errorTiempoClase(c), ...
            met(k).dentroICClase(c), ...
            tipo}; %#ok<SAGROW>

    end

end

tablaValidacion = cell2table(filas, 'VariableNames', ...
    {'Algoritmo', ...
     'Clase', ...
     'TiempoTeorico_s', ...
     'TiempoSimulado_s', ...
     'IC95_s', ...
     'Error_pct', ...
     'TeoricoDentroIC', ...
     'Formula'});

fprintf('\n========================================\n');
fprintf(' VALIDACION TEORICA (FIFO, PS, SRPT, DPS)\n');
fprintf('========================================\n\n');

disp(tablaValidacion);

fprintf(['Nota: la formula de DPS es exacta para tamanos exponenciales; ', ...
    'con otras distribuciones es una aproximacion.\n']);

%% 11. VISUALIZACION DE RESULTADOS

visualizacion(cfg, red, usr, met, sim);

fprintf('\nSIMULACION FINALIZADA CORRECTAMENTE.\n');
fprintf('Para los barridos de carga y tecnologia ejecute: experimentos\n');
fprintf('Para la interfaz grafica ejecute: interfaz\n');
