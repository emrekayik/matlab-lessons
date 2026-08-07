function xe = ampirik_pdf_ciz(x, bin_sayisi, renk, nokta_sayisi)
% Ampirik yoğunluğu bar grafiği olarak çizer ve teorik yoğunluk çizimleri
% için kullanılacak x eksenini döndürür.

if nargin < 2 || isempty(bin_sayisi)
    bin_sayisi = 30;
end
if nargin < 3 || isempty(renk)
    renk = [0.8 0.8 0.8];
end
if nargin < 4 || isempty(nokta_sayisi)
    nokta_sayisi = 100;
end

[xx, pdf_y] = ampirik_pdf(x, bin_sayisi);
bar(xx, pdf_y, 1, 'facecolor', renk);
hold on;

xe = linspace(min(x), max(x), nokta_sayisi);
end
