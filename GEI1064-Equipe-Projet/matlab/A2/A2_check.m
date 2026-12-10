% A2_check.m — MATLAB vs Model Composer pour A2 (après simulation)
R = load('A2_ref.mat');  Ns = 2000;
if exist('out','var'), y_mc = out.y_mc; e_mc = out.e_mc; w_mc = out.w_mc; end
y_mc = double(squeeze(y_mc)); y_mc = y_mc(:);
e_mc = double(squeeze(e_mc)); e_mc = e_mc(:);
w_mc = double(squeeze(w_mc)); if size(w_mc,1)==5, w_mc = w_mc.'; end

best = inf;
for L = 0:10
    err = max(abs(R.y_ref(1:Ns-L) - y_mc(1+L:Ns)));
    if err < best, best = err; L_A2 = L; end
end
M  = Ns - L_A2;
dy = R.y_ref(1:M) - y_mc(1+L_A2:M+L_A2);
de = R.e_ref(1:M) - e_mc(1+L_A2:M+L_A2);
% Gateway Out des poids = sortie des Delay(3) : w_mc(n) = W(n-3)
OFF = 3;
assert(size(w_mc,1) >= Ns+OFF+L_A2, 'Mets Stop time = Ns+3 et resimule.');
WM = w_mc(1+OFF+L_A2 : Ns+OFF+L_A2, :);
dW = R.W_ref - WM;

fprintf('=== A2 : MATLAB vs Model Composer ===\n');
fprintf('L_A2 = %d\n', L_A2);
fprintf('Emax_y = %.3e | MAE_y = %.3e | MSE_y = %.3e\n', max(abs(dy)), mean(abs(dy)), mean(dy.^2));
fprintf('Emax_e = %.3e | MSE_e = %.3e\n', max(abs(de)), mean(de.^2));
fprintf('Ew_max par poids : '); fprintf('%.3e  ', max(abs(dW))); fprintf('\n');
eM = e_mc(1+L_A2:Ns+L_A2);
a = mean(eM(1:200).^2); b = mean(eM(1801:2000).^2);
fprintf('MC : MSE_start = %.4e | MSE_ss = %.4e | Ge = %.2f dB\n', a, b, 10*log10(a/b));