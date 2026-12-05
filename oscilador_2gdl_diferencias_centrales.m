%% Dinámica Estructural - Método de Diferencias Centrales (2 GDL)
clear; clc; close all;

%% 1. Propiedades del sistema de 2 GDL (Ejemplo: edificio de cortante de 2 pisos)
m1 = 2000;  m2 = 1500;          % Masas [kg]
k1 = 8e5;   k2 = 5e5;           % Rigideces de entrepiso [N/m]

M = [m1,  0;
    0, m2];                   % Matriz de masas (2x2)

K = [k1 + k2, -k2;
    -k2,  k2];             % Matriz de rigidez (2x2)

%% 2. Revisión de frecuencias y estabilidad numérica
omega = sqrt(eig(K, M));        % Frecuencias circulares naturales [rad/s]
omega_max = max(omega);
T_min = 2 * pi / omega_max;     % Periodo natural más corto [s]
dt_crit = T_min / pi;           % Paso de tiempo crítico (2 / omega_max)

dt = 0.005;                     % Paso de integración DT [s]
t_final = 5.0;                  % Tiempo total de análisis [s]

fprintf('Periodo mínimo T_min = %.4f s\n', T_min);
fprintf('Paso crítico dt_crit = %.4f s | dt elegido = %.4f s\n', dt_crit, dt);

if dt >= dt_crit
    error('¡Inestable! Reduce dt por debajo de %.4f s.', dt_crit);
end

%% 3. Vector de tiempo y vector de cargas externas P(t)
t = 0 : dt : t_final;
N = length(t);

% Ejemplo de carga: Fuerza senoidal en el GDL 2, cero en el GDL 1
P = zeros(2, N);
P(1, :) = 0;
P(2, :) = 10000 * sin(8 * t);   % [N] (Cambia a zeros(2,N) si es vibración libre)

%% 4. Condiciones iniciales (en t = 0, que en MATLAB es la columna 1)
U = zeros(2, N);                % Historial de desplazamientos (2 x N)
U0  = [0.00; 0.00];             % Desplazamientos iniciales [m]
Ud0 = [0.00; 0.00];             % Velocidades iniciales [m/s]

U(:, 1) = U0;

% Aceleración inicial por equilibrio: M*Udd0 + K*U0 = P0
Udd0 = M \ (P(:, 1) - K * U0);  % Nota: M\x equivale a inv(M)*x pero es más preciso

% Desplazamiento ficticio previo U_{-1}
U_menos1 = U0 - dt * Ud0 + (dt^2 / 2) * Udd0;

%% 5. Algoritmo de Diferencias Centrales
% Precalculamos matrices constantes para eficiencia
A = dt^2 * inv(M);              % DT^2 * M^-1
B = A * K;                      % DT^2 * M^-1 * K

% Primer paso (calcula U en t = dt, columna 2, usando U_menos1)
U(:, 2) = A * P(:, 1) - B * U(:, 1) + 2 * U(:, 1) - U_menos1;

% Ciclo principal (idéntico a tu ecuación matricial)
for i = 2 : N - 1
    U(:, i+1) = A * P(:, i) - B * U(:, i) + 2 * U(:, i) - U(:, i-1);
end

%% 6. Cálculo opcional de velocidades y aceleraciones (post-proceso)
Vel = zeros(2, N);
Acc = zeros(2, N);
Vel(:, 1) = Ud0;
Acc(:, 1) = Udd0;

for i = 2 : N - 1
    Vel(:, i) = (U(:, i+1) - U(:, i-1)) / (2 * dt);
    Acc(:, i) = (U(:, i+1) - 2 * U(:, i) + U(:, i-1)) / (dt^2);
end

%% 7. Gráficas de respuesta
figure('Color', 'w');
subplot(2, 1, 1);
plot(t, U(1, :) * 1000, 'b', 'LineWidth', 1.3);
grid on;
ylabel('u_1(t) [mm]');
title('Respuesta Dinámica (2 GDL) - Diferencias Centrales');

subplot(2, 1, 2);
plot(t, U(2, :) * 1000, 'r', 'LineWidth', 1.3);
grid on;
xlabel('Tiempo [s]');
ylabel('u_2(t) [mm]');

%% Graficar sobrepuestas
figure('Color', 'w');

plot(t, U(1, :) * 1000, 'b', 'LineWidth', 1.3);
hold on
plot(t, U(2, :) * 1000, 'r', 'LineWidth', 1.3);

title('Respuesta Dinámica (2 GDL) - Diferencias Centrales');
xlabel('Tiempo [s]');
ylabel('u_1(t) y u_2(t) [mm]');
grid on