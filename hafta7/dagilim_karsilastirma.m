clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics');

n=1000;
x=exprnd(10,1,n);
y=sort(x);

[F, xx]=ecdf(x);

figure
stairs(xx,F);
title("örneklem dağ fonk ve ol. dağ. dağ fonk")
plot(xx,F);
hold on
% normal dağılım
Fn = normcdf(xx, mean(x), std(x));
plot(xx,Fn);
% üstel dağılım
Fu=expcdf(xx,mean(x),std(x));
plot(xx,Fu);
legend('ECDF', 'Normal CDF', 'Üstel CDF', 'Location', 'southeast');
shg;

