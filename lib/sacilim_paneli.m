function sacilim_paneli(x, y_listesi, basliklar, x_etiketi, y_etiketleri, renkler, nokta_boyutu)
% Ortak bir x değişkenine karşı birden çok y değişkeninin saçılım panelini çizer.

if nargin < 7 || isempty(nokta_boyutu)
    nokta_boyutu = 5;
end

m = numel(y_listesi);
for i = 1:m
    subplot(1, m, i);
    scatter(x, y_listesi{i}, nokta_boyutu, renkler{i}, 'filled');
    title(basliklar{i});
    xlabel(x_etiketi);
    ylabel(y_etiketleri{i});
    grid on;
end
end
