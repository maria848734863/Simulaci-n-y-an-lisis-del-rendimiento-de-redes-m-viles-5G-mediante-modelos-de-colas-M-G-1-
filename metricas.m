
function met = metricas(cfg, usr, tr, sim)

%% 1. INFORMACION GENERAL

met.tecnologia = cfg.tecnologia;
met.algoritmo = sim.algoritmo;

met.numSolicitudes = numel(sim.tiempoDescarga);

%% 2. TIEMPOS DE DESCARGA

met.tiempoMedio = mean(sim.tiempoDescarga);

met.tiempoMaximo = max(sim.tiempoDescarga);

met.tiempoMinimo = min(sim.tiempoDescarga);

%% 3. RENDIMIENTO GLOBAL DE LA RED

met.throughputGlobal = ...
    sum(tr.tamanoMbit)/sim.tiempoTotal;

%% 4. UTILIZACION DE LA RED

met.utilizacion = ...
    sum(tr.servicio)/sim.tiempoTotal;

%% 5. CARGA DE TRAFICO GENERADA

met.cargaReal = ...
    sum(tr.servicio)/tr.llegada(end);

%% 6. NUMERO MEDIO DE USUARIOS ACTIVOS

met.usuariosMedios = ...
    sum(sim.tiempoDescarga)/sim.tiempoTotal;

%% 7. METRICAS POR CLASE

K = cfg.numClases;

met.numUsuariosClase = zeros(K,1);
met.tiempoMedioClase = nan(K,1);
met.throughputClase = nan(K,1);

for k = 1:K

    indices = usr.clase == k;

    met.numUsuariosClase(k) = sum(indices);

    if any(indices)

        met.tiempoMedioClase(k) = ...
            mean(sim.tiempoDescarga(indices));

        met.throughputClase(k) = ...
            mean(tr.tamanoMbit(indices)) / ...
            met.tiempoMedioClase(k);

    end

end

%% 8. TABLA DE RESULTADOS POR CLASE

met.tablaClases = table( ...
    cfg.clases(:), ...
    met.numUsuariosClase, ...
    met.tiempoMedioClase, ...
    met.throughputClase, ...
    'VariableNames', ...
    {'Clase','Solicitudes','TiempoMedio_s', ...
    'Throughput_Mbps'});

end
