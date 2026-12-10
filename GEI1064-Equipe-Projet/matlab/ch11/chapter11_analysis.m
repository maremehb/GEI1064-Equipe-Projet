% chapter11_analysis.m — Section 9 (Chapitre 11 Parhi) : analyse statistique des noeuds
% Partie 1 : référence haute précision, moyenne/variance/covariance, dynamique,
%            décision bits entiers par groupe de noeuds.
% Architecture analysée : A3 = A2 (relaxed look-ahead D1=5, D2=3, LA=3), même algorithme.
% Produit dans 01_CSV/ :
%   chapter11_statistics.csv, chapter11_covariance.csv,
%   chapter11_signal_ranges.csv, chapter11_wordlength_decision.csv
% et A3_HIGH_PRECISION.mat (référence numérique HP).
clear; clc; close all;

here   = fileparts(mfilename('fullpath'));
root   = fullfile(here,'..','..');
S      = load(fullfile(root,'data','inputs','dataset.mat'));
x = S.x(:); d = S.d(:); Ns = S.Ns; N = S.N;
mu = 0.25; D1 = 5; D2 = 3; LA = 3;
delta = 4;            % facteur de sécurité statistique (marge de 4 sigma), voir rationale
outdir = fullfile(root,'GEI1064_EquipeXX_Preuve','01_CSV');
if ~exist(outdir,'dir'), mkdir(outdir); end

%% 1) Référence haute précision A3_HIGH_PRECISION (double) avec tous les noeuds internes
U = zeros(Ns,N); xv = zeros(N,1);
for n = 1:Ns, xv = [x(n); xv(1:N-1)]; U(n,:) = xv.'; end

W   = zeros(Ns,N);      % w_k(n)   : poids après mise à jour
Wd  = zeros(Ns,N);      % w_k(n-3) : poids utilisés par le FIR (sortie stockage D2)
P   = zeros(Ns,N);      % p_k = w_k(n-3) * x(n-k)        (produits FIR)
A   = zeros(Ns,N-1);    % accumulations partielles FIR a1..a4 (a4 = y)
y   = zeros(Ns,1); e = zeros(Ns,1);
eD  = zeros(Ns,1);      % e(n-D1)
mue = zeros(Ns,1);      % mu*e(n-D1)
G   = zeros(Ns,N);      % g_k = mu*e(n-D1)*x(n-D1-k)      (produits de gradient)
Sk  = zeros(Ns,N);      % s_k = g_k(n)+g_k(n-1)+g_k(n-2)  (incréments Delta w_k, termes RLA)

for n = 1:Ns
    if n-D2 >= 1, wold = W(n-D2,:); else, wold = zeros(1,N); end
    Wd(n,:) = wold;
    P(n,:)  = wold .* U(n,:);
    acc = P(n,1);
    for k = 2:N, acc = acc + P(n,k); A(n,k-1) = acc; end
    y(n) = acc;
    e(n) = d(n) - y(n);
    if n-D1 >= 1, eD(n) = e(n-D1); uD = U(n-D1,:); else, eD(n) = 0; uD = zeros(1,N); end
    mue(n)  = mu * eD(n);
    G(n,:)  = mue(n) * uD;
    s = G(n,:);
    for i = 1:LA-1
        if n-i >= 1, s = s + G(n-i,:); end
    end
    Sk(n,:) = s;
    W(n,:)  = wold + s;
end
y_HP = y; e_HP = e; W_HP = W;
save(fullfile(here,'A3_HIGH_PRECISION.mat'),'y_HP','e_HP','W_HP','P','A','eD','mue','G','Sk','Wd');

% Contrôle : doit coincider avec la référence A2 si elle existe
refA2 = fullfile(root,'matlab','A2','A2_ref.mat');
if exist(refA2,'file')
    R2 = load(refA2);
    fprintf('Contrôle HP vs A2_ref : max|dy| = %.2e, max|dW| = %.2e\n', ...
            max(abs(R2.y_ref - y_HP)), max(max(abs(R2.W_ref - W_HP))));
end

%% 2) Vecteur de noeuds z(n) et groupes
names  = {'x','d','y','e','mu_e', ...
          'p0','p1','p2','p3','p4', ...
          'a1','a2','a3', ...
          'g0','g1','g2','g3','g4', ...
          'dw0','dw1','dw2','dw3','dw4', ...
          'w0','w1','w2','w3','w4'};
Z      = [x d y e mue P A(:,1:3) G Sk W];
groups = {'input_x','input_d','fir_output_y','error_e','mu_e', ...
          'fir_products_p','fir_products_p','fir_products_p','fir_products_p','fir_products_p', ...
          'fir_accum_a','fir_accum_a','fir_accum_a', ...
          'gradient_g','gradient_g','gradient_g','gradient_g','gradient_g', ...
          'increment_dw','increment_dw','increment_dw','increment_dw','increment_dw', ...
          'weights_w','weights_w','weights_w','weights_w','weights_w'};
nz = numel(names);

%% 3) Moyenne, variance, covariance, corrélation (section 9.3)
zbar = mean(Z,1);
Kz   = cov(Z);                       % normalisation 1/(Ns-1)
sig2 = diag(Kz).';
sig  = sqrt(sig2);
Rz   = Kz ./ (sig.' * sig);          % corrélation normalisée
zmin = min(Z,[],1); zmax = max(Z,[],1); zabs = max(abs(Z),[],1);

C = cell(nz, 8);
for i = 1:nz
    C(i,:) = {names{i}, groups{i}, zbar(i), sig2(i), sig(i), zmin(i), zmax(i), zabs(i)};
end
write_csv(fullfile(outdir,'chapter11_statistics.csv'), ...
    {'signal','group','mean','variance','std','min','max','max_abs'}, C);

C = cell(nz*nz, 4); r = 0;
for i = 1:nz
    for j = 1:nz
        r = r + 1; C(r,:) = {names{i}, names{j}, Kz(i,j), Rz(i,j)};
    end
end
write_csv(fullfile(outdir,'chapter11_covariance.csv'), ...
    {'row_signal','column_signal','covariance','correlation'}, C);

%% 4) Dynamique (section 9.5)
C = cell(nz, 5);
for i = 1:nz, C(i,:) = {names{i}, groups{i}, zmin(i), zmax(i), zabs(i)}; end
write_csv(fullfile(outdir,'chapter11_signal_ranges.csv'), ...
    {'signal','group','min','max','max_abs'}, C);

%% 5) Décision bits entiers par groupe (section 9.4)
% Convention Model Composer : Fix_W_F signé, I = W - F bits entiers SIGNE INCLUS,
% plage [-2^(I-1), 2^(I-1) - 2^-F]. Il faut A_design < 2^(I-1) => I = floor(log2(A)) + 2.
% Model Composer impose 0 <= F <= W, donc I >= 0 (I = 0 => plage [-0.5, 0.5)).
Wref = 16;                                     % largeur de référence P0 pour le tableau
ug = unique(groups, 'stable');
C = cell(numel(ug), 10);
fprintf('\n%-16s %10s %10s %10s %10s %4s\n','groupe','std','max_abs','delta*std','A_design','I');
for g = 1:numel(ug)
    idx   = strcmp(groups, ug{g});
    gvar  = max(sig2(idx));  gstd = max(sig(idx));  gabs = max(zabs(idx));
    Ades  = max(gabs, delta*gstd);
    I     = max(0, floor(log2(Ades)) + 2);
    F     = Wref - I;
    if gabs >= delta*gstd
        why = sprintf('pic observe domine (max_abs=%.3g >= %g*std); I=%d couvre +/-%g', gabs, delta, I, 2^(I-1));
    else
        why = sprintf('marge %g*std domine (%.3g > max_abs); I=%d couvre +/-%g', delta, delta*gstd, I, 2^(I-1));
    end
    C(g,:) = {ug{g}, gvar, gstd, gabs, delta, Ades, I, Wref, F, why};
    fprintf('%-16s %10.4g %10.4g %10.4g %10.4g %4d\n', ug{g}, gstd, gabs, delta*gstd, Ades, I);
end
write_csv(fullfile(outdir,'chapter11_wordlength_decision.csv'), ...
    {'signal_group','variance','std','max_abs','delta','design_amplitude', ...
     'integer_bits','total_bits','fractional_bits','rationale'}, C);

%% 6) Figures
figdir = fullfile(root,'figures'); if ~exist(figdir,'dir'), mkdir(figdir); end
f = figure; imagesc(Rz, [-1 1]); colorbar; axis square;
set(gca,'XTick',1:nz,'XTickLabel',names,'YTick',1:nz,'YTickLabel',names);
try, xtickangle(90); catch, end
title('Chapitre 11 : corrélation normalisée des noeuds z(n)');
saveas(f, fullfile(figdir,'ch11_correlation.png'));

f = figure; bar(log2(max(zabs, delta*sig))); grid on;
set(gca,'XTick',1:nz,'XTickLabel',names); try, xtickangle(90); catch, end
ylabel('log_2(A_{design})'); title('Dynamique des noeuds : log_2 de l''amplitude de conception');
saveas(f, fullfile(figdir,'ch11_dynamic_range.png'));

fprintf('\nCSV écrits dans %s\n', outdir);

%% ---------------------------------------------------------------------
function write_csv(fname, header, C)
% Écrit un CSV à partir d'un cell array (nombres ou textes), compatible MATLAB/Octave.
fid = fopen(fname, 'w');
fprintf(fid, '%s\n', strjoin(header, ','));
for r = 1:size(C,1)
    parts = cell(1, size(C,2));
    for c = 1:size(C,2)
        v = C{r,c};
        if ischar(v), parts{c} = ['"' strrep(v,'"','''') '"'];
        else,         parts{c} = sprintf('%.10g', v);
        end
    end
    fprintf(fid, '%s\n', strjoin(parts, ','));
end
fclose(fid);
end
