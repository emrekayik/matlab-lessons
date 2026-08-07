function eps = arima_artiklari(y, c, phi, theta)
% ARMA(p,q) modelinin koşullu artıklarını (residuals) hesaplar.

N = length(y);
p = numel(phi);
q = numel(theta);

eps = zeros(N, 1);
for t = 1:N
    ar_toplam = 0;
    for i = 1:p
        if t - i > 0
            ar_toplam = ar_toplam + phi(i) * y(t - i);
        end
    end

    ma_toplam = 0;
    for j = 1:q
        if t - j > 0
            ma_toplam = ma_toplam + theta(j) * eps(t - j);
        end
    end

    eps(t) = y(t) - c - ar_toplam - ma_toplam;
end
end
