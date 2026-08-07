function boxplot_paneli(veri_matrisi, sutun_adlari, baslik, y_etiketi)
% Kutu grafiği çizip eksen etiketlerini ayarlar (geçerli subplot içine).

if nargin < 4 || isempty(y_etiketi)
    y_etiketi = 'Notlar (0-100)';
end

boxplot(veri_matrisi);
set(gca(), 'xtick', 1:numel(sutun_adlari), 'xticklabel', sutun_adlari);
title(baslik);
ylabel(y_etiketi);
grid on;
end
