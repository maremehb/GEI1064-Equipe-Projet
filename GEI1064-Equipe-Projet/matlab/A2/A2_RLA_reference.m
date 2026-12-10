% A2_RLA_reference.m — Référence MATLAB indépendante du relaxed look-ahead LMS
% Cours 8 (diapos 47-51), Shanbhag & Parhi 1993. D1 = 5, D2 = 3, mu = 0.25.
clear; clc; close all;
S  = load(fullfile('..','..','data','inputs','dataset.mat'));
x  = S.x; d = S.d; Ns = S.Ns; N = S.N;
mu = 0.25; D1 = 5; D2 = 3;

% Matrice des vecteurs d'entrée U(n) = [x(n) .. x(n-4)]
U = zeros(Ns,N); xv = zeros(N,1);
for n = 1:Ns, xv = [x(n); xv(1:N-1)]; U(n,:) = xv.'; end

% --- Étude des candidats : nombre de termes LA ---
fprintf('=== Candidats relaxation de somme (D1=%d, D2=%d, mu=%.2f) ===\n', D1, D2, mu);
for LA = 1:D2
    [~, e_t, W_t] = rla_lms(U, d, mu, D1, D2, LA);
    a = mean(e_t(1:200).^2);  b = mean(e_t(1801:2000).^2);
    fprintf('LA = %d : MSE_start = %.3e | MSE_ss = %.3e | Ge = %6.2f dB | max|w| = %.3g\n', ...
            LA, a, b, 10*log10(a/b), max(abs(W_t(:))));
end

% --- Configuration retenue ---
LA = D2;   % = 3
[y_ref, e_ref, W_ref] = rla_lms(U, d, mu, D1, D2, LA);
MSE_start = mean(e_ref(1:200).^2);
MSE_ss    = mean(e_ref(1801:2000).^2);
Ge        = 10*log10(MSE_start/MSE_ss);

R1 = load(fullfile('..','A1','A1_ref.mat'));
dW_A1A2 = norm(R1.W_ref(end,:) - W_ref(end,:));

fprintf('\n=== A2 retenu : LA = %d ===\n', LA);
fprintf('MSE_start = %.4e | MSE_ss = %.4e | Ge = %.2f dB\n', MSE_start, MSE_ss, Ge);
fprintf('Poids finaux A2 : '); fprintf('%.5f  ', W_ref(end,:)); fprintf('\n');
fprintf('Poids finaux A1 : '); fprintf('%.5f  ', R1.W_ref(end,:)); fprintf('\n');
fprintf('Delta w A1-A2 (norme 2) = %.4e\n', dW_A1A2);
fprintf('Plages : w [%.4f, %.4f] | y [%.4f, %.4f] | e [%.4f, %.4f]\n', ...
        min(W_ref(:)), max(W_ref(:)), min(y_ref), max(y_ref), min(e_ref), max(e_ref));

save('A2_ref.mat','y_ref','e_ref','W_ref','MSE_start','MSE_ss','Ge','mu','D1','D2','LA','dW_A1A2');

figure;
subplot(2,1,1); plot(movmean(R1.e_ref.^2,50)); hold on; plot(movmean(e_ref.^2,50),'--');
legend('A1','A2 RLA'); title('Erreur quadratique (moyenne glissante 50)'); grid on;
subplot(2,1,2); plot(W_ref); title('A2 : trajectoires des poids'); grid on; xlabel('n');

% =====================================================================
function [y, e, W] = rla_lms(U, d, mu, D1, D2, LA)
% y(n) = W(n-D2)'U(n) ; e = d - y
% W(n) = W(n-D2) + mu * sum_{i=0}^{LA-1} e(n-D1-i) U(n-D1-i)
    [Ns, N] = size(U);
    W = zeros(Ns,N); y = zeros(Ns,1); e = zeros(Ns,1);
    for n = 1:Ns
        if n-D2 >= 1, Wold = W(n-D2,:).'; else, Wold = zeros(N,1); end
        y(n) = Wold.' * U(n,:).';
        e(n) = d(n) - y(n);
        g = zeros(N,1);
        for i = 0:LA-1
            m = n - D1 - i;
            if m >= 1, g = g + e(m) * U(m,:).'; end
        end
        W(n,:) = (Wold + mu*g).';
    end
end