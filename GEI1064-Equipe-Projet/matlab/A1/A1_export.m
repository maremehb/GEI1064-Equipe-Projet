% A1_export.m — CSV obligatoires (sections 2.4, 4.5) + 4 figures (section 2.5)
% A lancer APRES : A1_LMS_reference, A1_init, simulation (Stop time = Ns), A1_check
R  = load('A1_ref.mat');
S  = load(fullfile('..','..','data','inputs','dataset.mat'));
x  = S.x; d = S.d; Ns = S.Ns;

% --- Alignement MC (L_A1 = 0 ; poids MC décalés d'un échantillon) ---
yM = y_mc(1+L_A1 : Ns+L_A1);
eM = e_mc(1+L_A1 : Ns+L_A1);
assert(size(w_mc,1) >= Ns+1+L_A1, 'Mets Stop time = Ns et resimule.');
WM = w_mc(2+L_A1 : Ns+1+L_A1, :);           % WM(n,:) = w(n) côté MC

outdir = fullfile('..','..','GEI1064_EquipeXX_Preuve','01_CSV');
figdir = fullfile('..','..','figures');
if ~exist(outdir,'dir'), mkdir(outdir); end
if ~exist(figdir,'dir'), mkdir(figdir); end
n = (1:Ns).';

% --- A1_LMS_signals.csv ---
T = table(n, x, d, R.y_ref, yM, R.y_ref-yM, abs(R.y_ref-yM), ...
          R.e_ref, eM, R.e_ref-eM, abs(R.e_ref-eM), ...
  'VariableNames', {'n','x_in','d_reference','y_matlab','y_mc','dy','abs_dy', ...
                    'e_matlab','e_mc','de','abs_de'});
writetable(T, fullfile(outdir,'A1_LMS_signals.csv'));

% --- A1_LMS_weights.csv (2000 lignes, 5 poids MATLAB + 5 poids MC) ---
W = array2table([n R.W_ref WM abs(R.W_ref-WM)], 'VariableNames', ...
  {'n','w0_matlab','w1_matlab','w2_matlab','w3_matlab','w4_matlab', ...
       'w0_mc','w1_mc','w2_mc','w3_mc','w4_mc', ...
       'abs_dw0','abs_dw1','abs_dw2','abs_dw3','abs_dw4'});
writetable(W, fullfile(outdir,'A1_LMS_weights.csv'));

% --- Métriques (sections 2.3, 4.5, 4.6) ---
dy = R.y_ref - yM;  de = R.e_ref - eM;  dW = R.W_ref - WM;
m.Emax_y = max(abs(dy)); m.MAE_y = mean(abs(dy)); m.MSE_y = mean(dy.^2);
m.Emax_e = max(abs(de)); m.MSE_e = mean(de.^2);
m.Ewk_max = max(abs(dW)); m.Ew_max = max(abs(dW(:)));
m.MSE_start = mean(eM(1:200).^2); m.MSE_ss = mean(eM(1801:2000).^2);
m.Ge = 10*log10(m.MSE_start/m.MSE_ss);
m.w_final_matlab = R.W_ref(end,:); m.w_final_mc = WM(end,:);
m.L_A1 = L_A1;
save('A1_metrics.mat','-struct','m');
disp(m);

% --- Figure 1 : d(n), y_MATLAB(n), y_MC(n) ---
f1 = figure; plot(n, d, 'k.', 'MarkerSize', 4); hold on;
plot(n, R.y_ref, 'b'); plot(n, yM, 'r--');
xlim([1 300]); grid on; xlabel('n'); ylabel('amplitude');
legend('d(n)','y_{MATLAB}(n)','y_{MC}(n)');
title(sprintf('A1 : sortie estimée (300 premiers échantillons), E_{max,y} = %.1e', m.Emax_y));
saveas(f1, fullfile(figdir,'A1_fig1_output.png'));

% --- Figure 2 : e_MATLAB(n), e_MC(n) ---
f2 = figure; plot(n, R.e_ref, 'b'); hold on; plot(n, eM, 'r--'); grid on;
xlabel('n'); ylabel('e(n)'); legend('e_{MATLAB}(n)','e_{MC}(n)');
title(sprintf('A1 : erreur LMS, E_{max,e} = %.1e', m.Emax_e));
saveas(f2, fullfile(figdir,'A1_fig2_error.png'));

% --- Figure 3 : erreur quadratique, moyenne glissante sur 50 échantillons ---
f3 = figure; plot(n, movmean(R.e_ref.^2,50), 'b'); hold on;
plot(n, movmean(eM.^2,50), 'r--');
xline(200,':k','fin fenêtre start'); xline(1801,':k','début fenêtre ss');
grid on; xlabel('n'); ylabel('moyenne glissante de e^2(n) (50 éch.)');
legend('MATLAB','MC');
title(sprintf('A1 : convergence, G_e = %.2f dB', m.Ge));
saveas(f3, fullfile(figdir,'A1_fig3_mse.png'));

% --- Figure 4 : trajectoires w0..w4 ---
f4 = figure; plot(n, R.W_ref, '-'); hold on; plot(n, WM, 'k:'); grid on;
xlabel('n'); ylabel('w_k(n)');
legend('w_0','w_1','w_2','w_3','w_4','MC (pointillés)','Location','eastoutside');
title(sprintf('A1 : trajectoires des poids, E_{w,max} = %.1e', m.Ew_max));
saveas(f4, fullfile(figdir,'A1_fig4_weights.png'));

fprintf('CSV -> %s\nFigures -> %s\n', outdir, figdir);