function histogram_paneli(veriler, basliklar, renkler, x_etiketleri, bin_sayisi)
% 2x2 (veya veri sayısına göre) yerleşimde histogram paneli çizer.
%
% Kullanım:
%   histogram_paneli({mat, fiz, ed, cs}, {'Matematik', ...}, {'b','r','g','m'}, {'Not', ...});

if nargin < 5 || isempty(bin_sayisi)
    bin_sayisi = 10;
end

m = numel(veriler);
satir = ceil(m / 2);
for i = 1:m
    subplot(satir, 2, i);
    hist(veriler{i}, bin_sayisi, 'FaceColor', renkler{i});
    title(basliklar{i});
    xlabel(x_etiketleri{i});
    ylabel('Frekans');
    grid on;
end
end
