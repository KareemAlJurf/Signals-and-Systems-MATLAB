% ENGIN 321 - Equalizer Project
% Difference Equation Method

clc; clear; close all

%% Loading the Excel file with the Experimental Data into MATLAB

filename = '1292026equalizer.xlsx';

data = readmatrix(filename,'Range','A17:E125016');

% Extracting the signals from Excel Sheet
time = data(:,1); % the time from the Excel sheet
input = data(:,2); % the input signal from the Excel sheet
output = data(:,4); % the output signal from the Excel sheet

%% The Sampling Parameters
Ts = 8e-8; % the sampling time interval (s)
fs = 1/Ts; % the sampling frequency (Hz)
N = length(input); % The number of sampling points


%% The Circuit Component Values

R1 = 33e3;
R2 = 8.2e3;

C_bass = 100e-9;
C_mid = 10e-9;
C_treble = 1e-9;

% Amplifier Gains
G1 = 1 + 50e3/10e3;
G2 = 1 + 50e3/10e3;
G3 = 1 + 50e3/10e3;


%% The Bass Difference Equation Coefficients

tau1 = R1*C_bass;
tau2 = R2*C_bass;

a0 = tau1*tau2 + (tau1+tau2)*Ts + Ts^2;
a1 = -2*tau1*tau2 - (tau1+tau2)*Ts;
a2 = tau1*tau2;

b0 = tau1*Ts;
b1 = -tau1*Ts;

% Normalized Coefficients
A1 = [a0, a1, a2]/a0;
B1 = [b0, b1]/a0;


%% The Midrange Difference Equation Coefficients

tau1 = R1*C_mid;
tau2 = R2*C_mid;

a0 = tau1*tau2 + (tau1+tau2)*Ts + Ts^2;
a1 = -2*tau1*tau2 - (tau1+tau2)*Ts;
a2 = tau1*tau2;

b0 = tau1*Ts;
b1 = -tau1*Ts;

% Normalized Coefficients
A2 = [a0, a1, a2]/a0;
B2 = [b0, b1]/a0;


%% The Treble Difference Equation Coefficients

tau1 = R1*C_treble;
tau2 = R2*C_treble;

a0 = tau1*tau2 + (tau1+tau2)*Ts + Ts^2;
a1 = -2*tau1*tau2 - (tau1+tau2)*Ts;
a2 = tau1*tau2;

b0 = tau1*Ts;
b1 = -tau1*Ts;

% Normalized Coefficients
A3 = [a0, a1, a2]/a0;
B3 = [b0, b1]/a0;


%% Display Difference Equation Coefficients

format long e

disp('Bass Coefficients:') % Displaying the Bass Difference Equation Coefficients
disp(B1)
disp(A1)

disp('Midrange Coefficients:') % Displaying the Midrange Difference Equation Coefficients
disp(B2)
disp(A2)

disp('Treble Coefficients:') % Displaying the Treble Difference Equation Coefficients
disp(B3)
disp(A3)


%% Implementing the Difference Equations

y1 = G1*filter(B1,A1,input); % The Bass Difference Equation 
y2 = G2*filter(B2,A2,input); % The Midrange Difference Equation
y3 = G3*filter(B3,A3,input); % The Treble Difference Equation

% Inverting the Summing Amplifier
y_theory = -(y1+y2+y3); % The complete Difference Equation of the signal


%% Time Domain Plots
figure()

% Experimental Input Signal Plot
subplot(3,1,1)
plot(time*1000,input)
title('Experimental Input Signal')
xlabel('Time (ms)')
ylabel('Voltage (V)')
grid on

% Theoretical Output Signal Plot of the Difference Equation
subplot(3,1,2)
plot(time*1000,y_theory)
title('Theoretical Output - Difference Equation')
xlabel('Time (ms)')
ylabel('Voltage (V)')
grid on

% Experimental Output Signal Plot
subplot(3,1,3)
plot(time*1000,output)
title('Experimental Output Signal')
xlabel('Time (ms)')
ylabel('Voltage (V)')
grid on


%% Comparing the Theoretical and Experimental Output 
figure()

% Theoretical vs. Experimental Output plot
plot(time*1000,y_theory)
hold on
plot(time*1000,output)
hold off

title('Theoretical vs. Experimental Output')
xlabel('Time (ms)')
ylabel('Voltage (V)')
legend('Theoretical','Experimental')
grid on