% A2_export.m — CSV + figures A2 (après A2_RLA_reference, simulation Stop time = Ns+3, A2_check)
R  = load('A2_ref.mat');  R1 = load(fullfile('..','A1','A1_ref.mat'));
S  = load(fullfile('..','..','data','inputs','dataset.mat'));
x = S.x; d = S.d; Ns = S.Ns; n = (1:Ns).';
yM = y_mc(1+L_A2:Ns+L_A2);  eM = e_mc(1+L_A2:Ns+L_A2);
WM = w_mc(1+3+L_A2:Ns+3+L_A2,:);                 % w_mc(n) = W(n-3)

outdir = fullfile('..','..','GEI1064_EquipeXX_Preuve','01_CSV');
figdir = fullfile('..','..','figures');
if ~exist(outdir,'dir'), mkdir(outdir); end
if ~exist(figdir,'dir'), mkdir(figdir); end
tag = 'A2_RLA_D1_5_D2_3';

writetable(table(n, x, d, R.y_ref, yM, R.y_ref-yM, abs(R.y_ref-yM), ...
    R.e_ref, eM, R.e_ref-eM, abs(R.e_ref-eM), 'VariableNames', ...
    {'n','x_in','d_reference','y_matlab','y_mc','dy','abs_dy','e_matlab','e_mc','de','abs_de'}), ...
    fullfile(outdir,[tag '_signals.csv']));
writetable(array2table([n R.W_ref WM abs(R.W_ref-WM)], 'VariableNames', ...
    {'n','w0_matlab','w1_matlab','w2_matlab','w3_matlab','w4_matlab', ...
     'w0_mc','w1_mc','w2_mc','w3_mc','w4_mc', ...
     'abs_dw0','abs_dw1','abs_dw2','abs_dw3','abs_dw4'}), ...
    fullfile(outdir,[tag '_weights.csv']));

dy = R.y_ref-yM; de = R.e_ref-eM; dW = R.W_ref-WM;
m.Emax_y = max(abs(dy)); m.MAE_y = mean(abs(dy)); m.MSE_y = mean(dy.^2);
m.Emax_e = max(abs(de)); m.MSE_e = mean(de.^2);
m.Ewk_max = max(abs(dW)); m.Ew_max = max(abs(dW(:)));
m.MSE_start = mean(eM(1:200).^2); m.MSE_ss = mean(eM(1801:2000).^2);
m.Ge = 10*log10(m.MSE_start/m.MSE_ss);
m.dW_A1A2 = norm(R1.W_ref(end,:) - WM(end,:));
m.L_A2 = L_A2; m.D1 = 5; m.D2 = 3; m.LA = 3;
save('A2_metrics.mat','-struct','m'); disp(m);

f = figure; plot(n,d,'k.','MarkerSize',4); hold on; plot(n,R.y_ref,'b'); plot(n,yM,'r--');
xlim([1 300]); grid on; legend('d(n)','y_{MATLAB}','y_{MC}'); xlabel('n');
title(sprintf('A2 : sortie (300 premiers), E_{max,y} = %.1e', m.Emax_y));
saveas(f, fullfile(figdir,'A2_fig1_output.png'));

f = figure; plot(n,R.e_ref,'b'); hold on; plot(n,eM,'r--'); grid on;
legend('e_{MATLAB}','e_{MC}'); xlabel('n'); title(sprintf('A2 : erreur, E_{max,e} = %.1e', m.Emax_e));
saveas(f, fullfile(figdir,'A2_fig2_error.png'));

f = figure; plot(n,movmean(R1.e_ref.^2,50),'Color',[.6 .6 .6]); hold on;
plot(n,movmean(R.e_ref.^2,50),'b'); plot(n,movmean(eM.^2,50),'r--');
xline(200,':k'); xline(1801,':k'); grid on; xlabel('n');
legend('A1 (référence)','A2 MATLAB','A2 MC');
title(sprintf('A2 : convergence, G_e = %.2f dB (A1 : %.2f dB)', m.Ge, ...
      10*log10(mean(R1.e_ref(1:200).^2)/mean(R1.e_ref(1801:2000).^2))));
saveas(f, fullfile(figdir,'A2_fig3_mse.png'));

f = figure; plot(n,R.W_ref); hold on; plot(n,WM,'k:'); grid on; xlabel('n');
legend('w_0','w_1','w_2','w_3','w_4','MC','Location','eastoutside');
title(sprintf('A2 : poids, E_{w,max} = %.1e, \\Deltaw_{A1,A2} = %.3f', m.Ew_max, m.dW_A1A2));
saveas(f, fullfile(figdir,'A2_fig4_weights.png'));