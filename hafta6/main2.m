clc;clear all;close;

pkg load io;
pkg load statistics;

graphics_toolkit('qt');

veri_yolu = fullfile(fileparts(mfilename('fullpath')), 'veri.xlsx');
[num, txt, raw] = xlsread(veri_yolu);
veri = num; 

num_bins = 30;
[nn, xx] = hist(veri, num_bins);
bin_width = xx(2) - xx(1);
pdf_y = nn / (sum(nn) * bin_width);

figure(1);
bar(xx, pdf_y, 1, 'facecolor', [0.8 0.8 0.8]);
hold on;

xmin = min(veri)
xmax = max(veri)
xe=linspace(xmin,xmax,100);

%% üstel dağılım
expparth=mle(veri,'distribution', 'Exponential');
fexp=exppdf(xe,expparth);
plot(xe,fexp,'r','linewidth',2);

%% gamma dağılım
gamparth=mle(veri,'distribution', 'Gamma');
fgam=gampdf(xe,gamparth(1),gamparth(2));
plot(xe,fgam,'g','linewidth',2);

%% weibull dağılım
weiparth=mle(veri,'distribution', 'Weibull');
fwei=wblpdf(xe,weiparth(1),weiparth(2));
plot(xe,fwei,'b','linewidth',2);

