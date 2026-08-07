clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics');

% a=10, b=3 olan n=1000 rasgele örneklem Weibull(a,b)
% Weibull dağılımı için  örneklem dağılım fonk
% üstel, weibull karşılaştırması

n=1000;
a=10;
b=3;
x=wblrnd(a,b,1,n);
y=sort(x);

[F,xx, Falt, Fust]=ecdf(x);

figure
title("örneklem dağ fonk ve ol. dağ. dağ fonk")
stairs(xx,F);
hold on
plot(xx,Falt);
plot(xx, Fust);

Ustel=fitdist(x, 'Exponential');
Weibul=fitdist(x, 'Weibull');


% üstel dağılım
Fu=expcdf(xx,Ustel.mean);
plot(xx,Fu);

% weibull dağılım
Fw=wblcdf(xx,Weibul.param(1),Weibul.param(2));
plot(xx,Fw);

legend('örn dağ', 'Falt', 'Fust', 'üstel', 'weibull', 'Location', 'southeast');
shg;




