% A0_check.m — compare Model Composer à la référence MATLAB
y_ref = filter(w, 1, x);                      % référence (x(n)=0 pour n<0)
if exist('out','var') && isprop(out,'y_mc')
    y_mc = out.y_mc;
end
y_mc = double(squeeze(y_mc)); y_mc = y_mc(:);
% Mesure automatique de la latence L (décalage qui minimise l'erreur)
best = inf;
for L = 0:10
    e = y_ref(1:Ns-L) - y_mc(1+L:Ns);
    if max(abs(e)) < best, best = max(abs(e)); L_A0 = L; end
end
yr = y_ref(1:Ns-L_A0);  ym = y_mc(1+L_A0:Ns);
d  = yr - ym;
fprintf('Latence L_A0 = %d cycle(s)\n', L_A0);
fprintf('Emax = %.3e   MAE = %.3e   MSE = %.3e\n', max(abs(d)), mean(abs(d)), mean(d.^2));

figure; subplot(2,1,1); plot(yr); hold on; plot(ym,'--');
legend('MATLAB','Model Composer'); title('A0 : y(n)'); grid on;
subplot(2,1,2); plot(abs(d)); title('|\Delta y(n)|'); grid on;