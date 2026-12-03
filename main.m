
clc;
clear;
close all;

%% 1. CONFIGURACION INICIAL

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
fprintf('Numero de solicitudes: %d\n', cfg.numSolicitudes);
fprintf('Numero de clases: %d\n', cfg.numClases);
fprintf('Carga configurada: %.2f %%\n', cfg.rho*100);
fprintf('Tasa de llegada: %.4f solicitudes/s\n', cfg.lambda);

%% 6. ALGORITMOS DE PLANIFICACION

algoritmos = {'FIFO','PS','SRPT','DPS'};

%% 7. EJECUCION DE LAS SIMULACIONES

for k = 1:numel(algoritmos)

    cfg.algoritmo = algoritmos{k};

    fprintf('\nSimulando algoritmo %s...\n', cfg.algoritmo);

    % Simulacion del modelo M/G/1
    sim(k) = modeloMG1(cfg, usr, tr, @planificador);

    % Calculo de metricas
    met(k) = metricas(cfg, usr, tr, sim(k));

    fprintf('Simulacion completada.\n');

end

%% 8. TABLA COMPARATIVA GLOBAL

tablaGlobal = table( ...
    algoritmos(:), ...
    [met.tiempoMedio]', ...
    [met.tiempoMaximo]', ...
    [met.throughputGlobal]', ...
    [met.utilizacion]'*100, ...
    [met.usuariosMedios]', ...
    'VariableNames', ...
    {'Algoritmo', ...
     'TiempoMedio_s', ...
     'TiempoMaximo_s', ...
     'Throughput_Mbps', ...
     'Utilizacion_pct', ...
     'UsuariosMedios'});

fprintf('\n========================================\n');
fprintf(' RESULTADOS GLOBALES\n');
fprintf('========================================\n\n');

disp(tablaGlobal);

%% 9. RESULTADOS POR CLASE

for k = 1:numel(algoritmos)

    fprintf('\nRESULTADOS POR CLASE - %s\n', algoritmos{k});

    disp(met(k).tablaClases);

end

%% 10. VALIDACION TEORICA DEL MODELO PS

indicePS = find(strcmp(algoritmos,'PS'));

% Tiempo medio teorico por clase
tiempoTeorico = cfg.servicioMedio(:)/(1-cfg.rho);

% Throughput teorico por clase
throughputTeorico = cfg.capacidad(:)*(1-cfg.rho);

% Resultados obtenidos mediante simulacion
tiempoSimulado = met(indicePS).tiempoMedioClase;

throughputSimulado = met(indicePS).throughputClase;

% Error relativo porcentual
errorTiempo = 100*abs(tiempoSimulado-tiempoTeorico) ...
    ./tiempoTeorico;

errorThroughput = 100*abs(throughputSimulado-throughputTeorico) ...
    ./throughputTeorico;

tablaValidacion = table( ...
    cfg.clases(:), ...
    tiempoTeorico, ...
    tiempoSimulado, ...
    errorTiempo, ...
    throughputTeorico, ...
    throughputSimulado, ...
    errorThroughput, ...
    'VariableNames', ...
    {'Clase', ...
     'TiempoTeorico_s', ...
     'TiempoSimulado_s', ...
     'ErrorTiempo_pct', ...
     'ThroughputTeorico_Mbps', ...
     'ThroughputSimulado_Mbps', ...
     'ErrorThroughput_pct'});

fprintf('\n========================================\n');
fprintf(' VALIDACION TEORICA - MODELO PS\n');
fprintf('========================================\n\n');

disp(tablaValidacion);

%% 11. VISUALIZACION DE RESULTADOS

visualizacion(cfg, red, usr, met);

fprintf('\nSIMULACION FINALIZADA CORRECTAMENTE.\n');
