% Otokorelasyon (ACF) hesaplama fonksiyonu
function [r, lags] = my_autocorr(y, numlags)
    n = length(y);
    y_mean = mean(y);
    y_var = sum((y - y_mean).^2);
    r = zeros(numlags + 1, 1);
    r(1) = 1; % Gecikme 0 otokorelasyonu her zaman 1'dir.
    for k = 1:numlags
        r(k+1) = sum((y(1:n-k) - y_mean) .* (y(k+1:n) - y_mean)) / y_var;
    end
    lags = (0:numlags)';
end
