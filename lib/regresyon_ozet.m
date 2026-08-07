function ozet = regresyon_ozet(Y, Ytah, aciklayici_sayisi)
% Regresyon varyans analizi tablosunun bileşenlerini hesaplar.
%
% Girdiler:
%   Y                 : gözlenen değerler
%   Ytah              : model tahminleri
%   aciklayici_sayisi : modeldeki açıklayıcı değişken sayısı (k)
%
% Çıktı alanları: n, k, SSR, SSE, SST, MSR, MSE, F, R2, R2_duzeltilmis

Y = Y(:);
Ytah = Ytah(:);

n = length(Y);
k = aciklayici_sayisi;
meanY = mean(Y);

SSR = sum((Ytah - meanY).^2);
SSE = sum((Y - Ytah).^2);
SST = sum((Y - meanY).^2);

MSR = SSR / k;
MSE = SSE / (n - k - 1);

ozet = struct( ...
    'n', n, ...
    'k', k, ...
    'SSR', SSR, ...
    'SSE', SSE, ...
    'SST', SST, ...
    'MSR', MSR, ...
    'MSE', MSE, ...
    'F', MSR / MSE, ...
    'R2', SSR / SST, ...
    'R2_duzeltilmis', 1 - (SSE / (n - k - 1)) / (SST / (n - 1)));
end
