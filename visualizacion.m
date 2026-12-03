
function visualizacion(cfg, red, usr, met)

%% 1. PREPARACION DE LOS RESULTADOS

algoritmos = {met.algoritmo};

tiemposClase = [met.tiempoMedioClase];

throughputClase = [met.throughputClase];

tiemposGlobales = [met.tiempoMedio];

colores = lines(cfg.numClases);

%% 2. CREACION DE LA VENTANA

figure('Name','Simulador de redes moviles', ...
       'NumberTitle','off', ...
       'Color','w', ...
       'Position',[100 100 1200 750]);

%% 3. DISTRIBUCION DE USUARIOS

subplot(2,2,1);

hold on;

theta = linspace(0,2*pi,300);

% Representacion de las zonas de cobertura
for k = 2:length(red.limites)

    radio = red.limites(k);

    plot(red.estacionBase(1) + radio*cos(theta), ...
         red.estacionBase(2) + radio*sin(theta), ...
         'k--','LineWidth',1, ...
         'HandleVisibility','off');

end

% Mostrar una muestra de 300 solicitudes
Nmostrar = min(300,numel(usr.id));

for k = 1:cfg.numClases

    indices = usr.clase(1:Nmostrar) == k;

    x = usr.x(1:Nmostrar);
    y = usr.y(1:Nmostrar);

    scatter(x(indices),y(indices),25, ...
        colores(k,:),'filled', ...
        'DisplayName',cfg.clases{k});

end

% Estacion base
plot(red.estacionBase(1),red.estacionBase(2), ...
    'kp','MarkerSize',15, ...
    'MarkerFaceColor','k', ...
    'DisplayName','Estacion base');

axis equal;
grid on;

xlabel('Posicion X normalizada');
ylabel('Posicion Y normalizada');

title('Distribucion de usuarios');

legend('Location','best');

hold off;

%% 4. TIEMPO MEDIO DE DESCARGA POR CLASE

subplot(2,2,2);

bar(tiemposClase);

set(gca,'XTick',1:cfg.numClases, ...
        'XTickLabel',cfg.clases);

xlabel('Clase de usuario');
ylabel('Tiempo medio de descarga (s)');

title('Tiempo medio por clase');

legend(algoritmos,'Location','best');

grid on;

%% 5. THROUGHPUT POR CLASE

subplot(2,2,3);

bar(throughputClase);

set(gca,'XTick',1:cfg.numClases, ...
        'XTickLabel',cfg.clases);

xlabel('Clase de usuario');
ylabel('Throughput (Mbps)');

title('Rendimiento por clase');

legend(algoritmos,'Location','best');

grid on;

%% 6. TIEMPO MEDIO GLOBAL

subplot(2,2,4);

bar(tiemposGlobales);

set(gca,'XTick',1:numel(algoritmos), ...
        'XTickLabel',algoritmos);

xlabel('Algoritmo de planificacion');
ylabel('Tiempo medio de descarga (s)');

title('Comparacion global de algoritmos');

grid on;

%% 7. TITULO GENERAL

sgtitle(sprintf( ...
    'Red %s - Modelo M/G/1 multiclase - Carga %.0f%%', ...
    cfg.tecnologia,cfg.rho*100));

end
