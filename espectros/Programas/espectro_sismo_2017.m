%graficasr registro de aceleración
%calcular espectro de desplazamiento relativo
%velocidad relativa
%aceleración total
%pseudoaceleración y pseudovelocidad

%% ========================================================================
%  REGISTRO DE VELOCIDAD Y ESPECTROS DE RESPUESTA SÍSMICA (zeta = 5%)
%  Estación: SCT2 (Componente Vertical) - Sismo del 19 de septiembre de 2017
%  Método exacto por tramos lineales (Nigam-Jennings / Exponencial Matricial)
% =========================================================================
clear; close all; clc;

%% 1. Lectura del registro y obtención de la velocidad del terreno
station = readstationBMSF_beta('SCT21709.191');

acc = double(station.channel(2).acc(:));   % Aceleración vertical (cm/s^2)
dt  = 0.01;                                % Paso de muestreo real (s) -> 100 Hz
fs  = 1 / dt;
N   = numel(acc);
timeVector = (0:N-1)' * dt;                % Vector de tiempo (s)

% Corrección de línea base y filtro Butterworth pasa-altas acausal (fc = 0.05 Hz)
acc_corr = detrend(acc, 1);
fc = 0.05;
Wn = fc / (fs / 2);
[z, p, k] = butter(2, Wn, 'high');
[sos, g]  = zp2sos(z, p, k);
acc_corr  = filtfilt(sos, g, acc_corr);

% Integración numérica para el registro de velocidad del terreno (cm/s)
vel = cumtrapz(timeVector, acc_corr);
vel = detrend(vel, 1);

%% 2. Cálculo de los 5 Espectros de Respuesta (Nigam-Jennings exacto)
zeta = 0.05;                               % Amortiguamiento crítico (5%)
T    = (0:0.01:5.0)';                      % Periodos estructurales de 0 a 5 s
nT   = numel(T);

Sd  = zeros(nT, 1);                        % 1. Desplazamiento relativo (cm)
Sv  = zeros(nT, 1);                        % 2. Velocidad relativa (cm/s)
PSv = zeros(nT, 1);                        % 3. Pseudovelocidad (cm/s)
Sa  = zeros(nT, 1);                        % 4. Aceleración total (cm/s^2)
PSa = zeros(nT, 1);                        % 5. Pseudoaceleración (cm/s^2)

% Condición límite en T = 0 s (oscilador infinitamente rígido)
PGA    = max(abs(acc_corr));
Sd(1)  = 0;
Sv(1)  = 0;
PSv(1) = 0;
Sa(1)  = PGA;
PSa(1) = PGA;

% Excitación efectiva por unidad de masa: f(t) = -u_g''(t)
f = -acc_corr;

for j = 2:nT
    Tn = T(j);
    wn = 2 * pi / Tn;

    % Matriz de transición exacta para excitación lineal entre muestras
    M = expm([0,       1,        0, 0; ...
             -wn^2, -2*zeta*wn,  1, 0; ...
              0,       0,        0, 1; ...
              0,       0,        0, 0] * dt);

    A11 = M(1,1);              A12 = M(1,2);
    A21 = M(2,1);              A22 = M(2,2);
    B11 = M(1,3) - M(1,4)/dt;  B12 = M(1,4)/dt;
    B21 = M(2,3) - M(2,4)/dt;  B22 = M(2,4)/dt;

    u_i    = 0;
    v_i    = 0;
    max_u  = 0;
    max_v  = 0;
    max_at = 0;

    for i = 1:N-1
        u_next = A11*u_i + A12*v_i + B11*f(i) + B12*f(i+1);
        v_next = A21*u_i + A22*v_i + B21*f(i) + B22*f(i+1);

        % Aceleración total exacta por equilibrio dinámico: u'' + u_g'' = -2*zeta*wn*u' - wn^2*u
        at_next = -2*zeta*wn*v_next - (wn^2)*u_next;

        if abs(u_next)  > max_u,  max_u  = abs(u_next);  end
        if abs(v_next)  > max_v,  max_v  = abs(v_next);  end
        if abs(at_next) > max_at, max_at = abs(at_next); end

        u_i = u_next;
        v_i = v_next;
    end

    Sd(j)  = max_u;
    Sv(j)  = max_v;
    PSv(j) = wn * Sd(j);
    Sa(j)  = max_at;
    PSa(j) = (wn^2) * Sd(j);
end

%% 3. Generación de las 6 gráficas por separado (con nombre, títulos y colores distintos)
datosGraficas = {
    % {VectorX, VectorY, NombreVentana, TituloGrafico, EjeX, EjeY, ColorRGB, NombreIndividual}
    timeVector, vel, ...
        '1. Registro de Velocidad Vertical', ...
        'Registro de velocidad vertical del terreno (SCT2) - Sismo 19/09/2017', ...
        'Tiempo (s)', 'Velocidad del suelo v_g (cm/s)', ...
        [0.00, 0.35, 0.70], '01_Registro_Velocidad_SCT2';

    T, Sd, ...
        '2. Espectro de Desplazamiento Relativo (Sd)', ...
        sprintf('Espectro de Desplazamiento Relativo S_d (\\zeta = %.0f%%) - SCT2 Vertical (19/09/2017)', zeta*100), ...
        'Periodo estructural T (s)', 'Desplazamiento relativo S_d (cm)', ...
        [0.00, 0.55, 0.40], '02_Espectro_Desplazamiento_Relativo_Sd';

    T, Sv, ...
        '3. Espectro de Velocidad Relativa (Sv)', ...
        sprintf('Espectro de Velocidad Relativa S_v (\\zeta = %.0f%%) - SCT2 Vertical (19/09/2017)', zeta*100), ...
        'Periodo estructural T (s)', 'Velocidad relativa S_v (cm/s)', ...
        [0.85, 0.37, 0.01], '03_Espectro_Velocidad_Relativa_Sv';

    T, PSv, ...
        '4. Espectro de Pseudovelocidad (PSv)', ...
        sprintf('Espectro de Pseudovelocidad PS_v (\\zeta = %.0f%%) - SCT2 Vertical (19/09/2017)', zeta*100), ...
        'Periodo estructural T (s)', 'Pseudovelocidad PS_v (cm/s)', ...
        [0.46, 0.25, 0.65], '04_Espectro_Pseudovelocidad_PSv';

    T, Sa, ...
        '5. Espectro de Aceleración Total (Sa)', ...
        sprintf('Espectro de Aceleración Total S_a (\\zeta = %.0f%%) - SCT2 Vertical (19/09/2017)', zeta*100), ...
        'Periodo estructural T (s)', 'Aceleración total S_a (cm/s^2)', ...
        [0.80, 0.12, 0.18], '05_Espectro_Aceleracion_Total_Sa';

    T, PSa, ...
        '6. Espectro de Pseudoaceleración (PSa)', ...
        sprintf('Espectro de Pseudoaceleración PS_a (\\zeta = %.0f%%) - SCT2 Vertical (19/09/2017)', zeta*100), ...
        'Periodo estructural T (s)', 'Pseudoaceleración PS_a (cm/s^2)', ...
        [0.72, 0.48, 0.00], '06_Espectro_Pseudoaceleracion_PSa'
};

nFigs = size(datosGraficas, 1);
figs  = gobjects(nFigs, 1);

for k = 1:nFigs
    xData     = datosGraficas{k, 1};
    yData     = datosGraficas{k, 2};
    nomFig    = datosGraficas{k, 3};
    titGraf   = datosGraficas{k, 4};
    etiqX     = datosGraficas{k, 5};
    etiqY     = datosGraficas{k, 6};
    colorLin  = datosGraficas{k, 7};

    figs(k) = figure('Name', nomFig, ...
                     'NumberTitle', 'off', ...
                     'Color', 'w', ...
                     'Units', 'centimeters', ...
                     'Position', [2 + 0.8*k, 2 + 0.5*k, 24, 15]);

    lw = 1.4;
    if k == 1, lw = 0.8; end               % Trazo más fino para la serie de tiempo

    plot(xData, yData, 'Color', colorLin, 'LineWidth', lw);
    xlim([xData(1), xData(end)]);
    xlabel(etiqX, 'FontSize', 11, 'FontWeight', 'bold');
    ylabel(etiqY, 'FontSize', 11, 'FontWeight', 'bold');
    title(titGraf, 'FontSize', 12, 'FontWeight', 'bold');
    grid on;
    grid minor;
    box on;
    set(gca, 'FontSize', 10, 'LineWidth', 0.9);
end

%% 4. Exportación vectorial de máxima calidad en UN SOLO documento PDF
archivoPDF_unico = 'Espectros_Vertical_SCT2_19Sep2017.pdf';

if isfile(archivoPDF_unico)
    delete(archivoPDF_unico);
end

for k = 1:nFigs
    set(figs(k), 'Renderer', 'painters', ...
                 'PaperUnits', 'centimeters', ...
                 'PaperSize', [24, 15], ...
                 'PaperPosition', [0, 0, 24, 15]);

    % Une cada figura separada como una página vectorial independiente en el mismo PDF
    exportgraphics(figs(k), archivoPDF_unico, ...
                   'ContentType', 'vector', ...
                   'BackgroundColor', 'white', ...
                   'Append', k > 1);
end

fprintf('PDF multipágina generado en máxima calidad vectorial: %s\n', archivoPDF_unico);

% Opcional: si también deseas archivos PDF individuales usando print -dpdf
guardarIndividualesConPrint = false;
if guardarIndividualesConPrint
    for k = 1:nFigs
        print(figs(k), datosGraficas{k, 8}, '-dpdf', '-vector');
    end
end