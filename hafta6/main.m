clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics');

n=100000;alfa=2;beta=10;
x = gamrnd(alfa,beta,1,n);

xe = ampirik_pdf_ciz(x, 30, [0.2 0.6 0.8]);

% ortalamadan hesaplanan üstel yoğunluk
tetah=mean(x);
plot(xe,exppdf(xe,tetah),'r','linewidth',2);

% mle ile uydurulan dağılımlar
parametreler = dagilim_uydur_ciz(x, xe, {'Exponential', 'Gamma'}, {'g', 'k'});
expparth = parametreler{1};
gamparth = parametreler{2};
