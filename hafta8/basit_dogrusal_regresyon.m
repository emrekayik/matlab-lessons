clc;clear all;close all;
pkg load statistics;

load carsmall
X=Horsepower;
Y=MPG;
indeks=~isnan(X) & ~isnan(Y);
X=X(indeks);
Y=Y(indeks);
if length(Y) < 3
    error('Basit regresyon için yeterli gözlem yok (NaN temizliği sonrası n = %d).', length(Y));
end
scatter(X,Y,'filled');
hold on;

meanX=mean(X);
meanY=mean(Y);
n=length(X);

sxy = sum((X-meanX).*(Y-meanY));
sx = sqrt(sum((X-meanX).^2));
sy = sqrt(sum((Y-meanY).^2));
if sx == 0 || sy == 0
    error('X veya Y sabit (değişkenlik sıfır); korelasyon ve eğim tanımsız.');
end
r  = sxy/(sx*sy);

b1tah = sxy/sx^2;
b0tah=meanY-b1tah*meanX;
Ytah = b0tah+b1tah*X;
plot(X,Ytah,'r');
shg;

ssr = sum((Ytah-meanY).^2);
sse = sum((Y-Ytah).^2);
sst = sy^2

msr = ssr/1;
mse = sse/(n-2);
Fh = msr/mse;
R2 = ssr/sst;

disp(Fh)

F_kritik = finv(0.95, 1, n-2);
fprintf('F Tablo (Kritik) Değeri: %f\n', F_kritik);
	if(Fh>F_kritik)
        printf("Hipotez reddedilir\n")
    else
        printf("Hipotez reddedilemez\n")
    end;

% model anlamlı ancak modelin uyumluluğu iyi değil

[TAB,STATS] = fitlm(X,Y,"linear");
TAB

SEb0 = sqrt(mse*(1/n + meanX^2/sum((X-meanX).^2)));
tb0 = b0tah/SEb0;

SEb1 = sqrt(mse/sum((X-meanX).^2));
tb1 = b1tah/SEb1;

tb0
tb1
