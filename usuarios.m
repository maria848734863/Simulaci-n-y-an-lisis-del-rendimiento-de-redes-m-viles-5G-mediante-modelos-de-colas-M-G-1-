
function usr = usuarios(cfg, red)

%% 1. NUMERO DE SOLICITUDES

N = cfg.numSolicitudes;

usr.id = (1:N)';

%% 2. ASIGNACION ALEATORIA DE CLASES

u = rand(N,1);

probAcumulada = cumsum(red.probClases);

usr.clase = ones(N,1);

for k = 1:red.numClases-1

    usr.clase = usr.clase + ...
        (u >= probAcumulada(k));

end

%% 3. POSICION DE LOS USUARIOS

limites = red.limites(:);

rMin = limites(usr.clase);
rMax = limites(usr.clase + 1);

% Distancia aleatoria uniforme en superficie
usr.distancia = sqrt(rMin.^2 + ...
    rand(N,1).*(rMax.^2 - rMin.^2));

% Angulo aleatorio
angulo = 2*pi*rand(N,1);

% Coordenadas cartesianas
usr.x = red.estacionBase(1) + ...
    usr.distancia.*cos(angulo);

usr.y = red.estacionBase(2) + ...
    usr.distancia.*sin(angulo);

%% 4. CAPACIDAD DE TRANSMISION

capacidades = red.capacidad(:);

usr.capacidad = capacidades(usr.clase);

end
