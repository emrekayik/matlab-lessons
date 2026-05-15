clc;clear all;close;
n=100000;alfa=2;beta=10;
x = gamrnd(alfa,beta,1,n);
num_bins = 30;
[nn, xx] = hist(x, num_bins);
bin_width = xx(2) - xx(1);
pdf_y = nn / (sum(nn) * bin_width);

bar(xx, pdf_y, 1, 'facecolor', [0.2 0.6 0.8]);
hold on;

xmin = min(x)
xmax = max(x)
xe=linspace(xmin,xmax,100);
tetah=mean(x);
fe=exppdf(xe,tetah);
plot(xe,fe,'r','linewidth',2);

expparth=mle(x,'distribution', 'Exponential');
gamparth=mle(x,'distribution', 'Gamma');
alfatah=gamparth(1);
betatah=gamparth(2);
fg=gampdf(xe,alfatah,betatah);
fe2=exppdf(xe,expparth);
plot(xe,fe2,'g','linewidth',2);

