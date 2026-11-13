%% Oscilación forzada amortiguada

%% DINÁMICA ESTRUCTURAL: OSCILADOR FORZADO AMORTIGUADO (SDOF)
clear; clc; close all;

%% 1. PROPIEDADES DEL SISTEMA Y EXCITACIÓN
m = 1000;              % Masa [kg]
k = 40000;             % Rigidez [N/m]
zeta = 0.05;           % Razón de amortiguamiento (5%)
F0 = 500;              % Amplitud de fuerza armónica [N]
beta = 0.85;           % Razón de frecuencias (omega / omega_n)

% Condiciones iniciales
u0 = 0.01;             % Desplazamiento inicial [m]
v0 = 0.00;             % Velocidad inicial [m/s]

%% 2. PARÁMETROS DINÁMICOS DERIVADOS
wn = sqrt(k / m);              % Frecuencia natural [rad/s]
wd = wn * sqrt(1 - zeta^2);    % Frecuencia amortiguada [rad/s]
w = beta * wn;                 % Frecuencia de excitación [rad/s]
ust = F0 / k;                  % Desplazamiento estático [m]

% Amplitud estacionaria y ángulo de fase
Rd = 1 / sqrt((1 - beta^2)^2 + (2*zeta*beta)^2);
U0 = ust * Rd;
theta = atan2(2*zeta*beta, 1 - beta^2);

% Coeficientes de la respuesta transitoria
A = u0 + U0 * sin(theta);
B = (v0 + zeta*wn*A - w*U0*cos(theta)) / wd;

%% 3. CÁLCULO DE LA RESPUESTA EN EL TIEMPO
t_final = 15;                  % Tiempo de simulación [s]
t = linspace(0, t_final, 3000);

u_h = exp(-zeta*wn*t) .* (A*cos(wd*t) + B*sin(wd*t));  % Transitoria
u_p = U0 * sin(w*t - theta);                           % Estacionaria
u_tot = u_h + u_p;                                     % Respuesta total

%% 4. GRAFICACIÓN: RESPUESTA TEMPORAL
figure('Color', 'w', 'Position', [100, 100, 950, 700]);

subplot(2, 1, 1);
plot(t, u_h * 1000, '--r', 'LineWidth', 1.2); hold on;
plot(t, u_p * 1000, '-.b', 'LineWidth', 1.2);
plot(t, u_tot * 1000, '-k', 'LineWidth', 1.8);
grid on; box on;
xlabel('Tiempo [s]', 'FontSize', 11);
ylabel('Desplazamiento [mm]', 'FontSize', 11);
title(sprintf('Respuesta Temporal SDOF (\\beta = %.2f, \\zeta = %.2f)', beta, zeta), 'FontSize', 12);
legend('Transitoria u_h(t)', 'Estacionaria u_p(t)', 'Total u(t)', 'Location', 'northeast');

%% 5. GRAFICACIÓN: ESPECTRO DE AMPLIFICACIÓN DINÁMICA (Rd) Y FASE
beta_vec = linspace(0, 3, 1000);
zetas = [0.01, 0.05, 0.10, 0.20, 0.70];

subplot(2, 2, 3);
hold on;
for z = zetas
    Rd_curve = 1 ./ sqrt((1 - beta_vec.^2).^2 + (2*z*beta_vec).^2);
    plot(beta_vec, Rd_curve, 'LineWidth', 1.5, 'DisplayName', sprintf('\\zeta = %.2f', z));
end
grid on; box on;
xlim([0, 3]); ylim([0, 12]);
xlabel('Razón de frecuencias \beta = \omega / \omega_n', 'FontSize', 11);
ylabel('Factor de Amplificación R_d', 'FontSize', 11);
title('Curvas de Resonancia R_d(\beta, \zeta)', 'FontSize', 12);
legend('Location', 'northeast');

subplot(2, 2, 4);
hold on;
for z = zetas
    theta_curve = atan2(2*z*beta_vec, 1 - beta_vec.^2) * (180 / pi);
    plot(beta_vec, theta_curve, 'LineWidth', 1.5, 'DisplayName', sprintf('\\zeta = %.2f', z));
end
grid on; box on;
xlim([0, 3]); ylim([0, 180]);
xlabel('Razón de frecuencias \beta = \omega / \omega_n', 'FontSize', 11);
ylabel('Desfase \theta [grados]', 'FontSize', 11);
title('Ángulo de Desfase \theta(\beta, \zeta)', 'FontSize', 12);
legend('Location', 'southeast');