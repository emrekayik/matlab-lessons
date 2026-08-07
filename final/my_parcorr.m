% Kısmi Otokorelasyon (PACF) hesaplama fonksiyonu (Durbin-Levinson)
function phi = my_parcorr(y, numlags)
    [r, ~] = my_autocorr(y, numlags);
    phi = zeros(numlags, 1);
    if numlags == 0
        return;
    end
    phi(1) = r(2);
    a = zeros(numlags, numlags);
    a(1, 1) = r(2);
    for k = 2:numlags
        num = r(k+1) - sum(a(k-1, 1:k-1) .* r(k:-1:2)');
        den = 1 - sum(a(k-1, 1:k-1) .* r(2:k)');
        a(k, k) = num / den;
        for j = 1:k-1
            a(k, j) = a(k-1, j) - a(k, k) * a(k-1, k-j);
        end
        phi(k) = a(k, k);
    end
end
