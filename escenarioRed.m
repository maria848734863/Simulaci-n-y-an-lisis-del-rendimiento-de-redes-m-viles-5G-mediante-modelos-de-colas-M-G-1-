
function red = escenarioRed(cfg)

%% 1. TECNOLOGIA DE LA RED

red.tecnologia = cfg.tecnologia;

%% 2. ESTACION BASE

% Posicion de la estacion base
red.estacionBase = [0, 0];

% Radio normalizado de la celula
red.radioCelula = 1;

%% 3. ZONAS DE COBERTURA

red.numClases = cfg.numClases;

red.clases = cfg.clases;

% Limites radiales de zonas de igual superficie
red.limites = red.radioCelula * ...
    sqrt((0:red.numClases)/red.numClases);

%% 4. CAPACIDAD DE TRANSMISION

% Velocidad disponible por clase (Mbps)
red.capacidad = cfg.capacidad;

%% 5. PROBABILIDAD DE CADA CLASE

red.probClases = cfg.probClases;

end
