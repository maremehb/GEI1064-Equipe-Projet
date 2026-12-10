% chapter11_precision.m — Section 9, partie 2 : configurations P0 / P1 / P2
% Émulateur bit-exact de l'architecture A3 (= algorithme A2 : RLA D1=5, D2=3, LA=3)
% en virgule fixe, avec allocation des bits entiers PAR GROUPE (issue de chapter11_analysis).
%   P0 : 16 bits   P1 : 14 bits (TRUNC et ROUND)   P2 : 12 bits
%   Chaque configuration est évaluée en WRAP et en SATURATION, avec comptage des overflows.
% Prérequis : avoir lancé chapter11_analysis.m (crée A3_HIGH_PRECISION.mat).
% Produit dans 01_CSV/ : chapter11_signal_formats.csv, chapter11_precision.csv
clear; clc; close all;

here = fileparts(mfilename('fullpath'));
root = here;
while ~exist(fullfile(root,'data','inputs','dataset.mat'),'file')
    parent = fileparts(root);
    if strcmp(parent, root), error('dataset.mat introuvable au-dessus de %s', here); end
    root = parent;
end
S  = load(fullfile(root,'data','inputs','dataset.mat'));
HP = load(fullfile(here,'A3_HIGH_PRECISION.mat'));
x = S.x(:); d = S.d(:); Ns = S.Ns; N = S.N;
outdir = fullfile(root,'GEI1064_EquipeXX_Preuve','01_CSV');
figdir = fullfile(root,'figures');
if ~exist(outdir,'dir'), mkdir(outdir); end
if ~exist(figdir,'dir'), mkdir(figdir); end

%% Bits entiers par groupe (signe inclus), issus de chapter11_wordlength_decision.csv
% Les accumulateurs FIR (a, y) gardent 1 bit de garde entier : I = 2 + 1.
Igrp = struct('x',2, 'd',2, 'p',2, 'acc',3, 'e',1, 'mue',0, 'g',0, 'dw',0, 'w',2);
grpnames = fieldnames(Igrp);

%% Configurations : {nom, largeur W, arrondi, décalage des bits entiers}
% P1_TIGHT = test de contrainte : 1 bit entier de MOINS dans chaque groupe (I-1),
% pour provoquer des overflows et comparer WRAP et SAT (section 9.7).
cfgs = { 'P0',       16, 'TRUNC',  0;
         'P1_TRUNC', 14, 'TRUNC',  0;
         'P1_ROUND', 14, 'ROUND',  0;
         'P2',       12, 'TRUNC',  0;
         'P1_TIGHT', 14, 'ROUND', -1 };
ovfmodes = {'WRAP','SAT'};

% Référence HP
yH = HP.y_HP; eH = HP.e_HP; WH = HP.W_HP;
MSEss_HP = mean(eH(1801:2000).^2);

%% Formats -> chapter11_signal_formats.csv
F = {};
for c = 1:size(cfgs,1)
    for m = 1:numel(ovfmodes)
        for g = 1:numel(grpnames)
            I = max(0, Igrp.(grpnames{g}) + cfgs{c,4});
            Wl = cfgs{c,2} + (strcmp(grpnames{g},'acc'));   % accumulateur : W + 1 bit de garde
            F(end+1,:) = {cfgs{c,1}, grpnames{g}, Wl, Wl - I, 'signed', cfgs{c,3}, ovfmodes{m}}; %#ok<AGROW>
        end
    end
end
write_csv(fullfile(outdir,'chapter11_signal_formats.csv'), ...
    {'configuration','signal_group','word_length','fractional_bits','signed', ...
     'rounding_mode','overflow_mode'}, F);

%% Simulations
R = {}; res = struct();
fprintf('%-9s %-5s %4s %7s %10s %9s %10s %10s %10s %7s %s\n', ...
  'config','ovf','W','N_ovf','MSE_y','SNRq_dB','Ew_max','MSE_ss','MSEss/HP','Ge_dB','overflows par groupe');
for c = 1:size(cfgs,1)
    for m = 1:numel(ovfmodes)
        name = cfgs{c,1}; Wd = cfgs{c,2}; rnd = cfgs{c,3}; ovf = ovfmodes{m};
        fmt = struct();
        for g = 1:numel(grpnames)
            I  = max(0, Igrp.(grpnames{g}) + cfgs{c,4});
            Wl = Wd + strcmp(grpnames{g},'acc');
            fmt.(grpnames{g}) = struct('W', Wl, 'F', Wl - I);
        end
        [yP, eP, WP, nov] = rla_fixed(x, d, fmt, rnd, ovf, N, Ns);

        qy   = yH - yP;
        MSEy = mean(qy.^2);
        SNRq = 10*log10(sum(yH.^2) / max(sum(qy.^2), realmin));
        MSEe = mean((eH - eP).^2);
        Ewmx = max(max(abs(WH - WP)));
        dwf  = norm(WH(end,:) - WP(end,:));
        Mst  = mean(eP(1:200).^2); Mss = mean(eP(1801:2000).^2);
        Ge   = 10*log10(Mst/Mss);
        Novf = sum(struct2array_(nov));
        stable  = all(isfinite(WP(:))) && max(abs(WP(:))) < 2;
        conv_ok = stable && (Mss <= 1.10*MSEss_HP);
        ovtxt = ovf_text(nov);

        fprintf('%-9s %-5s %4d %7d %10.3e %9.2f %10.3e %10.3e %10.3f %7.2f %s\n', ...
            name, ovf, Wd, Novf, MSEy, SNRq, Ewmx, Mss, Mss/MSEss_HP, Ge, ovtxt);
        R(end+1,:) = {name, rnd, ovf, Wd, Novf, ovtxt, MSEy, SNRq, MSEe, Ewmx, dwf, ...
                      Mst, Mss, Ge, double(stable), double(conv_ok)}; %#ok<AGROW>
        key = sprintf('%s_%s', name, ovf);
        res.(key) = struct('y',yP,'e',eP,'W',WP,'nov',nov,'fmt',fmt);
    end
end
fprintf('HP : MSE_ss = %.4e | Ge = %.2f dB\n', MSEss_HP, 10*log10(mean(eH(1:200).^2)/MSEss_HP));

write_csv(fullfile(outdir,'chapter11_precision.csv'), ...
    {'configuration','rounding_mode','overflow_mode','word_length','N_overflow', ...
     'overflow_by_group','MSE_y','SNR_q_dB','MSE_e','Ew_max','w_final_error_norm', ...
     'MSE_start','MSE_ss','Ge_dB','stable','convergence_ok'}, R);
save(fullfile(here,'chapter11_precision_results.mat'),'res','cfgs','Igrp');

%% Figures
f = figure; hold on; grid on;
plot(movmean(eH.^2,50),'k','LineWidth',1.5);
leg = {'HP'};
for c = 1:4
    k = sprintf('%s_WRAP', cfgs{c,1});
    plot(movmean(res.(k).e.^2,50)); leg{end+1} = strrep(cfgs{c,1},'_','\_'); %#ok<AGROW>
end
legend(leg); xlabel('n'); ylabel('moyenne glissante e^2 (50)');
title('Chapitre 11 : convergence HP vs P0/P1/P2 (WRAP)');
saveas(f, fullfile(figdir,'ch11_convergence_P.png'));

f = figure; snr = cell2mat(R(strcmp(R(:,3),'WRAP'),8));
bar(snr(1:4)); grid on; set(gca,'XTickLabel',strrep(cfgs(1:4,1),'_','\_'));
ylabel('SNR_q (dB)'); title('Chapitre 11 : SNR de quantification de la sortie');
saveas(f, fullfile(figdir,'ch11_snrq.png'));

% Test de contrainte : WRAP vs SAT
f = figure; hold on; grid on;
plot(movmean(eH.^2,50),'k','LineWidth',1.5);
plot(movmean(res.P1_TIGHT_WRAP.e.^2,50),'r');
plot(movmean(res.P1_TIGHT_SAT.e.^2,50),'b--');
legend('HP','P1\_TIGHT WRAP','P1\_TIGHT SAT'); xlabel('n'); ylabel('moyenne glissante e^2 (50)');
title('Test de contrainte (I-1) : wrap-around vs saturation');
saveas(f, fullfile(figdir,'ch11_wrap_vs_sat.png'));

fprintf('\nCSV écrits dans %s\n', outdir);

%% =====================================================================
function [y, e, W, nov] = rla_fixed(x, d, fmt, rnd, ovf, N, Ns)
% Algorithme A2/A3 avec quantification à chaque noeud (ordre des opérations du matériel).
D1 = 5; D2 = 3; mu = 0.25;
nov = struct('x',0,'d',0,'p',0,'acc',0,'e',0,'mue',0,'g',0,'dw',0,'w',0);
[xq, k] = Q(x, fmt.x, rnd, ovf); nov.x = k;
[dq, k] = Q(d, fmt.d, rnd, ovf); nov.d = k;
U = zeros(Ns,N); xv = zeros(N,1);
for n = 1:Ns, xv = [xq(n); xv(1:N-1)]; U(n,:) = xv.'; end
W = zeros(Ns,N); y = zeros(Ns,1); e = zeros(Ns,1); G = zeros(Ns,N);
for n = 1:Ns
    if n-D2 >= 1, wold = W(n-D2,:); else, wold = zeros(1,N); end
    % FIR : produits puis chaîne d'additions (accumulateur)
    [p, k] = Q(wold .* U(n,:), fmt.p, rnd, ovf); nov.p = nov.p + k;
    acc = p(1);
    for t = 2:N
        [acc, k] = Q(acc + p(t), fmt.acc, rnd, ovf); nov.acc = nov.acc + k;
    end
    y(n) = acc;
    [e(n), k] = Q(dq(n) - y(n), fmt.e, rnd, ovf); nov.e = nov.e + k;
    % Mise à jour RLA : mu*e(n-D1)*U(n-D1), somme de 3 termes, stockage D2
    if n-D1 >= 1, eD = e(n-D1); uD = U(n-D1,:); else, eD = 0; uD = zeros(1,N); end
    [mue, k] = Q(mu*eD, fmt.mue, rnd, ovf);     nov.mue = nov.mue + k;
    [G(n,:), k] = Q(mue*uD, fmt.g, rnd, ovf);   nov.g = nov.g + k;
    g1 = zeros(1,N); g2 = zeros(1,N);
    if n-1 >= 1, g1 = G(n-1,:); end
    if n-2 >= 1, g2 = G(n-2,:); end
    [s, k1] = Q(G(n,:) + g1, fmt.dw, rnd, ovf);
    [s, k2] = Q(s + g2,      fmt.dw, rnd, ovf); nov.dw = nov.dw + k1 + k2;
    [W(n,:), k] = Q(wold + s, fmt.w, rnd, ovf); nov.w = nov.w + k;
end
end

function [v, nov] = Q(v, f, rnd, ovf)
% Quantification signée Fix_W_F : arrondi (TRUNC = vers -inf, ROUND = au plus proche,
% égalité loin de zéro) puis gestion du dépassement (WRAP complément à 2 ou SAT).
s = 2^f.F;
switch rnd
    case 'TRUNC', k = floor(v*s);
    case 'ROUND', k = round(v*s);
end
kmin = -2^(f.W-1); kmax = 2^(f.W-1) - 1;
out  = (k < kmin) | (k > kmax);
nov  = sum(out(:));
if nov > 0
    switch ovf
        case 'WRAP', k = mod(k - kmin, 2^f.W) + kmin;
        case 'SAT',  k = min(max(k, kmin), kmax);
    end
end
v = k / s;
end

function a = struct2array_(st)
c = struct2cell(st); a = [c{:}];
end

function t = ovf_text(nov)
fn = fieldnames(nov); parts = {};
for i = 1:numel(fn)
    if nov.(fn{i}) > 0, parts{end+1} = sprintf('%s:%d', fn{i}, nov.(fn{i})); end %#ok<AGROW>
end
if isempty(parts), t = 'aucun'; else, t = strjoin(parts, ' '); end
end

function write_csv(fname, header, C)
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
