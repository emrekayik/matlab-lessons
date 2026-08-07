function phi = kismi_otokorelasyon(y, gecikme_sayisi)
% Kısmi otokorelasyon fonksiyonu (PACF), Durbin-Levinson özyinelemesi.

r = otokorelasyon(y, gecikme_sayisi);
phi = zeros(gecikme_sayisi, 1);
if gecikme_sayisi == 0
    return;
end

phi(1) = r(2);
a = zeros(gecikme_sayisi, gecikme_sayisi);
a(1, 1) = r(2);
for k = 2:gecikme_sayisi
    pay   = r(k+1) - sum(a(k-1, 1:k-1) .* r(k:-1:2)');
    payda = 1 - sum(a(k-1, 1:k-1) .* r(2:k)');
    a(k, k) = pay / payda;
    for j = 1:k-1
        a(k, j) = a(k-1, j) - a(k, k) * a(k-1, k-j);
    end
    phi(k) = a(k, k);
end
end
