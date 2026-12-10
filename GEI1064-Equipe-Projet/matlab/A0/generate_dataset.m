% generate_dataset.m — Jeu de données commun du projet GEI1064 A2026
% Adapté du script "FIR-LMS EQUALIZER" (M. Ahmed Ouameur, v1.0.0, 2019),
% fourni dans les Labs A. Modifications documentées dans decisions/D02_dataset.md
clear; clc; close all;
rng(1064);                                  % (1) reproductibilité

% --- Paramètres communs (Section 1) ---
Ns  = 2000;                                 % nombre d'échantillons
N   = 5;                                    % longueur du filtre
mu  = 0.25;                                 % pas LMS (Section 1.5)
SNR = 10;                                   % dB
q   = 2^-14;                                % pas Fix16,14

% --- Canal (script original) -> coefficients A0 ---
h = [0.5976; 0.02873; -0.1360; 0.02210; 0.00964];

% --- Signal émis (script original) -> d(n) ---
inp = 0.5*sign(2*randn(Ns,1)+1);            % binaire ±0.5

% --- Sortie du canal ---
y = filter(h, 1, inp);                      % équivalent à la boucle originale

% --- Bruit (2) corrigé : vrai SNR de 10 dB ---
sigma = sqrt(mean(y.^2) * 10^(-SNR/10));
yn = y + sigma*randn(Ns,1);

% --- Variables du projet + quantification Fix16,14 (7) ---
x    = round(yn/q)*q;                       % entrée du filtre
d    = round(inp/q)*q;                      % signal désiré (±0.5 exact)
w_A0 = round(h/q)*q;                        % coefficients A0

% --- Vérifications ---
fprintf('x : [%.4f, %.4f]   d : [%.4f, %.4f]\n', min(x),max(x),min(d),max(d));
fprintf('sigma bruit = %.4f\n', sigma);
assert(all(abs([x; d; w_A0]) < 2), 'Dépassement Fix16,14 !');
assert(numel(x)==Ns && numel(d)==Ns);

% --- Sauvegarde (6) ---
outdir = fullfile(fileparts(mfilename('fullpath')),'..','..','data','inputs');
if ~exist(outdir,'dir'), mkdir(outdir); end
n = (0:Ns-1).';
writetable(table(n, x, d), fullfile(outdir,'dataset_inputs.csv'));
writetable(table((0:N-1).', w_A0, 'VariableNames',{'k','w'}), ...
           fullfile(outdir,'A0_coefficients_input.csv'));
save(fullfile(outdir,'dataset.mat'), 'x','d','w_A0','h','Ns','N','mu','SNR');
disp('Jeu de données généré dans data/inputs/');