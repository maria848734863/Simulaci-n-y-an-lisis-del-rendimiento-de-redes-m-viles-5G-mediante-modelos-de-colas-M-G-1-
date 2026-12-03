function teo = modeloTeorico(cfg, algoritmo)
%MODELOTEORICO Resultados analiticos de la cola M/G/1 multiclase.
%
%   teo = modeloTeorico(cfg, algoritmo) devuelve el tiempo medio de
%   descarga teorico de cada clase para el algoritmo indicado
%   ('FIFO', 'PS', 'SRPT' o 'DPS'). Si no se indica algoritmo se usa
%   cfg.algoritmo.
%
%   Notacion: clase k con tasa de llegada lambda_k y tiempo de servicio
%   S_k = 8 X / C_k (X = tamano del archivo en MB, C_k en Mbps).
%   rho = sum_k lambda_k E[S_k].
%
%   FIFO  Pollaczek-Khinchin:  E[T_k] = E[S_k] + sum_j lambda_j E[S_j^2] / (2(1-rho))
%   PS    Insensibilidad:      E[T_k] = E[S_k] / (1-rho)
%   SRPT  Schrage-Miller:      E[T(x)] = (lambda m2(x) + lambda x^2 (1-F(x))) / (2(1-rho(x))^2)
%                                       + int_0^x dt / (1-rho(t)),
%         con rho(x) = lambda int_0^x t dF(t) y m2(x) = int_0^x t^2 dF(t);
%         E[T_k] = int E[T(x)] dF_k(x).
%   DPS   Fayolle-Mitrani-Iasnogorodski: sistema lineal exacto cuando
%         los tiempos de servicio son exponenciales; para otras
%         distribuciones se usa como aproximacion (teo.exacto = false).
%
%   Campos devueltos:
%       tiempoMedioClase   E[T_k] (s)
%       tiempoMedio        E[T] global (s)
%       throughputClase    8 E[X] / E[T_k] (Mbps)
%       usuariosMedios     E[N] = lambda E[T] (ley de Little)
%       exacto             true si la formula es exacta para cfg

if nargin < 2 || isempty(algoritmo)
    algoritmo = cfg.algoritmo;
end

K = cfg.numClases;

lambdaK = cfg.lambdaClases(:);
ES = cfg.servicioMedio(:);
ES2 = cfg.servicioMomento2(:);
rho = cfg.rho;

teo.algoritmo = upper(algoritmo);
teo.exacto = true;
teo.estable = rho < 1;

if ~teo.estable

    teo.tiempoMedioClase = inf(K,1);

else

    switch upper(algoritmo)

        case 'FIFO'

            % Espera media en cola (Pollaczek-Khinchin)
            espera = sum(lambdaK .* ES2) / (2*(1 - rho));

            teo.tiempoMedioClase = ES + espera;

        case 'PS'

            teo.tiempoMedioClase = ES / (1 - rho);

        case 'DPS'

            g = cfg.pesosDPS(:);
            mu = 1 ./ ES;

            A = eye(K);
            b = 1 ./ mu;

            for k = 1:K
                for j = 1:K

                    d = mu(j)*g(j) + mu(k)*g(k);

                    A(k,k) = A(k,k) - lambdaK(j)*g(j)/d;
                    A(k,j) = A(k,j) - lambdaK(j)*g(j)/d;

                end
            end

            teo.tiempoMedioClase = A \ b;

            % Exacto con servicio exponencial, o con pesos iguales
            % (en ese caso DPS coincide con PS)
            teo.exacto = strcmpi(cfg.distribucion, 'exponencial') || ...
                all(g == g(1));

        case 'SRPT'

            teo.tiempoMedioClase = srpt(cfg);

        otherwise

            error('Algoritmo de planificacion no valido');

    end

end

%% METRICAS DERIVADAS

p = cfg.probClases(:);

teo.tiempoMedio = sum(p .* teo.tiempoMedioClase);

teo.throughputClase = 8*cfg.tamanoMedio ./ teo.tiempoMedioClase;

teo.usuariosMedios = cfg.lambda * teo.tiempoMedio;

teo.usuariosClase = lambdaK .* teo.tiempoMedioClase;

end

%% ========================================================================
%  FUNCIONES LOCALES
%  ========================================================================

function T = srpt(cfg)
% Tiempo medio por clase con SRPT (formula de Schrage y Miller),
% integrada numericamente sobre una malla logaritmica.

K = cfg.numClases;
C = cfg.capacidad(:);
p = cfg.probClases(:);
lambda = cfg.lambda;

% Limites de la malla de tiempos de servicio
sMin = 1e-5 * min(cfg.servicioMedio);

if strcmpi(cfg.distribucion, 'uniforme')
    sMax = 8*cfg.tamanoMax / min(C);
else
    comp = componentesTamano(cfg);
    sMax = 30 * 8*max(comp.media) / min(C);
end

x = logspace(log10(sMin), log10(sMax), 20000)';

% Se incluyen los extremos de las uniformes para no perder saltos
if strcmpi(cfg.distribucion, 'uniforme')
    x = [x; 8*cfg.tamanoMin./C; 8*cfg.tamanoMax./C];
end

x = unique([0; x]);

% Distribucion global del tiempo de servicio (mezcla de clases)
Fclase = zeros(numel(x), K);
F = zeros(size(x));
M1 = zeros(size(x));
M2 = zeros(size(x));

for k = 1:K

    [Fk, M1k, M2k] = parcialesServicio(cfg, x, C(k));

    Fclase(:,k) = Fk;

    F = F + p(k)*Fk;
    M1 = M1 + p(k)*M1k;
    M2 = M2 + p(k)*M2k;

end

% Carga debida a trabajos de tamano <= x
rhoX = lambda * M1;

% Tiempo de respuesta medio de un trabajo de tamano x
acumulado = cumtrapz(x, 1./(1 - rhoX));

Tx = (lambda*M2 + lambda*x.^2.*(1 - F)) ./ (2*(1 - rhoX).^2) + acumulado;

% Media por clase: integral de Stieltjes de T(x) respecto a F_k
Tmedio = (Tx(1:end-1) + Tx(2:end))/2;

T = zeros(K,1);

for k = 1:K
    T(k) = sum(Tmedio .* diff(Fclase(:,k)));
end

end

function [F, M1, M2] = parcialesServicio(cfg, s, Ck)
% Funcion de distribucion y momentos parciales del tiempo de servicio
% S = 8 X / Ck evaluados en s: F(s), int_0^s t dF(t), int_0^s t^2 dF(t).

escala = 8/Ck;

[F, M1x, M2x] = parcialesTamano(cfg, s/escala);

M1 = escala * M1x;
M2 = escala^2 * M2x;

end

function [F, M1, M2] = parcialesTamano(cfg, x)
% Funcion de distribucion y momentos parciales del tamano X (MB).

F = zeros(size(x));
M1 = zeros(size(x));
M2 = zeros(size(x));

if strcmpi(cfg.distribucion, 'uniforme')

    a = cfg.tamanoMin;
    b = cfg.tamanoMax;

    z = min(max(x, a), b);

    F = (z - a)/(b - a);
    M1 = (z.^2 - a^2)/(2*(b - a));
    M2 = (z.^3 - a^3)/(3*(b - a));

    return;

end

comp = componentesTamano(cfg);

for i = 1:numel(comp.peso)

    w = comp.peso(i);
    m = comp.media(i);

    e = exp(-x/m);

    F = F + w*(1 - e);
    M1 = M1 + w*(m - (x + m).*e);
    M2 = M2 + w*(2*m^2 - (x.^2 + 2*m*x + 2*m^2).*e);

end

end

function comp = componentesTamano(cfg)
% Componentes exponenciales de la distribucion del tamano.

switch lower(cfg.distribucion)

    case 'exponencial'

        comp.peso = 1;
        comp.media = cfg.tamanoMedio;

    case 'hiperexponencial'

        p1 = 0.5*(1 + sqrt((cfg.cv2 - 1)/(cfg.cv2 + 1)));
        p2 = 1 - p1;

        comp.peso = [p1, p2];
        comp.media = cfg.tamanoMedio ./ (2*[p1, p2]);

    otherwise

        % Uniforme: no tiene componentes exponenciales
        comp.peso = 1;
        comp.media = cfg.tamanoMax;

end

end
