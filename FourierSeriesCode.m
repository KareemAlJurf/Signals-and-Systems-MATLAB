clear;
clc;
close all;

% Center frequencies
fc = [100 1000 10000];

% Assumed lower and upper cutoff frequencies
fL = fc/sqrt(10);
fH = fc*sqrt(10);

% RC time constants
tauL = 1./(2*pi*fL);
tauH = 1./(2*pi*fH);

% Summing amplifier
Rf = 10000;

Rpot1 = 50000;
Rpot2 = 50000;
Rpot3 = 50000;
G1 = Rf/Rpot1;
G2 = Rf/Rpot2;
G3 = Rf/Rpot3;

% Individual bandpass transfer functions
H1 = @(w) (1j*w*tauL(1))./ ...
    ((1+1j*w*tauL(1)).*(1+1j*w*tauH(1)));

H2 = @(w) (1j*w*tauL(2))./ ...
    ((1+1j*w*tauL(2)).*(1+1j*w*tauH(2)));

H3 = @(w) (1j*w*tauL(3))./ ...
    ((1+1j*w*tauL(3)).*(1+1j*w*tauH(3)));

% Overall transfer function
H = @(w) -(G1*H1(w)+G2*H2(w)+G3*H3(w));
%FREQUENCY RESPONSE
f = logspace(0,6,5000);
w = 2*pi*f;

figure;

semilogx(f,20*log10(abs(H1(w))));
hold on;
semilogx(f,20*log10(abs(H2(w))));
semilogx(f,20*log10(abs(H3(w))));
semilogx(f,20*log10(abs(H(w))), ...
    'k','LineWidth',2);

grid on;
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
title('Equalizer Frequency Response');

legend('100 Hz Band','1 kHz Band', ...
       '10 kHz Band','Total Response');
%PHASE 
figure;

semilogx(f,unwrap(angle(H(w)))*180/pi);

grid on;
xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');
title('Equalizer Phase Response');
%INPUT-3 sinusoids
Fs = 500000;
t = 0:1/Fs:0.03;

x1 = 0.1*cos(2*pi*100*t);
x2 = 0.1*cos(2*pi*1000*t);
x3 = 0.1*cos(2*pi*10000*t);

x = x1+x2+x3;

figure;
plot(t,x);
grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
title('Input Signal x(t)');
%Fourier series analysis 
f0 = 100;
T0 = 1/f0;
w0 = 2*pi*f0;

% One complete period
tp = 0:1/Fs:T0;

xp = 0.1*cos(2*pi*100*tp) ...
   + 0.1*cos(2*pi*1000*tp) ...
   + 0.1*cos(2*pi*10000*tp);

% Harmonic numbers
k = -150:150;

ak = zeros(size(k));

% Fourier series analysis
for n = 1:length(k)

    ak(n) = (1/T0)*trapz(tp, ...
        xp.*exp(-1j*k(n)*w0*tp));
    %output cooefficients 
    bk = ak.*H(k*w0);
end

figure;
stem(k,abs(bk));
grid on;
xlabel('Harmonic k');
ylabel('|b_k|');
title('Output Fourier Series Coefficients');
%fourier synthesis of the output 
y = zeros(size(t));

for n = 1:length(k)

    y = y+bk(n)*exp(1j*k(n)*w0*t);

end

y = real(y);

figure;

subplot(2,1,1);
plot(t,x);
grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
title('Input Signal x(t)');

subplot(2,1,2);
plot(t,y);
grid on;
xlabel('Time (s)');
ylabel('Voltage (V)');
title('Output Signal y(t)');

% Input Fourier Series Coefficients
figure;
stem(k,abs(ak),'b','filled');
grid on;

xlabel('Harmonic Number k');
ylabel('|a_k| (V)');
title('Input Fourier Series Coefficients');

xlim([-150 150]);
ylim([0 0.065]);

% Label nonzero coefficients
for n = 1:length(k)
    if abs(ak(n)) > 0.0001
        text(k(n),abs(ak(n))+0.002, ...
            sprintf('k=%d, %.2f',k(n),abs(ak(n))), ...
            'HorizontalAlignment','center', ...
            'Rotation',90);
    end
end