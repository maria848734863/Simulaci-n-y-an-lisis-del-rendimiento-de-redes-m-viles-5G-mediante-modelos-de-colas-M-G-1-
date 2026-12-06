function t = tStudent975(gl)
%TSTUDENT975 Cuantil 0.975 de la t de Student con gl grados de libertad.
%
%   Se usa para los intervalos de confianza del 95 % sin necesidad de la
%   Statistics and Machine Learning Toolbox.

tabla = [12.706 4.303 3.182 2.776 2.571 2.447 2.365 2.306 2.262 ...
    2.228 2.201 2.179 2.160 2.145 2.131 2.120 2.110 2.101 2.093 ...
    2.086 2.080 2.074 2.069 2.064 2.060 2.056 2.052 2.048 2.045 2.042];

if gl < 1
    t = nan;
elseif gl <= numel(tabla)
    t = tabla(gl);
else
    t = 1.96;
end

end
