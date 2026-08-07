function [r, lags] = otokorelasyon(y, gecikme_sayisi)
% Örneklem otokorelasyon fonksiyonu (ACF).

n = length(y);
y_mean = mean(y);
y_var = sum((y - y_mean).^2);

r = zeros(gecikme_sayisi + 1, 1);
r(1) = 1;
for k = 1:gecikme_sayisi
    r(k+1) = sum((y(1:n-k) - y_mean) .* (y(k+1:n) - y_mean)) / y_var;
end
lags = (0:gecikme_sayisi)';
end
