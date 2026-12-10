% A0_init.m — paramètres et signal de test pour A0_FIR.slx
clear; clc;
Ns = 2000;
q  = 2^-14;                                   % pas de quantification Fix16,14

S = load(fullfile('..','..','data','inputs','dataset.mat'));
Ns = S.Ns;  x = S.x;  w = S.w_A0.';
w0=w(1); w1=w(2); w2=w(3); w3=w(4); w4=w(5);
n = (0:Ns-1).';
x_in = [n x];