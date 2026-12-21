clear; clc; close all;

%% Import Experimental Data

filename = '1292026equalizer(T0001ALL).csv';
data = readmatrix(filename,'NumHeaderLines',16);

x = data(:,2);       % Assumed CH1 = input
y = data(:,4);       % Assumed CH2 = output

Ts = 80e-9;         % Sampling period
N = length(x);
t = (0:N-1)'*Ts;

% Remove DC offsets
x = x-mean(x);
y = y-mean(y);

%% Determine Input and Output Amplitudes and Phases

f0 = 1000;
w = 2*pi*f0;

% Fit the measured fundamental using sine and cosine
D = [sin(w*t), cos(w*t)];

cx = D\x;
cy = D\y;

Ax = hypot(cx(1),cx(2));
Ay = hypot(cy(1),cy(2));

phi = atan2(cx(2),cx(1));
phi_exp = atan2(cy(2),cy(1));

%% Circuit Component Values

R1 = 33e3;
R2 = 8.2e3;

% Capacitors: Bass, Midrange, Treble
C = [100e-9 10e-9 1e-9];

% Amplifier gains at reported 50% potentiometer settings
G = [6 6 6];

%% Individual Impulse Response Coefficients

a = R1*C;
b = R2*C;

p = 1./a;
q = 1./b;

K = a./(b.*(a-b));
L = 1./(a-b);

% Individual impulse response:
% h_i(t) = (K_i*exp(-q_i*t) - L_i*exp(-p_i*t))*u(t)

%% Continuous-Time Convolution

% Analytical convolution for a steady-state sinusoidal input:
%
% y(t) = integral from 0 to infinity of h(tau)*x(t-tau)
%
% Integral of exp(-lambda*tau)*sin(w*(t-tau)+phi):
%
% [lambda*sin(w*t+phi) - w*cos(w*t+phi)]
% divided by (lambda^2 + w^2)

theta = w*t+phi;

y_theory = zeros(N,1);

for i = 1:3

    Iq = (q(i)*sin(theta)-w*cos(theta)) ...
         /(q(i)^2+w^2);

    Ip = (p(i)*sin(theta)-w*cos(theta)) ...
         /(p(i)^2+w^2);

    % Include adjustable gain and inverting summing amplifier
    y_theory = y_theory-G(i)*Ax*(K(i)*Iq-L(i)*Ip);

end

%% Theoretical Amplitude and Phase

ct = D\y_theory;

At = hypot(ct(1),ct(2));

phase_t = atan2(ct(2),ct(1))-phi;
phase_e = phi_exp-phi;

% Convert phase shifts to degrees
phase_t = atan2(sin(phase_t),cos(phase_t))*180/pi;
phase_e = atan2(sin(phase_e),cos(phase_e))*180/pi;

%% Display Results

fprintf('Input peak: %.6f V\n',Ax);
fprintf('Predicted output peak: %.6f V\n',At);
fprintf('Measured output peak: %.6f V\n',Ay);

fprintf('Predicted / measured gain: %.5f / %.5f\n',...
        At/Ax,Ay/Ax);

fprintf('Predicted / measured phase shift: %.3f / %.3f deg\n',...
        phase_t,phase_e);

fprintf('Amplitude difference relative to prediction: %.3f %%\n',...
        100*abs(Ay-At)/At);

%% Figure 1: Theoretical and Experimental Comparison

% Display the first three milliseconds
idx = 1:12:find(t<0.003,1,'last');

figure;

plot(1e3*t(idx),y(idx));
hold on;

plot(1e3*t(idx),y_theory(idx),'LineWidth',1.7);

plot(1e3*t(idx),x(idx));

grid on;

xlabel('Time from record start (ms)');
ylabel('Voltage (V)');

title('1 kHz: CT convolution prediction and experimental signals');

legend('Measured output (DC removed)',...
       'CT convolution prediction',...
       'Measured input (DC removed)',...
       'Location','best');

%% Figure 2: Individual Impulse Responses

th = logspace(-7,-1,2000)';

hi = exp(-th*q).*K-exp(-th*p).*L;

figure;

semilogx(th*1e3,hi,'LineWidth',1.2);

grid on;

xlabel('Time (ms)');
ylabel('Impulse response (s^{-1})');

title('Individual band-pass impulse responses before gain');

legend('Bass','Midrange','Treble','Location','best');
