% A0_export.m — produit les CSV obligatoires de A0 (section 2.4)
% A lancer APRES A0_init + simulation + A0_check
outdir = fullfile('..','..','GEI1064_EquipeXX_Preuve','01_CSV');
if ~exist(outdir,'dir'), mkdir(outdir); end

M = numel(yr);                         % échantillons alignés
n = (0:M-1).';

% --- A0_FIR_signals.csv ---
T = table(n, x(1:M), yr, yr, ym, yr-ym, abs(yr-ym), ...
    'VariableNames', {'n','x_in','y_reference','y_matlab','y_mc', ...
                      'error_matlab_minus_mc','abs_error'});
writetable(T, fullfile(outdir,'A0_FIR_signals.csv'));

% --- A0_FIR_coefficients.csv ---
k = (0:4).';
C = table(k, w(:), w(:)*2^14, ...
    'VariableNames', {'k','w_k','w_k_integer_Fix16_14'});
writetable(C, fullfile(outdir,'A0_FIR_coefficients.csv'));

% --- Résumé des métriques (pour le tableau 3.8) ---
d = yr - ym;
fprintf('\n=== A0 : résumé ===\n');
fprintf('Ns = %d | Fix16,14 | L_A0 = %d cycle(s)\n', Ns, L_A0);
fprintf('Emax_y = %.3e | MAE_y = %.3e | MSE_y = %.3e\n', ...
        max(abs(d)), mean(abs(d)), mean(d.^2));
fprintf('CSV écrits dans %s\n', outdir);

% --- Sauvegarde des figures ---
figdir = fullfile('..','..','figures');
if ~exist(figdir,'dir'), mkdir(figdir); end
saveas(figure(1), fullfile(figdir,'A0_y_and_error.png'));