clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics');

load carsmall
[x1, x2, Y] = nan_temizle(Horsepower, Weight, MPG);
n = length(Y);
X=[ones(n,1) x1 x2];

r1  = korelasyon(x1, Y);
r2  = korelasyon(x2, Y);
r12 = korelasyon(x1, x2);

Btah = inv(X'*X)*X'*Y;
Ytah = X*Btah;

ozet = regresyon_ozet(Y, Ytah, 2);
f_testi_yazdir(ozet);

[t, SE] = katsayi_t_testi(X, Btah, ozet.MSE);
tb0 = t(1)
tb1 = t(2)
tb2 = t(3)
