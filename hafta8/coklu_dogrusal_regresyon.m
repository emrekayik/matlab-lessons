clc;clear all;close all;
pkg load statistics;

load carsmall
x1=Horsepower;
x2=Weight;
Y=MPG;
indeks=~isnan(x1) & ~isnan(x2) & ~isnan(Y);
x1=x1(indeks);
x2=x2(indeks);
Y=Y(indeks);
n = length(Y);
if n < 4
    error('Çoklu regresyon için yeterli gözlem yok (NaN temizliği sonrası n = %d).', n);
end
X=[ones(n,1) x1 x2];

% X'*X tekil ise inv() sessizce Inf/NaN üretir; önce koşul sayısını kontrol ediyoruz.
XtX = X' * X;
kosul = rcond(XtX);
if ~isfinite(kosul) || kosul < eps
    error('X''X matrisi tekil veya kötü koşullu (rcond = %g); katsayılar tahmin edilemez.', kosul);
end

meanX1 = mean(X(:,2));
meanX2 = mean(X(:,3));
meanY = mean(Y);

sxy1 = sum((X(:,2)-meanX1).*(Y-meanY));
sxy2 = sum((X(:,3)-meanX2).*(Y-meanY));

sx1 = sqrt(sum((X(:,2)-meanX1).^2));
sx2 = sqrt(sum((X(:,3)-meanX2).^2));
sy = sqrt(sum((Y-meanY).^2));
r1  = sxy1/(sx1*sy);
r2  = sxy2/(sx2*sy);
r12 = sxy1/(sx1*sx2);

Btah = XtX \ (X' * Y);
Ytah = X*Btah;

SSR = sum((Ytah-meanY).^2);
SSE = sum((Y-Ytah).^2);
SST = sum((Y-meanY).^2);

MSR = SSR/1;MSE = SSE/(n-2);
Fh = MSR/MSE;
R2 = SSR/SST;

Ftablo = finv(0.95,1,n-2);

if Fh>Ftablo
    printf("model anlamlıdır\n")
else
    printf("model anlamlı değildir\n")
end
A = inv(XtX);
SEb0 = sqrt(MSE*A(1,1));
SEb1 = sqrt(MSE*A(2,2));
SEb2 = sqrt(MSE*A(3,3));

tb0 = Btah(1)/SEb0;
tb1 = Btah(2)/SEb1;
tb2 = Btah(3)/SEb2;


