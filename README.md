# Signals and Systems | Three-Band Analog Equalizer

MATLAB scripts from the ENGIN 321 Signals and Systems final project. The project models a three-band analog equalizer and compares predicted signals with oscilloscope measurements.

## Project overview

The circuit uses parallel bass, midrange, and treble RC filter branches, followed by amplification and an inverting summing stage. The scripts explore the circuit through continuous-time convolution, discrete-time convolution, difference equations, and Fourier analysis.

## MATLAB scripts

| File | What it does |
| --- | --- |
| `CT_Convolution.m` | Fits the measured 1 kHz input and output, calculates the continuous-time convolution prediction, and plots the comparison and individual impulse responses. |
| `DT_Convolution.m` | Samples the impulse responses, computes discrete convolution and individual band outputs, and compares the model with measured data. |
| `ENGIN321_Project_DifferenceEQ_code.m` | Models the filter using difference equations and compares the predicted response with scope data. |
| `final_project_321.m` | Simulates the three filter branches, their combined output, and the response to measured input. |
| `FourierSeriesCode.m` | Examines frequency response and Fourier series synthesis for a three-tone signal. |

## Circuit and analysis

The models use 33 kΩ and 8.2 kΩ resistors with 100 nF, 10 nF, and 1 nF capacitors for the three bands. A non-inverting gain of six and an inverting summing stage shape the combined response. The scripts plot signals, impulse responses, magnitude, or phase as appropriate.
