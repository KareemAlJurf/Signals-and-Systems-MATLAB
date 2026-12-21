clear all
close all

% Component values from the LTspice 
R_hp=33e3;  % hp resistor
R_lp= 8.2e3; % lp resistor
C =[100e-9 10e-9 1e-9];  %caps [low mid high]

K= 1 + 50e3/10e3;  % non-inverting gain
G = -10e3/10e3;  %  -Rf/Ri = -1

wh = 1./(R_hp*C);  %HP corners 
wl= 1./(R_lp*C);  %LP corners 

c=K*wl./(wl-wh);

% Sample the impulse response: h[n] = Ts*h(nTs)
fs = 1.25e6; % sampling freq(scope data 12.5 MHz / 10)
Ts = 1/fs;  % sampling interval (0.8 us)

n = 0:37500; % 30ms of samples

h_low  = Ts*c(1)*(wl(1)*exp(-wl(1)*n*Ts) - wh(1)*exp(-wh(1)*n*Ts));
h_mid  = Ts*c(2)*(wl(2)*exp(-wl(2)*n*Ts) - wh(2)*exp(-wh(2)*n*Ts));
h_high = Ts*c(3)*(wl(3)*exp(-wl(3)*n*Ts) - wh(3)*exp(-wh(3)*n*Ts));

% h(t) jumps at t = 0, so use half the value at n = 0
h_low(1)  = h_low(1)/2;
h_mid(1)  = h_mid(1)/2;
h_high(1) = h_high(1)/2;
h = G*(h_low + h_mid + h_high);   
figure();
stem(n(1:300), h(1:300));
xlabel('n')
ylabel('h[n]')
title('Discrete Time Impulse Response (first 300 samples)')

% Input signal: any sine wave
A  = 0.1;                % amplitude 
f0 = 1000;               
nx = 0:75000;              % 60 ms of samples
x = A*sin(2*pi*f0*nx*Ts);
figure();
plot(nx*Ts*1000, x);
xlabel('t = nT_s (ms)')
ylabel('x[n]')
title('Input Signal x[n]')

% DT convolution: y[n] = sum over k of x[k]*h[n-k]
y = zeros(1, length(x)+length(h)-1);
for k = 1:length(x)
    y(k:k+length(h)-1) = y(k:k+length(h)-1) + x(k)*h;
end
y = y(1:length(x));        
figure();
plot(nx*Ts*1000, y);
xlabel('t = nT_s (ms)')
ylabel('y[n]')
title('Output Signal y[n] = x[n] * h[n]')

% Each band on its own
y_low  = conv(x, G*h_low);   y_low  = y_low(1:length(x));
y_mid  = conv(x, G*h_mid);   y_mid  = y_mid(1:length(x));
y_high = conv(x, G*h_high);  y_high = y_high(1:length(x));
figure();
plot(nx*Ts*1000, y_low, nx*Ts*1000, y_mid, nx*Ts*1000, y_high);
xlabel('t = nT_s (ms)')
ylabel('V')
legend('Low band ', 'Midband', 'Highband')
title('Output of Each Band')

%Check: steady-state amplitude should be A*|H(j*2*pi*f0)|
s = 1j*2*pi*f0;
H_theory = G*( K*wl(1)*s/((s+wh(1))*(s+wl(1))) ...
             + K*wl(2)*s/((s+wh(2))*(s+wl(2))) ...
             + K*wl(3)*s/((s+wh(3))*(s+wl(3))) );

amp_theory= A*abs(H_theory)
amp_conv= (max(y(nx*Ts > 0.05)) - min(y(nx*Ts > 0.05))/2
phase_deg = angle(H_theory)*180/pi

% Plot H(omega): DTFT of h[n] (same as L17 example 2)
% Each band is a sum of a^n u[n] terms, and a^n u[n] <-> 1/(1 - a e^(-j omega))
al = exp(-wl*Ts);
ah = exp(-wh*Ts);

omega= -2*pi:pi/2000:2*pi;% finer than pi/25 as  the peaks are close to 0
H = G*( Ts*c(1)*(wl(1)./(1-al(1)*exp(-1j.*omega)) - wh(1)./(1-ah(1)*exp(-1j.*omega))) - Ts*K*wl(1)/2 ...
      + Ts*c(2)*(wl(2)./(1-al(2)*exp(-1j.*omega)) - wh(2)./(1-ah(2)*exp(-1j.*omega))) - Ts*K*wl(2)/2 ...
      + Ts*c(3)*(wl(3)./(1-al(3)*exp(-1j.*omega)) - wh(3)./(1-ah(3)*exp(-1j.*omega))) - Ts*K*wl(3)/2 );

figure();
plot(omega, abs(H));
xticks([-2*pi -pi 0 pi 2*pi])
xticklabels({'-2\pi','-\pi','0','\pi','2\pi'})
xlim([-2*pi, 2*pi])
xlabel('\omega')
ylabel('|H|')
title('Magnitude')

figure();
plot(omega, angle(H));
xticks([-2*pi -pi 0 pi 2*pi])
xticklabels({'-2\pi','-\pi','0','\pi','2\pi'})
xlim([-2*pi, 2*pi])
xlabel('\omega')
ylabel('Angle of H')
title('Phase')

% Compare with the scope data from manuels code 
filename = '1292026equalizer.xlsx';
data = readmatrix(filename, 'Range', 'A17:E125016');
t_m = data(1:10:end, 1);                     
x_m = data(1:10:end, 2) - mean(data(:,2));% measured input,DC removed
y_m = data(1:10:end, 4) - mean(data(:,4));  
y_model= conv(x_m, h);
y_model= y_model(1:length(x_m));
figure();
plot(t_m*1000, y_m, t_m*1000, y_model);
xlabel('Time (ms)')
ylabel('Voltage (V)')
legend('Measured output', 'Model: x_{meas}[n] * h[n]')
title('Model vs Measured Output')