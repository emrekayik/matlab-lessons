clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics');

load carsmall
[X, Y] = nan_temizle(Horsepower, MPG);
scatter(X,Y,'filled');
hold on;

meanX=mean(X);
meanY=mean(Y);
n=length(X);

r = korelasyon(X, Y);

b1tah = sum((X-meanX).*(Y-meanY))/sum((X-meanX).^2);
b0tah = meanY-b1tah*meanX;
Ytah = b0tah+b1tah*X;
plot(X,Ytah,'r');
shg;

ozet = regresyon_ozet(Y, Ytah, 1);
f_testi_yazdir(ozet);

% model anlamlı ancak modelin uyumluluğu iyi değil

[TAB,STATS] = fitlm(X,Y,"linear");
TAB

[t, SE] = katsayi_t_testi([ones(n,1) X], [b0tah; b1tah], ozet.MSE);
tb0 = t(1)
tb1 = t(2)
