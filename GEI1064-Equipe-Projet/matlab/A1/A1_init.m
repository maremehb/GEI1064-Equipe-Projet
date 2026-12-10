% A1_init.m — à lancer avant chaque simulation de A1_LMS.slx
S  = load(fullfile('..','..','data','inputs','dataset.mat'));
Ns = S.Ns;  x = S.x;  d = S.d;  mu = 0.25;
n  = (0:Ns-1).';
x_in = [n x];
d_in = [n d];
fprintf('A1 init OK : Ns = %d, mu = %.2f\n', Ns, mu);