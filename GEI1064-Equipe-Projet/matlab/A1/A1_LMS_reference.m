% A1_LMS_reference.m — Référence MATLAB indépendante du FIR-LMS conventionnel (A1)
% Section 4.4 : régénéré avec mu = 0.25 et conditions initiales nulles.
clear; clc; close all;

% --- Chargement du jeu de données commun ---
S  = load(fullfile('..','..','data','inputs','dataset.mat'));
x  = S.x;  d = S.d;  Ns = S.Ns;  N = S.N;
mu = 0.25;

% --- LMS conventionnel ---
w     = zeros(N,1);          % w(0) = 0
xv    = zeros(N,1);          % x(n)..x(n-4), avec x(n)=0 pour n<0
y_ref = zeros(Ns,1);
e_ref = zeros(Ns,1);
W_ref = zeros(Ns,N);         % poids APRES mise à jour à chaque n

for n = 1:Ns
    xv       = [x(n); xv(1:N-1)];
    y_ref(n) = w.' * xv;                 % utilise w(n-1)
    e_ref(n) = d(n) - y_ref(n);
    w        = w + mu * e_ref(n) * xv;   % w(n)
    W_ref(n,:) = w.';
end

% --- Convergence (Section 4.6) ---
MSE_start = mean(e_ref(1:200).^2);
MSE_ss    = mean(e_ref(1801:2000).^2);
Ge        = 10*log10(MSE_start/MSE_ss);

fprintf('=== A1 référence MATLAB ===\n');
fprintf('MSE_start = %.4e | MSE_ss = %.4e | Ge = %.2f dB\n', MSE_start, MSE_ss, Ge);
fprintf('Poids finaux : '); fprintf('%.5f  ', W_ref(end,:)); fprintf('\n');
fprintf('Plage des poids : [%.4f, %.4f]\n', min(W_ref(:)), max(W_ref(:)));
fprintf('Plage de y : [%.4f, %.4f] | plage de e : [%.4f, %.4f]\n', ...
        min(y_ref), max(y_ref), min(e_ref), max(e_ref));

% --- Sauvegarde pour la comparaison avec Model Composer ---
save('A1_ref.mat', 'y_ref','e_ref','W_ref','MSE_start','MSE_ss','Ge','mu');

% --- Figures de contrôle ---
figure('Name','A1 ref');
subplot(3,1,1); plot(d(1:300),'k.'); hold on; plot(y_ref(1:300));
legend('d(n)','y(n)'); title('A1 : désiré vs sortie (300 premiers)'); grid on;
subplot(3,1,2); plot(movmean(e_ref.^2,50));
title('Erreur quadratique (moyenne glissante 50)'); grid on;
subplot(3,1,3); plot(W_ref); legend('w_0','w_1','w_2','w_3','w_4');
title('Trajectoires des poids'); xlabel('n'); grid on;