function [xx, pdf_y] = ampirik_pdf(x, bin_sayisi)
% Histogram frekanslarından ampirik olasılık yoğunluk değerlerini hesaplar.

if nargin < 2
    bin_sayisi = 30;
end

[nn, xx] = hist(x, bin_sayisi);
bin_genisligi = xx(2) - xx(1);
pdf_y = nn / (sum(nn) * bin_genisligi);
end
