clc; clear; close all;

% Parámetros de grabación
fs = 8000;       % Frecuencia de muestreo
TIEMPO = 2;      % Duración de la grabación en segundos

% Grabación de audio
disp('Comienza la grabación...');
GV = audiorecorder(fs, 8, 1);
recordblocking(GV, TIEMPO);
disp('Fin de la grabación.');

% Obtener datos de la señal
DatosGV = getaudiodata(GV);

% Graficar señal en el dominio del tiempo
figure;
subplot(131);
plot(DatosGV);
title('Señal de voz');
xlabel('Tiempo [s/8000]');
ylabel('Amplitud');

% FFT de la señal original
fftGV = fft(DatosGV);
Longitud = length(fftGV);
LimiteDeShannon = fix(Longitud/2);
Resolucion = fs/Longitud;
EspectroDeFrecuencia = (1:Longitud)*Resolucion;

subplot(132);
plot(EspectroDeFrecuencia(1:LimiteDeShannon), abs(fftGV(1:LimiteDeShannon)));
title('Espectro de frecuencia (FFT señal original)');
xlabel('Frecuencia (Hz)');
ylabel('Magnitud');

% Diseño del filtro pasa bajos FIR
FILTRO = designfilt('lowpassfir', ...
    'PassbandFrequency',900, ...
    'StopbandFrequency',1100, ...
    'PassbandRipple',1, ...
    'StopbandAttenuation',60, ...
    'SampleRate',fs);

% Aplicación del filtro
DatosGVF = filter(FILTRO, DatosGV);

% FFT de la señal filtrada
fftGVF = fft(DatosGVF);

subplot(133);
plot(EspectroDeFrecuencia(1:LimiteDeShannon), abs(fftGVF(1:LimiteDeShannon)));
title('FFT de señal filtrada');
xlabel('Frecuencia (Hz)');
ylabel('Magnitud');

% Reproducción de audio
GVF = audioplayer(DatosGVF, fs, 8);

disp('Reproduciendo señal original...');
play(GV);
pause(TIEMPO+1);

disp('Reproduciendo señal filtrada...');
play(GVF);

% Visualización del filtro
fvtool(FILTRO);
