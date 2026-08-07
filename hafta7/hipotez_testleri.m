clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics');

n=100;
x=normrnd(170,5,n,1);
stx=(x-mean(x))/std(x);
jbtest(stx);


kolmogorov_smirnov_test(stx, 'normal');
adtest(stx);

% hipotez testleri
% jbtest
% kstest
% adtest

% temel istatistikler(adım adım mean, std hesaplama)
% grafikler
% dağılıma uygunluk testleri
% oyf 
% normal dağılım için hipotez testleri
