clc; clear all; close all;
pkg load statistics;
pkg load optim;

load fisheriris;

Y = meas(1:50,1);
X = meas(1:50,2);

indeks=~isnan(X) & ~isnan(Y);
X=X(indeks);
Y=Y(indeks);
scatter(X,Y,'m','filled');
hold on;

meanX=mean(X);
meanY=mean(Y);
n=length(X);

sxy = sum((X-meanX).*(Y-meanY));
sx = sqrt(sum((X-meanX).^2));
sy = sqrt(sum((Y-meanY).^2));
r  = sxy/(sx*sy);

b1tah = sxy/sx^2;
b0tah=meanY-b1tah*meanX;
Ytah = b0tah+b1tah*X;
plot(X,Ytah,'r', 'linewidth',2);

% polinomial model
parpol = polyfit(X,Y,2);
ytah = polyval(parpol,X);
plot(X,ytah,'g', 'linewidth',2);

% kuvvet modeli
kuvmfonk1 = @(p, x) p(1) * (x.^p(2));
pbas1 = [4; 0.1];
beta1 = lsqcurvefit(kuvmfonk1, pbas1, X, Y);
ytah2_plot = kuvmfonk1(beta1, X);
plot(X, ytah2_plot, "b", "linewidth", 2);
legend('data','dogrusal','polinom','kuvvet');

