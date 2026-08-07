function gruplu_sacilim_paneli(x, y_listesi, gruplar, grup_adlari, basliklar, x_etiketi, y_etiketleri, renkler, nokta_boyutu)
% Ortak bir x değişkenine karşı, grup (ör. cinsiyet) ayrımıyla saçılım paneli çizer.
%
% gruplar : her grup için mantıksal indeks vektörlerinden oluşan hücre dizisi

if nargin < 9 || isempty(nokta_boyutu)
    nokta_boyutu = 20;
end

m = numel(y_listesi);
for i = 1:m
    subplot(1, m, i);
    for g = 1:numel(gruplar)
        idx = gruplar{g};
        scatter(x(idx), y_listesi{i}(idx), nokta_boyutu, renkler{g}, 'filled');
        hold on;
    end
    hold off;
    title(basliklar{i});
    xlabel(x_etiketi);
    ylabel(y_etiketleri{i});
    legend(grup_adlari{:});
    grid on;
end
end
