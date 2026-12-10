% A1_check.m — compare Model Composer à la référence MATLAB (après simulation)
R = load('A1_ref.mat');
getv = @(name) evalin('base', sprintf(['exist(''out'',''var'') && isprop(out,''%s'')' ...
                       ' && 1'], name));
if exist('out','var')
    y_mc = out.y_mc; e_mc = out.e_mc; w_mc = out.w_mc;
end
y_mc = double(squeeze(y_mc)); y_mc = y_mc(:);
e_mc = double(squeeze(e_mc)); e_mc = e_mc(:);
w_mc = double(squeeze(w_mc)); if size(w_mc,1)==5, w_mc = w_mc.'; end

% Latence (attendue : 0 pour A1)
best = inf;
for L = 0:10
    err = max(abs(R.y_ref(1:Ns-L) - y_mc(1+L:Ns)));
    if err < best, best = err; L_A1 = L; end
end
M  = Ns - L_A1;
dy = R.y_ref(1:M) - y_mc(1+L_A1:Ns);
de = R.e_ref(1:M) - e_mc(1+L_A1:Ns);
% Les Gateway Out des poids sont à la sortie des registres : w_mc(n) = w(n-1).
% On compare donc w_mc(n+1) à W_ref(n).
dW = R.W_ref(1:M-1,:) - w_mc(2+L_A1:Ns,:);

fprintf('=== A1 : MATLAB vs Model Composer ===\n');
fprintf('L_A1 = %d\n', L_A1);
fprintf('Emax_y = %.3e | MAE_y = %.3e | MSE_y = %.3e\n', max(abs(dy)), mean(abs(dy)), mean(dy.^2));
fprintf('Emax_e = %.3e | MSE_e = %.3e\n', max(abs(de)), mean(de.^2));
fprintf('Ew_max par poids : '); fprintf('%.3e  ', max(abs(dW))); fprintf('\n');
fprintf('Ew_max global = %.3e\n', max(abs(dW(:))));

e_mc_al = e_mc(1+L_A1:Ns);
MSE_start_mc = mean(e_mc_al(1:200).^2);
MSE_ss_mc    = mean(e_mc_al(end-199:end).^2);
fprintf('MC : MSE_start = %.4e | MSE_ss = %.4e | Ge = %.2f dB\n', ...
        MSE_start_mc, MSE_ss_mc, 10*log10(MSE_start_mc/MSE_ss_mc));