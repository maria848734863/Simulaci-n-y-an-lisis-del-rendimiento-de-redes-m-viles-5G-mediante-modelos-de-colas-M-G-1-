
function fracciones = planificador(cfg, usr, activos, restante)

%% 1. NUMERO DE USUARIOS ACTIVOS

n = numel(activos);

% Inicialmente ningun usuario recibe recursos
fracciones = zeros(n,1);

if n == 0
    return;
end

%% 2. SELECCION DEL ALGORITMO

switch upper(cfg.algoritmo)

    %% FIFO - First In First Out

    case 'FIFO'

        % Todos los recursos al primer usuario
        fracciones(1) = 1;

        %% PS - Processor Sharing

    case 'PS'

        % Reparto equitativo de los recursos
        fracciones = ones(n,1)/n;

        %% SRPT - Shortest Remaining Processing Time

    case 'SRPT'

        % Usuario con menor tiempo de servicio restante
        [~, indice] = min(restante);

        % Todos los recursos al usuario seleccionado
        fracciones(indice) = 1;

        %% DPS - Discriminatory Processor Sharing

    case 'DPS'

        % Clases de los usuarios activos
        clasesActivas = usr.clase(activos);

        % Pesos definidos en configuracion.m
        pesos = cfg.pesosDPS(:);

        % Peso correspondiente a cada usuario
        pesosActivos = pesos(clasesActivas);

        % Reparto proporcional a los pesos
        fracciones = pesosActivos/sum(pesosActivos);

    otherwise

        error('Algoritmo de planificacion no valido');

end

end
