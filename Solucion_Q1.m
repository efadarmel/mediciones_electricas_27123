% =========================================================================
% Ejemplo de la solución del Quiz 1 de Mediciones Eléctricas 
% Universidad Industrial de Santander
% =========================================================================
% 
% MIT License
% 
% Copyright (c) 2026 Edinson Fabián Adarme
% 
% Permission is hereby granted, free of charge, to any person obtaining a copy
% of this software and associated documentation files (the "Software"), to deal
% in the Software without restriction, including without limitation the rights
% to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
% copies of the Software, and to permit persons to whom the Software is
% furnished to do so, subject to the following conditions:
% 
% The above copyright notice and this permission notice shall be included in all
% copies or substantial portions of the Software.
% 
% THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
% IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
% FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
% AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
% LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
% OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
% SOFTWARE.
% =========================================================================

% --- PREPARACIÓN DEL ENTORNO ---
clc     % Limpia la ventana de comandos.
clear   % Borra todas las variables almacenadas en el espacio de trabajo.
close   % Cierra todas las ventanas de figuras abiertas.

% --- PARÁMETROS DEL SISTEMA Y DE MEDICIÓN ---
fo = 60;        % Frecuencia fundamental del sistema eléctrico (Hz).
rho = 3.5;      % Resistencia del conductor por unidad de longitud (Ohms/km).
d = 25.5;       % Distancia de la línea (metros).
Fs = 160;       % Frecuencia de muestreo del equipo de medida (Hz).
Fc = 110;       % Frecuencia de corte de un filtro aplicado (Hz).
BW = 94;        % Ancho de banda del instrumento de medición (Hz).

% --- SEÑALES DE ENTRADA (Muestras discretas) ---
% Señal de tensión en la fuente (Volts)
vs = [-7.087, 6.065, -1.49, -3.958, 7.087, -6.065, 1.490, 3.958, -7.087, 6.065];%V 
% Señal de corriente en la línea (Ampers)
is = [-0.296, -0.034, 0.344, -0.453, 0.296, 0.034, -0.344, 0.453, -0.296, -0.034];%A 

% --- CÁLCULO DE IMPEDANCIA DE LA LÍNEA ---
rl = rho*d/1000; % Resistencia de la línea de fase (se divide por 1000 para pasar 'd' a km).
rn = rl;         % Resistencia del neutro (tienen el mismo conductor).

% --- ANÁLISIS DE MUESTREO Y VENTANA DE DATOS ---
nSpC = Fs/fo;                  % Número de muestras por ciclo fundamental (Muestras por Ciclo).
N = 8;                         % Muestras de la ventana de observación más pequeña que puede ser seleccionada.
m = 3;                         % Ciclos de la ventana de observación más pequeña que puede ser seleccionada. 
Bwmed = 80;                    % Ancho de banda de la medición. Valor mínimo entre Fs/2, BW de los sensores 
                               % y la Fc del filtro antialiasing.
table(nSpC,m,N,Bwmed)          % Muestra los parámetros de muestreo en una tabla.

% --- Paso 0 - AJUSTE DE SEÑALES Y CAÍDA DE TENSIÓN ---
vs = vs(1:N);                  % Selecciona las muestras N para la ventana m.
is = is(1:N);                  % Selecciona las muestras N para la ventana m.


% --- Ley de tensiones de Kirchhoff: 
% Tensión en la carga (vload) = Tensión de fuente (vs) - Caída en la línea (Fase + Neutro).
vload = vs - is.*(rn+rl);         

% --- PARÁMETROS DE LA TENSIÓN EN LA CARGA ---
Vrms = sqrt((1/N).*sum(vload.^2));   % Valor eficaz (RMS) de la tensión en la carga.
Vm = (1/N).*sum(vload);              % Valor medio de la tensión (componente DC).
Vaav = (1/N)*sum(abs(vload));             % Valor medio absoluto.
Vp = max(abs(vload));                % Valor pico absoluto de la tensión.
FCv = Vp/Vrms;                       % Factor de Cresta de tensión.
FFv = Vrms/Vaav;                     % Factor de Forma de tensión.
table(Vrms,Vm,Vaav,Vp,FFv,FCv)       % Imprime resumen de tensión.

% --- PARÁMETROS DE LA CORRIENTE EN LA CARGA ---
Irms = sqrt((1/N).*sum(is.^2));     % Valor eficaz (RMS) de la corriente.
Im = (1/N)*sum(is);                 % Valor medio de la corriente.
Iaav = (1/N)*sum(abs(is));          % Valor medio absoluto
Ip = max(abs(is));                  % Valor pico de la corriente.
FCi = Ip/Irms;                      % Factor de Cresta de corriente.
FFi = Irms/Iaav;                    % Factor de Forma de corriente.
table(Irms,Im,Iaav,Ip,FFi,FCi)      % Imprime resumen de corriente.

% --- CÁLCULO DE POTENCIAS ---
p1 = vload.*is;                % Potencia instantánea - punto a punto (Vector).
P1 = (1/N)*sum(p1);            % Potencia Activa (P): Promedio de la potencia instantánea (W).
S1 = Vrms.*Irms;               % Potencia Aparente (S): Producto de valores RMS (VA).
Q1 = sqrt(S1^2-P1^2);          % Potencia Reactiva (Q): Usando el triángulo de potencias (VAR).
fp = P1/S1;                    % Factor de Potencia (FP).
table(P1,S1,Q1,fp)             % Imprime resumen de potencias.

% --- MODELADO DE LA CARGA (EQUIVALENTE RL EN PARALELO) ---
R = Vrms^2/(P1);               % Resistencia equivalente en paralelo (derivada de la potencia activa).
XL = Vrms^2/(Q1);              % Reactancia inductiva equivalente en paralelo (derivada de la potencia reactiva).
L = 1e3*XL/(2*pi*fo);          % Inductancia equivalente en (mH).
table(R,XL,L)                  % Imprime los parámetros de la carga.
